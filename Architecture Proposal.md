# Implemented Architecture

This document records the selected design for the course project. Terraform defines the infrastructure, and GitHub Actions builds and deploys the Paper server image.

## The service

Run one Paper Minecraft Java Edition 26.3 server on Java 25 as an ECS Fargate service in private subnets across two Availability Zones. The multi-stage Dockerfile downloads the Paper jar, verifies its checksum, and copies it into a clean image that holds only Java. It does not include Mojang's vanilla server jar; Paper downloads that on its first start. The world and server files are stored under `/data` on encrypted EFS with a mount target in each zone, so ECS task replacement preserves them. The EFS disk has its own Terraform state, so destroying the server stack preserves them too. CloudWatch receives the container logs. Players connect on TCP port 25565 through an internet-facing Network Load Balancer in the public subnets; the task has no public IP.

The ECS service runs one task and uses both private subnets. The diagram shows an example task placement in one zone and the same service's alternate placement in the other; only one Minecraft task runs at a time. If ECS replaces the task in the other zone, it mounts the same persistent world. This provides a recovery path, not active-active game-server failover, and avoids two Minecraft processes writing to the world at once.

## The delivery path

Develop on a feature branch and open a pull request. Checks scan Git history for secrets with Gitleaks, format and validate Terraform, scan infrastructure with Checkov, build the Docker image, and scan it with Trivy. The workflow does not launch Minecraft. A successful push to `main` starts image publication and deployment.

GitHub Actions receives short-lived AWS credentials through OIDC. The trust policy is limited to this repository and deployment branch. The workflow builds an image from the project's Dockerfile, tags it with the commit SHA, pushes it to ECR, registers a task-definition revision, updates the ECS service, and waits for the deployment to stabilize. Terraform changes are validated and scanned in CI; infrastructure applies are operator initiated.

## Security and design choices

- Security groups allow players to reach only the NLB on TCP 25565. The task accepts game traffic from the NLB and NFS traffic from the task's security group to EFS.
- AWS credentials are not stored as GitHub secrets. The deployment role gets only the permissions needed by the workflow.
- EFS encryption uses KMS. Gitleaks, Checkov, and Trivy check code, infrastructure, and the built image.
- ECS is the chosen container platform. Kubernetes is optional in the course notes and would add work without helping demonstrate this pipeline.
- The initial network keeps one NAT Gateway to limit cost. That saves money but makes private-subnet internet egress depend on one Availability Zone; we should present that as a deliberate course-project tradeoff.

## Left out of this version

No lobby, minigames, Velocity proxy, shards, or Kubernetes. Automated backups and extra CloudWatch alarms can be added after the required build-and-deploy path works.

## Decisions for review

The baseline uses ECS/Fargate, one Paper server task, EFS for persistent server data, a single NAT Gateway to limit initial network cost, and GitHub OIDC for deployment. Players test connectivity from their own Minecraft clients after the server is deployed.

## Diagram

Open [`aws_architecture.drawio`](aws_architecture.drawio) in [diagrams.net](https://app.diagrams.net/) to inspect and edit the AWS symbols and connections.
