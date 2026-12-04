variable "app_name" {
  description = "The name of the application."
  type        = string
}

variable "db_password_secret_arn" {
  description = "The ARN of the secret containing the database password."
  type        = string
  sensitive   = true
}

variable "app_key_secret_arn" {
  description = "The ARN of the secret containing the application key."
  type        = string
  sensitive   = true
}

variable "kms_key_arn" {
  description = "The KMS key ARN used to encrypt the RDS database."
  type        = string
}

variable "efs_mount_arn" {
  description = "The ARN of the EFS mount target."
  type        = string
}
