module "network" {
  source              = "./modules/network"
  vpc_cidr            = var.main_vpc_cidr
  subnet_1_cidr       = var.main_subnet_1_cidr
  subnet_1_name       = var.main_subnet_1_name
  subnet_2_name       = var.main_subnet_2_name
  subnet_2_cidr       = var.main_subnet_2_cidr
  az_1                = var.main_az_1
  az_2                = var.main_az_2
  security_group_name = var.main_security_group_name
  route_table_name    = var.main_route_table_name

  igw_name                 = var.main_igw_name
  vpc_name                 = var.main_vpc_name
  db_subnet_name           = var.db_subnet_name
  db_subnet_cidr           = var.db_subnet_cidr
  db_subnet_az             = var.db_subnet_az
  private_route_table_name = var.main_private_route_table_name
  app_subnet_cidr          = var.app_subnet_cidr
  app_subnet_name          = var.app_subnet_name
  app_subnet_az            = var.app_subnet_az

}

locals {

  ami_id        = "ami-0eef9d717347382c1"
  instance_type = "t3.micro"
  instance_name = "web-instance"
}
module "compute" {

  source = "./modules/compute"

  ami_id = local.ami_id

  instance_type = local.instance_type

  subnet_id = module.network.subnet_1_id

  security_group_id    = module.network.security_group_id
  iam_instance_profile = module.iam.instance_profile_name

  instance_name = local.instance_name
  key_name      = "web-instance-key"

}
module "compute_app" {
  source = "./modules/compute"

  ami_id            = local.ami_id
  instance_type     = local.instance_type
  subnet_id         = module.network.app_subnet_id
  security_group_id = module.app_security_group.security_group_id

  instance_name = "app-instance"
  key_name      = "web-instance-key"
}
module "network_dev" {
  source = "./modules/network"

  vpc_cidr            = var.dev_vpc_cidr
  subnet_1_cidr       = var.dev_subnet_1_cidr
  subnet_1_name       = var.dev_subnet_1_name
  subnet_2_name       = var.dev_subnet_2_name
  subnet_2_cidr       = var.dev_subnet_2_cidr
  az_1                = var.dev_az_1
  az_2                = var.dev_az_2
  security_group_name = var.dev_security_group_name
  route_table_name    = var.dev_route_table_name
  igw_name            = var.dev_igw_name
  vpc_name            = var.dev_vpc_name
}
module "compute_dev" {
  source            = "./modules/compute"
  ami_id            = local.ami_id
  instance_type     = local.instance_type
  subnet_id         = module.network_dev.subnet_1_id
  security_group_id = module.network_dev.security_group_id
  instance_name     = "dev-instance"
  key_name          = "web-instance-key"
}
module "alb_prod" {
  source = "./modules/alb"

  vpc_id = module.network.vpc_id

  subnet_ids = [
    module.network.subnet_1_id,
    module.network.subnet_2_id
  ]

  # Existing target group - port 80
  instance_ids = [module.compute.instance_id]

  # New application target group - port 5000

  create_app_target_group = true

  alb_name                = "prod-alb"
  target_group_name       = "prod-alb-tg"
  alb_security_group_name = "prod-alb-sg"
  target_port             = 80
}
module "app_security_group" {
  source = "./modules/app-security-group"

  vpc_id = module.network.vpc_id

  security_group_name = "prod-app-sg"

  alb_security_group_id = module.alb_prod.security_group_id

  ssh_cidr = "103.150.138.238/32"
}
resource "aws_lb_target_group_attachment" "prod_app_attachment" {
  target_group_arn = module.alb_prod.app_target_group_arn
  target_id        = module.compute_app.instance_id
  port             = 5000
}
module "alb_dev" {
  source                  = "./modules/alb"
  vpc_id                  = module.network_dev.vpc_id
  subnet_ids              = [module.network_dev.subnet_1_id, module.network_dev.subnet_2_id]
  instance_ids            = [module.compute_dev.instance_id]
  alb_name                = "dev-alb"
  target_group_name       = "dev-alb-tg"
  alb_security_group_name = "dev-alb-sg"
  target_port             = 80

}
data "aws_iam_policy_document" "ec2_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}
data "aws_iam_policy_document" "db_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["rds.amazonaws.com"]
    }
  }
}

module "iam" {
  source = "./modules/iam"

  # Existing EC2 IAM role
  role_name          = var.iam_role_name
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json

  # New DB IAM role
  db_role_name          = var.iam_role_name_db
  db_assume_role_policy = data.aws_iam_policy_document.db_assume.json
}
module "compute_db" {
  source            = "./modules/compute"
  ami_id            = local.ami_id
  instance_type     = local.instance_type
  subnet_id         = module.network.db_subnet_id
  security_group_id = module.network.security_group_id
  instance_name     = "db-instance"
  key_name          = "web-instance-key"
}



data "aws_caller_identity" "current" {}

module "github_oidc" {
  source = "./modules/github-oidc"

  github_repository = "Nandanlagad/docker-aws-project"
  github_branch     = "main"

  role_name = "github-actions-deploy-role"

  aws_account_id = data.aws_caller_identity.current.account_id
  aws_region     = "ap-south-1"

  ec2_instance_id  = module.compute.instance_id
  ec2_instance_arn = module.compute.instance_arn
}
