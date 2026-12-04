output "ecr_repository_url" {
  description = "The URL of the ECR repository."
  value       = aws_ecr_repository.snipe-it-ecr.repository_url
}

output "image_tag" {
  description = "The tag of the Docker image to use for the Snipe-IT application."
  value       = "latest"
} 


