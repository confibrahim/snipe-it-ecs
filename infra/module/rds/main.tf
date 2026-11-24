# AWS RDS instance and a KMS key. The KMS key is used to encrypt the master user password of the RDS instance.

resource "aws_kms_key" "snipe-it-db-kms" {
  description = "Example KMS Key"
}

resource "aws_db_instance" "snipe-it-db-instance" {
  allocated_storage             = 10
  db_name                       = "snipeitdb"
  availability_zone             = "eu-west-2a"
  engine                        = "mysql"
  engine_version                = "8.0"
  instance_class                = "db.t4g.micro"
  vpc_security_group_ids          = [aws_security_group.snipe-it-rds.id]
  manage_master_user_password   = true
  master_user_secret_kms_key_id = aws_kms_key.snipe-it-db-kms.key_id
  username                      = "snipeituser"
  parameter_group_name          = "default.mysql8.0"
}