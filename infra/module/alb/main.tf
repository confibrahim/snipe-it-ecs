# This file contains the configuration for the Application Load Balancer (ALB) in AWS.

resource "aws_lb" "snipe-it-alb" {
  name               = "snipe-it-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.snipe-it-alb.id]
  subnets            = var.aws_subnets

  enable_deletion_protection = true

  tags = {
    Environment = "production"
  }
}

resource "aws_lb_target_group" "snipe-it-alb-tg" {
  name     = "snipe-it-alb-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.snipe-vpc.id
    health_check {
        path                = "/health"
        interval            = 30
        timeout             = 5
        healthy_threshold   = 2
        unhealthy_threshold = 2
        matcher             = "200-299"
    }
}

resource "aws_lb_listener" "snipe-it-alb-listener-http" {
  load_balancer_arn = aws_lb.snipe-it-alb.arn
  port              = 8080
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.snipe-it-alb-tg.arn
  }
}

resource "aws_lb_listener" "snipe-it-alb-listener-https" {
  load_balancer_arn = aws_lb.snipe-it-alb.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.snipe-it-alb-tg.arn
  }
}
