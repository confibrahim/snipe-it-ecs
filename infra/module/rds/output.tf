output db_name {
  description = "The name of the RDS database."
  value       = aws_db_instance.snipe-it-db-instance.name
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

output kms_key_id {
  description = "The KMS key ID used to encrypt the RDS database."
  value       = aws_kms_key.snipe-it-db-kms.key_id                  
}

