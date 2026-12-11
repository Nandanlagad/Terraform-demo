#output "igw_id" {
#value = data.aws_internet_gateway.neo_igw.id
#}

#output "igw_owner" {
#value = data.aws_internet_gateway.neo_igw.owner_id
#}

#output "attached_vpc" {
#value = data.aws_internet_gateway.neo_igw.attachments[0].vpc_id
#}
#output "github_deploy_role_arn" {
# description = "GitHub Actions deployment IAM role ARN"

#value = module.github_oidc.github_deploy_role_arn
#}