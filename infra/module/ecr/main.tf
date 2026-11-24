# The ECR repository is responsible for storing the Docker images for the Snipe-IT application. It provides a secure and scalable storage solution for container images.

resource "aws_ecr_repository" "snipe-it-ecr" {
  name                 = var.app_name
  image_tag_mutability = "IMMUTABLE"  # Prevent tag overwrites

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Environment = var.environment
  }
}

# Clean up old images
resource "aws_ecr_lifecycle_policy" "snipe-it-ecr-lifecycle" {
  repository = aws_ecr_repository.snipe-it-ecr.name

  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep last 20 images"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = 20
      }
      action = { type = "expire" }
    }]
  })
}