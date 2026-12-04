output db_name {
  description = "The name of the RDS database."
  value       = aws_db_instance.snipe-it-db-instance.db_name
}

output username {
  description = "The username for the RDS database."
  value       = aws_db_instance.snipe-it-db-instance.username
}

output port {
  description = "The port for the RDS database."
  value       = aws_db_instance.snipe-it-db-instance.port
}

output endpoint {
  description = "The endpoint of the RDS database."
  value       = aws_db_instance.snipe-it-db-instance.endpoint
}

output kms_key_arn {
  description = "The KMS key ARN used to encrypt the RDS database."
  value       = aws_kms_key.snipe-it-db-kms.arn                  
}

output db_password_secret_arn {
  description = "The master user password for the RDS database."
  value       = aws_db_instance.snipe-it-db-instance.master_user_secret
}

output db_host {
  description = "The hostname of the RDS database."
  value       = aws_db_instance.snipe-it-db-instance.address
}

output db_port {
  description = "The port on which the RDS database is running."
  value       = aws_db_instance.snipe-it-db-instance.port
}

