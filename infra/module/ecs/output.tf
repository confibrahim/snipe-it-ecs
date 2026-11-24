output "ecs_cluster_id" {
  value = aws_ecs_cluster.snipe-it-cluster.id
}

output "ecs_service_name" {
  value = aws_ecs_service.snipe-it-service.name
}

output "ecs_task_definition_arn" {
  value = aws_ecs_task_definition.snipe-it-task_definition.arn
}

