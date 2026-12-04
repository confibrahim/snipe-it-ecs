variable "private_subnet_ids" {
  description = "The private ID of the subnet for the ECS service."
  type        = list(string)
}

variable "security_group_ecs" {
  description = "The ID of the security group for the ECS service."
  type        = string
}
