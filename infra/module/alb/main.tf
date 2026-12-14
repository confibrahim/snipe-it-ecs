# This file contains the configuration for the Application Load Balancer (ALB) in AWS.

resource "aws_lb" "snipe-it-alb" {
  name               = "snipe-it-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.aws_security_group_alb]
  subnets            = var.public_subnet_ids

  enable_deletion_protection = false

  tags = {
    Environment = "production"
  }
}

resource "aws_lb_target_group" "snipe-it-alb-tg" {
  name_prefix = "tg"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

    health_check {
        path                = "/health"
        interval            = 30
        timeout             = 5
        healthy_threshold   = 2
        unhealthy_threshold = 2
        matcher             = "200-299"
    }

    lifecycle {
    create_before_destroy = true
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
  certificate_arn   = var.acm_certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.snipe-it-alb-tg.arn
  }
}
