output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "List of IDs of public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "List of IDs of private subnets"
  value       = aws_subnet.private[*].id
}

output "minecraft_address" {
  description = "Public Minecraft Java endpoint"
  value       = "${aws_lb.minecraft.dns_name}:${var.minecraft_port}"
}

output "ecr_repository_url" {
  description = "ECR repository URL for immutable Minecraft release images"
  value       = aws_ecr_repository.minecraft.repository_url
}

output "ecs_cluster_name" {
  description = "ECS cluster that runs the Minecraft service"
  value       = aws_ecs_cluster.main.name
}

output "ecs_service_name" {
  description = "ECS service name for deployment workflows"
  value       = aws_ecs_service.minecraft.name
}

output "github_deploy_role_arn" {
  description = "IAM role ARN to set as the GitHub Actions AWS_DEPLOY_ROLE_ARN repository variable"
  value       = aws_iam_role.github_deploy.arn
}
