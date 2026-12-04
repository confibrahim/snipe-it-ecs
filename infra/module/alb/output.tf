output "alb_target_group_arn" {
  description = "The ARN of the ALB target group."
  value       = aws_lb_target_group.snipe-it-alb-tg.arn
}

output "dns_name" {
  description = "The DNS Name of the ALB resource"
  value = aws_lb.snipe-it-alb.dns_name
}

