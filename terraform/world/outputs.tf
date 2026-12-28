output "file_system_id" {
  description = "EFS file system that holds the world"
  value       = aws_efs_file_system.minecraft.id
}

output "file_system_arn" {
  description = "ARN of the EFS file system"
  value       = aws_efs_file_system.minecraft.arn
}

output "access_point_id" {
  description = "EFS access point used by the server"
  value       = aws_efs_access_point.minecraft.id
}

output "access_point_arn" {
  description = "ARN of the EFS access point"
  value       = aws_efs_access_point.minecraft.arn
}
