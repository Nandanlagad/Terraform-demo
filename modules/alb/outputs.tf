output "alb_id" {
  value = aws_lb.alb.id
}

output "alb_arn" {
  value = aws_lb.alb.arn
}

output "alb_dns_name" {
  value = aws_lb.alb.dns_name
}

output "target_group_arn" {
  value = aws_lb_target_group.alb_target_group.arn
}

output "security_group_id" {
  value = aws_security_group.alb_sg.id
}
output "app_target_group_arn" {
  value = var.create_app_target_group ? aws_lb_target_group.app_target_group[0].arn : null
}