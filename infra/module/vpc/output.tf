output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.snipe-vpc.id
}

output "vpc_cidr_block" {
  description = "The CIDR block of the VPC"
  value       = aws_vpc.snipe-vpc.cidr_block
}

output "aws_security_group_ecs" {
  description = "The ID of the ECS security group"
  value       = aws_security_group.snipe-it-ecs.id
}

output "aws_security_group_rds" {
  description = "The ID of the RDS security group"
  value       = aws_security_group.snipe-it-rds.id
}

output "aws_security_group_alb" {
  description = "The ID of the ALB security group"
  value       = aws_security_group.snipe-it-alb.id
}

output "public_subnet_ids" {
  description = "The IDs of the public subnets"
  value       = aws_subnet.snipe-public-subnet[*].id
}

output "private_subnet_ids" {
  description = "The IDs of the private subnets"
  value       = aws_subnet.snipe-private-subnet[*].id
}

