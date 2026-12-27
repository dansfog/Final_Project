# Project Lifecycle

The proposed target is a single Minecraft Java server. The editable AWS architecture is in [`aws_architecture.drawio`](aws_architecture.drawio), with the design choices in [`Architecture Proposal.md`](Architecture%20Proposal.md).

## 1. Select the design

Use the Paper server on ECS/Fargate, encrypted EFS for persistent files, and GitHub OIDC for deployments. The architecture and security boundaries are in [`Architecture Proposal.md`](Architecture%20Proposal.md).

## 2. Build the infrastructure with Terraform

Create the VPC with public and private subnets in two Availability Zones, a multi-AZ Network Load Balancer, one ECS/Fargate service using private subnets in both zones, EFS storage with KMS encryption, logging, and scoped IAM roles. The service runs one Minecraft task at a time. Review plans before applying changes.

## 3. Build and publish the application image

Build the Paper 26.3 / Java 25 image from the multi-stage project Dockerfile, scan it, then publish an immutable commit-tagged image to ECR. The EFS `/data` mount keeps the world and server files between task restarts.

## 4. Add the CI/CD workflow

Use feature branches and pull requests. Run Gitleaks, Terraform formatting and validation, Checkov, Docker build, and Trivy image scanning before merge. After a push to `main`, use GitHub OIDC to publish the image, update ECS, and wait for the service deployment to stabilize.

## 5. Verify and present

Connect from the operator's Minecraft Java client(s), inspect CloudWatch logs, and document the pipeline, security controls, architecture decisions, and cleanup process for the course presentation. Gameplay testing is done by the operator, not by CI.
