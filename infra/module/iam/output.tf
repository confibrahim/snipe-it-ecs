output "ecs_execution_role_arn" {
  description = "The ARN of the ECS task execution role."
  value       = aws_iam_role.snipe-it-ecs.arn
}

output "ecs_task_role_arn" {
  description = "The ARN of the ECS task role."
  value       = aws_iam_role.snipe-it-ecs.arn
}

