output "alb_target_group_arn" {
  description = "The ARN of the ALB target group."
  value       = aws_lb_target_group.snipe-it-alb-tg.arn
}

