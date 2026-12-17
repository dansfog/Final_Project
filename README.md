# Minecraft Paper server

This project runs one Paper Java Edition server on ECS Fargate. Paper 26.3 runs on Java 25. The container does not bake in or download Mojang's vanilla server jar. On first startup, the itzg image obtains the Paper server file and saves it with the world under `/data`; encrypted EFS keeps both files across task replacements, so restarts reuse the saved files.

## First AWS deployment

1. Copy `terraform/terraform.tfvars.example` to `terraform/terraform.tfvars`.
2. The example file is configured for `dansfog/Final_Project`, including the immutable IDs used by GitHub's current OIDC subject format.
3. Set `minecraft_eula_accepted = true` only if you accept the Minecraft EULA.
4. From the project root, run `terraform -chdir=terraform init`, review `terraform -chdir=terraform plan`, then apply when ready.
5. Copy the `github_deploy_role_arn` Terraform output into the GitHub repository Actions variable `AWS_DEPLOY_ROLE_ARN`.

The OIDC role only trusts the configured repository and deployment branch. No long-lived AWS access keys are stored in GitHub.

## CI/CD

Pull requests and branch pushes run secret scanning, Terraform formatting and validation, Checkov, a Docker build, and a Trivy image scan. The workflow does not launch the Minecraft server or download the Paper jar during CI.

A successful push to `main` publishes an immutable `sha-<commit>` image to ECR, updates the ECS service to that task definition, and waits for ECS deployment stabilization. This repository belongs to a personal GitHub account, so Gitleaks does not need a license secret.

## Connect from Minecraft

After the AWS deployment is running, get the address with:

```sh
terraform -chdir=terraform output -raw minecraft_address
```

Use that `DNS-name:25565` address in Minecraft Java Edition 26.3 on each PC. The server listens on TCP 25565 through the public Network Load Balancer.

The AWS resources run continuously and incur charges. After the play test, remove them with `terraform -chdir=terraform destroy` if you no longer need the server. Destroying EFS deletes the saved world.
