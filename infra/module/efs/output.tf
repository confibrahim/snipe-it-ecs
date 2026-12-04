output "efs_mount_arn" {
  description = "The ARN of the EFS mount target"
  value       = aws_efs_mount_target.snipe-it-efs-mount-target.file_system_arn
}

output "efs_file_system_id" {
  description = "The ID of the EFS file system"
  value       = aws_efs_file_system.snipe-it-efs.id
} 






