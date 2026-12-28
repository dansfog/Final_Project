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
