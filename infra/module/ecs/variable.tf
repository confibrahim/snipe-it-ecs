variable "target_group_arn" {
  description = "The ARN of the target group for the load balancer."
  type        = string
}

variable "private_subnet_ids" {
  description = "The private ID of the subnet for the ECS service."
  type        = list(string)
}

variable "environment" {
  description = "The environment for the application."
  type        = string
  default     = "production"
}

variable "image" {
  description = "The URL of the ECR repository and the tag of the Docker image to use for the Snipe-IT application."
  type        = string
}

variable "aws_security_group_ecs" {
  description = "The ID of the security group for the ECS service."
  type        = string
}

variable "execution_role_arn" {
  description = "IAM execution role arn of for the ECS task"
  type        = string
}

variable "task_role_arn" {
  description = "IAM task role arn of for the ECS task"
  type        = string
}

variable "app_name" {
  description = "The name of the application."
  default     = "snipe-it-app"
}

variable "app_port" {
  description = "The port on which the application is running."
  type        = number
  default     = 8080
}

variable "db_name" {
  description = "The name of the database for the Snipe-IT application."
  type        = string
  default     = "snipeit"
}

variable "db_username" {
  description = "The username for the database for the Snipe-IT application."
  type        = string
  default     = "snipeituser"
}

variable "app_url" {
  description = "The URL of the Snipe-IT application."
  type        = string
  default     = "https://app.confibrahim.co.uk"
}

variable "db_port" {
  description = "The port on which the database is running."
  type        = number
  default     = 3306
}

variable "db_host" {
  description = "The hostname of the database for the Snipe-IT application."
  type        = string
  default     = "module.rds.endpoint"
}

variable "db_password_secret_arn" {
  description = "The password for the database for the Snipe-IT application."
  type        = string
  sensitive   = true
}

variable "app_key_secret_arn" {
  description = "The ARN of the secret for the APP_KEY for the Snipe-IT application."
  type        = string
  sensitive   = true
}

variable "efs_mount_arn" {
  description = "The ARN of the EFS mount target for the Snipe-IT application."
  type        = string
}

variable "efs_file_system_id" {
  description = "The ID of the EFS file system"
  type        = string
}
