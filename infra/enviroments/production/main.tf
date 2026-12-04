module "vpc" {
  source = "../../module/vpc"

}

module "iam" {
  source   = "../../module/iam"
  app_name = "snipe-it-app"
  db_password_secret_arn = module.rds.db_password_secret_arn[0].secret_arn
  app_key_secret_arn = data.aws_secretsmanager_secret.app_key_secret.arn
  kms_key_arn = module.rds.kms_key_arn
  efs_mount_arn = module.efs.efs_mount_arn
}

module "acm" {
  source      = "../../module/acm"
  domain_name = "app.confibrahim.co.uk"
}

data "cloudflare_zone" "confibrahim_zone" {
  filter = {
    name = "confibrahim.co.uk"
  }
}

resource "cloudflare_dns_record" "app" {
  zone_id = data.cloudflare_zone.confibrahim_zone.id
  name    = "app.confibrahim.co.uk"
  type    = "CNAME"
  content = module.alb.dns_name
  proxied = false
  ttl     = 1
}

module "alb" {
  source                 = "../../module/alb"
  vpc_id                 = module.vpc.vpc_id
  aws_security_group_alb = module.vpc.aws_security_group_alb
  public_subnet_ids      = module.vpc.public_subnet_ids
  acm_certificate_arn    = module.acm.acm_certificate_arn
}

module "ecr" {
  source      = "../../module/ecr"
  environment = "production"
  app_name    = "snipe-it-app"
}

data "aws_secretsmanager_secret" "app_key_secret" {
  name = "APP_KEY"
}

module "ecs" {
  source                 = "../../module/ecs"
  private_subnet_ids     = module.vpc.private_subnet_ids
  aws_security_group_ecs = module.vpc.aws_security_group_ecs
  execution_role_arn     = module.iam.ecs_execution_role_arn
  task_role_arn          = module.iam.ecs_task_role_arn
  image                  = "${module.ecr.ecr_repository_url}:${module.ecr.image_tag}"
  target_group_arn       = module.alb.alb_target_group_arn
  efs_mount_arn          = module.efs.efs_mount_arn
  efs_file_system_id     = module.efs.efs_file_system_id

  #ECS Enviroment variable from RDS module outputs
  db_host                = module.rds.db_host
  db_port                = module.rds.db_port
  db_name                = module.rds.db_name
  db_username            = module.rds.username
  app_url                = "https://app.confibrahim.co.uk"
  db_password_secret_arn = module.rds.db_password_secret_arn[0].secret_arn
  app_key_secret_arn  = data.aws_secretsmanager_secret.app_key_secret.arn
}

module "efs" {
  source = "../../module/efs"
  private_subnet_ids = module.vpc.private_subnet_ids
  security_group_ecs = module.vpc.aws_security_group_ecs
}

module "rds" {
  source                 = "../../module/rds"
  aws_security_group_rds = module.vpc.aws_security_group_rds
  private_subnet_ids     = module.vpc.private_subnet_ids
}

