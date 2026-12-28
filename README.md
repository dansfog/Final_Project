# Minecraft DevSecOps on AWS

A Paper Minecraft Java Edition server on AWS, built as a DevSecOps final project. Terraform defines all of the infrastructure, the server runs on ECS Fargate in private subnets, the world is stored on encrypted EFS, and GitHub Actions scans every change before it is deployed.

The server runs as a single ECS task. If the task stops, ECS starts a new one in either private subnet, and it mounts the same world from EFS.

![Architecture](aws_architecture.png)

The editable diagram is [`aws_architecture.drawio`](aws_architecture.drawio) (open it in [diagrams.net](https://app.diagrams.net/)). The design choices are explained in [`Architecture Proposal.md`](Architecture%20Proposal.md), and the steps of the project are in [`Project Lifecycle.md`](Project%20Lifecycle.md).

## Architecture

| Layer | Service | Notes |
|---|---|---|
| Entry | Internet Gateway → Network Load Balancer | TCP 25565, NLB in the public subnets of both zones |
| Compute | ECS Fargate, one service, one task | Private subnets, no public IP, Container Insights on |
| Server | Paper 26.3 on Java 25 | Multi-stage [`Dockerfile`](Dockerfile): one stage downloads [Paper](https://papermc.io/) and verifies its checksum, the final image holds only Java and the server jar |
| Storage | Amazon EFS, encrypted with a KMS key | Mount target in each zone; the world and server files live under `/data`; kept in its own Terraform state, so destroying the server keeps the world |
| Egress | NAT Gateway in public subnet A | Outbound only, for downloads and image pulls |
| Images | Amazon ECR | Immutable tags (`sha-<commit>`), scan on push |
| Logs | Amazon CloudWatch | Container logs, kept for 30 days |
| CI/CD | GitHub Actions → AWS via OIDC | Short-lived credentials, no stored AWS keys |

### Network layout

| Subnet | CIDR | Holds |
|---|---|---|
| Public A | 10.0.1.0/24 | NLB, NAT gateway |
| Public B | 10.0.2.0/24 | NLB |
| Private A | 10.0.11.0/24 | Minecraft task, EFS mount target |
| Private B | 10.0.12.0/24 | Minecraft task (when placed here), EFS mount target |

### Design decisions

- **One server, not shards.** Only one process can safely write a Minecraft world at a time, so the service runs exactly one task. The second zone is a recovery path, not extra capacity.
- **Stop before start on deploy.** The service uses `deployment_minimum_healthy_percent = 0` and `deployment_maximum_percent = 100`, so the old task stops before the new one starts and two servers never write the same world. Each deploy costs a short outage. A circuit breaker rolls back a deploy that fails.
- **A single NAT gateway.** One NAT instead of one per zone keeps costs down, but it lives in zone A. If zone A fails, a task in zone B has no outbound internet and cannot pull its image from ECR, so the setup recovers from a failed task, not from a lost zone. A second NAT gateway or VPC endpoints for ECR, S3 and CloudWatch Logs would close this gap.
- **ECS, not Kubernetes.** ECS is enough to show the pipeline and adds less to operate.

## First AWS deployment

### Prerequisites

- Terraform 1.5 or later (CI uses 1.17.3)
- AWS CLI, signed in with an IAM identity that can create the resources
- Region `eu-central-1` (the default)

### Steps

1. Copy `terraform/terraform.tfvars.example` to `terraform/terraform.tfvars`. It is already set for `dansfog/Final_Project`, including the repository and owner IDs used by GitHub's OIDC subject.
2. Set `minecraft_eula_accepted = true` only if you accept the [Minecraft EULA](https://www.minecraft.net/en-us/eula).
3. From the project root, create the disk for the world. It has its own state, and this is needed only once:

```bash
terraform -chdir=terraform/world init
```

```bash
terraform -chdir=terraform/world apply
```

   Then initialise the server stack and review its plan:

```bash
terraform -chdir=terraform init
```

```bash
terraform -chdir=terraform plan
```

4. Apply when the plan looks right. This creates the service with no running server; the first deploy from `main` starts it:

```bash
terraform -chdir=terraform apply
```

5. Copy the `github_deploy_role_arn` output into the GitHub repository's Actions variable `AWS_DEPLOY_ROLE_ARN` (Settings → Secrets and variables → Actions → Variables).

Terraform state is stored locally, so run Terraform from one machine. Infrastructure changes are applied by hand; CI only validates and scans them.

| Variable | Default | Description |
|---|---|---|
| `aws_region` | `eu-central-1` | Region to deploy to |
| `project_name` | `devops-mc` | Prefix for resource names |
| `environment` | `dev` | `Environment` tag on every resource |
| `minecraft_cpu` / `minecraft_memory` | `2048` / `4096` | Fargate task size |
| `minecraft_eula_accepted` | none (required) | Must be `true` for the server to start |
| `github_repository` | none (required) | Repository allowed to deploy |

## Connect from Minecraft

Get the server address:

```bash
terraform -chdir=terraform output -raw minecraft_address
```

Check from the terminal that the server answers:

```bash
python3 scripts/ping_server.py "$(terraform -chdir=terraform output -raw minecraft_address | cut -d: -f1)"
```

Add that `DNS-name:25565` address as a server in Minecraft Java Edition 26.3.

## CI/CD pipeline

Defined in [`.github/workflows/pipeline.yml`](.github/workflows/pipeline.yml). It runs on pull requests to `main` and on pushes to `main`.

**Checks (every pull request and push to `main`):**

1. Gitleaks scans the full Git history for secrets.
2. `terraform fmt -check` and `terraform validate`.
3. Checkov scans the Terraform. It **blocks the build**; accepted findings are skipped in the code with a reason (see below).
4. Docker builds the image, and Trivy scans it. A fixable CRITICAL or HIGH vulnerability fails the build. Accepted findings are in [`.trivyignore`](.trivyignore), each with a reason and an expiry date.
5. [`scripts/smoke_test.sh`](scripts/smoke_test.sh) starts the image with a read-only filesystem, waits until the server answers like it would to a player, then stops it and checks that the world was saved. It runs before Trivy.

**Deploy (push to `main` only, after the checks pass):**

1. GitHub Actions gets short-lived AWS credentials through OIDC.
2. It builds the release image, scans it with Trivy, and pushes **that same image** to ECR as `sha-<commit>`.
3. It registers a new task definition revision with the new image, updates the ECS service and waits until the deployment is stable. The job fails if ECS rolled back to the previous version.

Dependabot opens weekly pull requests when an Action, the base image digest or the Terraform AWS provider has an update.

## Security controls

| Area | Control |
|---|---|
| Network | Task in private subnets with no public IP; players reach only the NLB on TCP 25565 |
| Security groups | NLB → task on 25565 and task → EFS on 2049, by security group reference; the default security group has no rules |
| Container | Runs as UID 1000, read-only root filesystem, base images pinned by digest, Paper jar verified by checksum |
| Storage | EFS encrypted with a KMS key that rotates yearly; TLS in transit; only the task role can mount, through one access point |
| Identity | GitHub OIDC trusts only this repository's `main` branch; the deploy role can push to one ECR repository, update one ECS service and pass only the two task roles |
| Images | Immutable ECR tags, scan on push, old images expire |
| Pipeline | Gitleaks, Checkov and Trivy all block; the deployed image is the scanned image |
| Secrets | No AWS keys in GitHub; `.gitignore` keeps state, `.tfvars`, `.env`, `*.pem` and `*.key` out of Git |

### Accepted Checkov findings

These are skipped in the Terraform with `#checkov:skip` comments:

| Check | Resource | Reason |
|---|---|---|
| CKV_AWS_158 | CloudWatch log group | Game logs hold no sensitive data; CloudWatch encrypts at rest by default |
| CKV_AWS_338 | CloudWatch log group | 30-day retention is enough for a course project |
| CKV2_AWS_11 | VPC | Flow logs left out to limit cost |
| CKV_AWS_394 | Availability zones data source | Only the first two zones are used |
| CKV_AWS_136 | ECR repository | AES256 encryption at rest; switching to KMS would replace the repository |
| CKV_AWS_150 | NLB | Deletion protection would block `terraform destroy` after demos |
| CKV_AWS_91 | NLB | NLB access logs only cover TLS listeners; this one is plain TCP |
| CKV_AWS_109, CKV_AWS_111, CKV_AWS_356 | EFS KMS key policy | It is the AWS default key policy; in a key policy `*` means this key only |

## Cost and cleanup

The NAT gateway, NLB and Fargate task are billed while they exist, even with no players. After testing, remove the server:

```bash
terraform -chdir=terraform destroy
```

This keeps the world. The EFS disk and its KMS key are in [`terraform/world`](terraform/world), a separate Terraform state, and cost far less than the server.

To bring the server back with the same world, run `terraform -chdir=terraform apply`, then start the pipeline on `main` (Actions → Minecraft CI/CD → Run workflow). The server gets a new address.

To delete the world for good, remove the `prevent_destroy` lines in `terraform/world/main.tf` and run `terraform -chdir=terraform/world destroy`. This cannot be undone.

## Troubleshooting

- **The task restarts in a loop on its first start.** The first start downloads the Minecraft server files and generates the world, which can take longer than the 180-second health check grace period. Raise `health_check_grace_period_seconds` in `terraform/compute.tf`.
- **The logs show `Read-only file system`.** Something in the image writes outside `/data` and `/tmp`. Set `readonlyRootFilesystem = false` in `terraform/compute.tf` and note it as an accepted risk.
- **The deploy fails with `Not authorized to perform sts:AssumeRoleWithWebIdentity`.** Check that `AWS_DEPLOY_ROLE_ARN` is set and that the IDs in `terraform.tfvars` match the repository.

## Repository layout

```
.
├── .github/
│   ├── workflows/pipeline.yml   # CI/CD pipeline
│   └── dependabot.yml           # weekly update pull requests
├── terraform/
│   ├── providers.tf             # Terraform and AWS provider versions, default tags
│   ├── variables.tf             # inputs
│   ├── vpc.tf                   # VPC, subnets, IGW, NAT, route tables
│   ├── load_balancing.tf        # security groups, NLB, target group, listener
│   ├── storage.tf               # connects the server to the world disk
│   ├── world/                   # KMS key and EFS with the world, separate state
│   ├── compute.tf               # IAM roles, logs, ECS cluster, task definition, service
│   ├── images.tf                # ECR repository and lifecycle policy
│   ├── github_oidc.tf           # GitHub OIDC provider and deploy role
│   ├── outputs.tf               # server address, role ARN and IDs
│   ├── terraform.tfvars.example
│   └── .terraform.lock.hcl      # provider checksums
├── scripts/
│   ├── smoke_test.sh            # start the image and check that it works
│   └── ping_server.py           # ask a Minecraft server for its status
├── .trivyignore                 # accepted image findings, with expiry dates
├── Dockerfile                   # Paper server image
├── Architecture Proposal.md     # design choices
├── Project Lifecycle.md         # project steps
├── aws_architecture.drawio      # editable diagram
├── aws_architecture.png         # diagram image
└── aws_draw_io.png              # earlier design (proxy and shards), kept for history
```

## Workflow

1. Create a feature branch from `main`.
2. Open a pull request; the checks must pass.
3. Merge after review.
4. The push to `main` deploys the new image to ECS.
