variable "github_repository" {
  type        = string
  description = "The GitHub repository for which to configure OIDC"
}
variable "github_branch" {
  type        = string
  description = "The branch of the GitHub repository to use for OIDC"
}
variable "role_name" {
  type        = string
  description = "The name of the IAM role to create"
}
variable "ec2_instance_arn" {
  type        = string
  description = "EC2 instance ARN authorized for deployment"
}
variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "aws_account_id" {
  description = "AWS account ID"
  type        = string
}

variable "ec2_instance_id" {
  description = "EC2 instance ID for deployment"
  type        = string
}