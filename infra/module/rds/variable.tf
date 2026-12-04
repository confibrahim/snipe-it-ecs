variable "aws_security_group_rds" {
   description = "The ID of the security group for the RDS service."
   type        = string
}

variable "private_subnet_ids" {
  description = "The private ID of the subnet for the RDS service."
  type        = list(string)
}
