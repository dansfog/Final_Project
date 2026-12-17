variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "eu-central-1"
}

variable "project_name" {
  description = "Prefix for resource naming"
  type        = string
  default     = "devops-mc"
}

variable "environment" {
  description = "Environment tag applied to all Terraform-managed resources"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "minecraft_image" {
  description = "Container image used by the Minecraft task; replace with the immutable ECR image tag for releases"
  type        = string
  default     = "itzg/minecraft-server:java25"
}

variable "minecraft_type" {
  description = "Minecraft server distribution provided by the container image"
  type        = string
  default     = "PAPER"
}

variable "minecraft_version" {
  description = "Minecraft server version passed to the container image"
  type        = string
  default     = "26.3"
}

variable "minecraft_port" {
  description = "TCP port exposed by the Minecraft Java server"
  type        = number
  default     = 25565

  validation {
    condition     = var.minecraft_port >= 1 && var.minecraft_port <= 65535 && floor(var.minecraft_port) == var.minecraft_port
    error_message = "minecraft_port must be an integer between 1 and 65535."
  }
}

variable "minecraft_cpu" {
  description = "Fargate task CPU units"
  type        = number
  default     = 1024
}

variable "minecraft_memory" {
  description = "Fargate task memory in MiB"
  type        = number
  default     = 2048
}

variable "minecraft_heap" {
  description = "Java heap size configured in the Minecraft container"
  type        = string
  default     = "1500M"
}

variable "minecraft_eula_accepted" {
  description = "Set true only after the operator has accepted the Minecraft EULA"
  type        = bool
}

variable "log_retention_days" {
  description = "CloudWatch log retention period"
  type        = number
  default     = 30
}

variable "github_repository" {
  description = "GitHub repository allowed to deploy, in OWNER/REPOSITORY form"
  type        = string

  validation {
    condition     = can(regex("^[^/]+/[^/]+$", var.github_repository))
    error_message = "github_repository must be in OWNER/REPOSITORY form."
  }
}

variable "github_owner_id" {
  description = "GitHub owner ID for repositories using immutable OIDC subject claims; leave null for the legacy subject format"
  type        = string
  default     = null
}

variable "github_repository_id" {
  description = "GitHub repository ID for repositories using immutable OIDC subject claims; leave null for the legacy subject format"
  type        = string
  default     = null
}

variable "github_deploy_branch" {
  description = "Branch allowed to deploy to AWS"
  type        = string
  default     = "main"
}
