variable "aws_security_group_alb" {
  description = "The ID of the security group for the load balancer"
  type        = string
}

variable "public_subnet_ids" {
  description = "The IDs of the public subnets for the load balancer"
  type        = list(string)
}

variable "vpc_id" {
  description = "The ID of the VPC"
  type        = string
}

variable "acm_certificate_arn" {
  description = "The ARN of the ACM certificate."
  type        = string
}
