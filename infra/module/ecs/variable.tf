variable image_tag {
  description = "The tag of the Docker image to use for the Snipe-IT application."
  type        = string
}

variable target_group_arn {
  description = "The ARN of the target group for the load balancer."
  type        = string
}

variable aws_subnets {
  description = "The IDs of the subnets for the ECS service."
  type        = list(string)
}

variable environment {
  description = "The environment for the application."
  type        = string
  default = "production"
}

variable db_port {
  description = "The port of the RDS instance."
  type        = number
}

variable db_host {
  description = "The hostname of the RDS instance."
  type        = string
}

variable image {
  description = "The URL of the ECR repository and the tag of the Docker image to use for the Snipe-IT application."
  type        = string
}

variable aws_security_groups {
  description = "The IDs of the security groups for the ECS service."
  type        = list(string)
}

variable db_name { 
  description = "The name of the RDS database."
  type        = string
}

variable "db_username" {
   description = "The Username of the RDS Database"
   type = string
}

variable "app_url" {
  description = "The "
}