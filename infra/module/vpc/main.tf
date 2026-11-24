# This file contains the VPC configuration for the Snipe-IT application.

# The VPC is responsible for providing a secure and isolated network environment for the Snipe-IT application and its associated resources.

resource "aws_vpc" "snipe-vpc" {
  cidr_block = "10.0.0.0/22"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "snipe-vpc"
    Environment = "production"
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}
# 2 Public Subnets created by the count parameter with eips on launch, each in a different AZ
resource "aws_subnet" "snipe-public-subnet" {
  count      = 2
  vpc_id     = aws_vpc.snipe-vpc.id
  cidr_block = cidrsubnet(aws_vpc.snipe-vpc.cidr_block, 3, count.index) 
  availability_zone = data.aws_availability_zones.available.names[count.index]  
  
  map_public_ip_on_launch = true

  tags = {
    Name = "public-${count.index + 1}"
    Environment = "production"
  }
}
# Private Subnets created with cidrsubnet function instead of hardcoding, each in a different AZ
resource "aws_subnet" "snipe-private-subnet" {
  count      = 2
  vpc_id     = aws_vpc.snipe-vpc.id
  cidr_block = cidrsubnet(aws_vpc.snipe-vpc.cidr_block, 3, count.index + 2) 
  availability_zone = data.aws_availability_zones.available.names[count.index]  

  tags = {
    Name = "private-${count.index + 1}"
    Environment = "production"
  }
}

resource "aws_internet_gateway" "snipe-igw" {
  vpc_id = aws_vpc.snipe-vpc.id

  tags = {
    Name = "my-app-igw"
  }
}

# Only create NAT Gateway for production
resource "aws_eip" "snipe-nat-eip" {
  count  = var.environment == "production" ? 1 : 0
  domain = "vpc"
}

resource "aws_nat_gateway" "snipe-nat-gateway" {
  count         = var.environment == "production" ? 1 : 0
  allocation_id = aws_eip.snipe-nat-eip[0].id
  subnet_id     = aws_subnet.snipe-public-subnet[0].id

  depends_on = [aws_internet_gateway.snipe-igw]
}

resource "aws_route_table" "snipe-rtb-public" {
  vpc_id = aws_vpc.snipe-vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.snipe-igw.id
  }

  tags = {
    Name = "snipe-rtb-public"
  }
}

resource "aws_route_table" "snipe-rtb-private" {
  vpc_id = aws_vpc.snipe-vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.snipe-nat-gateway[1].id

  }

  tags = {
    Name = "snipe-rtb-private"
  }
}

# Associate subnets with route tables
resource "aws_route_table_association" "public" {
  count          = 2
  subnet_id      = aws_subnet.snipe-public-subnet[count.index].id
  route_table_id = aws_route_table.snipe-rtb-public.id
}

resource "aws_route_table_association" "private" {
  count          = 2
  subnet_id      = aws_subnet.snipe-private-subnet[count.index].id
  route_table_id = aws_route_table.snipe-rtb-private.id
}

# ALB Security Group - accepts traffic from internet

resource "aws_security_group" "snipe-it-alb" {
  name        = "snipe-it-alb"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.snipe-vpc.id
  
  tags = {
    Name = "snipe-it-alb"
  }
}

resource "aws_vpc_security_group_ingress_rule" "snipe-it-alb-https" {
  security_group_id = aws_security_group.snipe-it-alb.id 
  referenced_security_group_id = aws_security_group.snipe-it-ecs.id
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
}

resource "aws_vpc_security_group_ingress_rule" "snipe-it-alb-http" {
  security_group_id = aws_security_group.snipe-it-alb.id
  referenced_security_group_id = aws_security_group.snipe-it-ecs.id
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "snipe-it-alb-8080" {
  security_group_id = aws_security_group.snipe-it-alb.id
  referenced_security_group_id = aws_security_group.snipe-it-ecs.id
  from_port         = 8080
  ip_protocol       = "tcp"
  to_port           = 8080
}

resource "aws_vpc_security_group_egress_rule" "snipe-it-alb-egress" {
  security_group_id = aws_security_group.snipe-it-alb.id
  cidr_ipv4       = "0.0.0.0/0"
  from_port   = 0
  ip_protocol       = "-1" # semantically equivalent to all ports
  to_port     = 0
}

# ECS Security Group - ONLY accepts traffic from ALB

resource "aws_security_group" "snipe-it-ecs" {
  name        = "snipe-it-ecs"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.snipe-vpc.id
  
  tags = {
    Name = "snipe-it-ecs"
  }
}

resource "aws_vpc_security_group_ingress_rule" "snipe-it-ecs" {
  security_group_id = aws_security_group.snipe-it-ecs.id
  referenced_security_group_id = aws_security_group.snipe-it-alb.id
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_egress_rule" "snipe-it-ecs" {
  security_group_id = aws_security_group.snipe-it-ecs.id
  cidr_ipv4       = "0.0.0.0/0"
  from_port   = 0
  ip_protocol       = "-1" # semantically equivalent to all ports
  to_port     = 0
}

# RDS Security Group - ONLY accepts traffic from ECS

resource "aws_security_group" "snipe-it-rds" {
  name        = "snipe-it-rds"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.snipe-vpc.id
  
  tags = {
    Name = "snipe-it-rds"
  }
}

resource "aws_vpc_security_group_ingress_rule" "snipe-it-rds-ingress" {
  security_group_id = aws_security_group.snipe-it-rds.id
  referenced_security_group_id = aws_security_group.snipe-it-ecs.id
  from_port         = 3306
  ip_protocol       = "tcp"
  to_port           = 3306
}

resource "aws_vpc_security_group_egress_rule" "snipe-it-rds-egress" {
  security_group_id = aws_security_group.snipe-it-rds.id
  referenced_security_group_id = aws_security_group.snipe-it-ecs.id
  cidr_ipv4       = "0.0.0.0/0"
  from_port   = 0
  ip_protocol       = "-1" # semantically equivalent to all ports
  to_port     = 0
}

