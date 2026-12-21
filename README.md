# Minecraft DevSecOps on AWS

A Minecraft Java server on AWS, built as a DevSecOps final project. Terraform builds the whole stack, the server runs on ECS Fargate in a private subnet, the world is saved to encrypted EFS, and GitHub Actions scans every change before it is deployed.

The server runs as a single task. If its Availability Zone fails, ECS starts it again in the other zone, and it loads the same world from EFS.

![Proposed two-AZ architecture](aws_architecture.png)

## Status

The project follows the 7 phases in [Project Lifecycle.md](Project%20Lifecycle.md).

| Phase | Scope | Status |
|---|---|---|
| 1. Environment and GitOps | Tools, IAM, repo, `.gitignore`, branch workflow | Done |
| 2. Network | VPC, public and private subnets, NAT gateway, route tables | Done (`terraform/`) |
| 3. Storage and compute | EFS + KMS, security groups, NLB, ECS cluster | Not started |
| 4. App hardening | Non-root read-only Dockerfile, ECR, secrets | Not started |
| 5. Sanity check | Connect a real client, check the world survives a restart | Not started |
| 6. CI/CD and security gates | GitHub Actions with OIDC, Gitleaks, Checkov, Trivy | Not started |
| 7. Ops and FinOps | CloudWatch logs and alarms, AWS Backup, shutdown | Not started |

Everything outside phases 1 and 2 shown in the diagram is still planned.

## Architecture

| Layer | Service | Notes |
|---|---|---|
| Entry | Internet Gateway → Network Load Balancer | TCP 25565, NLB in the public subnets of both zones |
| Compute | ECS Fargate, one service, `desired_count = 1` | Runs in the private subnets with no public IP |
| Storage | Amazon EFS, encrypted with a KMS key | One mount target per zone, so the world can be reached from either zone |
| Egress | NAT Gateway in public subnet A | Outbound only, for image pulls and updates |
| Images | Amazon ECR | Images tagged with the commit SHA |
| Logs | Amazon CloudWatch | Container logs |
| CI/CD | GitHub Actions → AWS via OIDC | Short-lived credentials, no stored AWS keys |

### Network layout

| Subnet | CIDR | Zone | Holds |
|---|---|---|---|
| Public A | 10.0.1.0/24 | 1st available zone | NLB, NAT gateway |
| Public B | 10.0.2.0/24 | 2nd available zone | NLB |
| Private A | 10.0.11.0/24 | 1st available zone | Minecraft task, EFS mount target |
| Private B | 10.0.12.0/24 | 2nd available zone | Failover placement, EFS mount target |

### Design decisions

- **One server, not shards.** Only one server can safely write a Minecraft world at a time, so the service runs exactly one task. Two zones provide failover, not extra capacity.
- **Stop before start on deploy.** ECS by default starts the new task before stopping the old one, which would leave two servers writing the same world. The service will use `deployment_minimum_healthy_percent = 0` and `deployment_maximum_percent = 100`, which costs a short outage on each deploy.
- **A single NAT gateway.** One NAT instead of one per zone keeps costs down, but it lives in zone A. If zone A fails, a replacement task in zone B cannot pull its image from ECR, so failover only covers a failed task, not a lost zone. A second NAT gateway or VPC endpoints for ECR, S3 and CloudWatch Logs would close this gap.
- **Security groups allow only what is needed:** NLB → task on 25565, task → EFS on 2049.

## Repository layout

```
.
├── README.md
├── Project Lifecycle.md     # 7-phase plan (Mermaid, Hebrew)
├── aws_architecture.png     # current architecture diagram
├── aws_draw_io.png          # earlier diagram (proxy and shards design)
└── terraform/
    ├── providers.tf         # Terraform >= 1.5, AWS provider ~> 5.0, default tags
    ├── variables.tf         # region, name prefix, VPC CIDR
    ├── vpc.tf               # VPC, subnets, IGW, NAT, route tables
    └── outputs.tf           # VPC and subnet IDs
```

## Deploying the network

### Prerequisites

- Terraform 1.5 or later
- AWS CLI, signed in with an IAM identity that can manage VPC resources
- Region `eu-central-1` (the default, can be changed in `variables.tf`)

### Steps

```bash
cd terraform
```

```bash
terraform init
```

```bash
terraform plan
```

```bash
terraform apply
```

The apply prints the VPC ID and the public and private subnet IDs.

| Variable | Default | Description |
|---|---|---|
| `aws_region` | `eu-central-1` | Region to deploy to |
| `project_name` | `devops-mc` | Prefix for resource names |
| `vpc_cidr` | `10.0.0.0/16` | VPC address range |

### Cost and shutdown

The NAT gateway is billed by the hour, even with no traffic. Destroy the stack when you are not using it:

```bash
terraform destroy
```

Terraform state is stored locally for now, so run all commands from the same machine. A remote S3 backend is needed before the CI/CD phase.

## Security

**In place:**
- Subnets do not assign public IPs automatically (`map_public_ip_on_launch = false`).
- Private subnets reach the internet only outbound, through the NAT gateway.
- `.gitignore` keeps Terraform state, `.tfvars`, `.env`, `*.pem` and `*.key` files out of Git.
- Every resource is tagged with `Project`, `Environment` and `ManagedBy`.

**Planned:**
- EFS encryption at rest with a customer-managed KMS key
- A container that runs as non-root with a read-only root filesystem
- Gitleaks, Checkov and Trivy as required pull-request checks
- GitHub Actions authenticating to AWS with OIDC instead of stored keys
- Terraform applied only after a reviewed approval

## Workflow

1. Create a feature branch from `main`.
2. Open a pull request. CI runs the security scans and `terraform plan`.
3. Merge after review once all checks pass.
4. After the merge, CI builds the image, pushes it to ECR and updates the ECS service.

Steps 2 and 4 will be automated in phase 6.
