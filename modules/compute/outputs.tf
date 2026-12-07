output "instance_id" {
  value       = aws_instance.web_instance.id
  description = "ID of the web instance"

}
output "instance_arn" {
  value       = aws_instance.web_instance.arn
  description = "ARN of the web instance"
}
