variable "aws_security_groups" {
  description = "The IDs of the security groups for the load balancer"
  type        = list(string)
}

variable "aws_subnets" {
  description = "The IDs of the subnets for the load balancer"
  type        = list(string)
}

variable "vpc_id" {
  description = "The ID of the VPC"
  type        = string
}

