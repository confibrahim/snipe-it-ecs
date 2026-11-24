output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.snipe-vpc.id
}

output "vpc_cidr_block" {
  description = "The CIDR block of the VPC"
  value       = aws_vpc.snipe-vpc.cidr_block
}

output "aws_security_groups" {
  description = "The IDs of the security groups"
  value       = [
    aws_security_group.snipe-it-ecs.id,
    aws_security_group.snipe-it-alb.id,
    aws_security_group.snipe-it-rds.id
  ]
}

output "public_subnet_ids" {
  description = "The IDs of the public subnets"
  value       = aws_subnet.snipe-public-subnet[*].id
}

output "private_subnet_ids" {
  description = "The IDs of the private subnets"
  value       = aws_subnet.snipe-private-subnet[*].id
}

