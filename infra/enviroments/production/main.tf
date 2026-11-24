module "vpc" {
  source = "../../module/vpc" 
}

module "iam" {
  source = "../../module/iam"
  app_name = module.ecs.app_name

}   

module "acm" {
  source = "../../module/acm"
}

module "alb" {
  source = "../../module/alb"
  vpc_id = module.vpc.vpc_id 
  aws_security_groups = module.vpc.aws_security_group.snipe-it-alb.id
  aws_subnets = module.vpc.public_subnet_ids
}

module "ecr" {
  source = "../../module/ecr


  
  
}

module "ecs" {
  source = "../../module/ecs"
  vpc_id = module.vpc.vpc_id
  private_subnet_ids = module.vpc.aws_subnet.private[*].id
  aws_security_groups = module.vpc.aws_security_group.snipe-it-ecs.id
  execution_role_arn = module.iam.ecs_execution_role_arn
  image_url = module.ecr.ecr_repository_url
  image_tag = module.ecr.image_tag
  target_group_arn = module.alb.target_group_arn
  

}

module "rds" {
  source = "../../module/rds"
  vpc_security_group_ids = module.vpc.aws_security_group.snipe-it-rds.id
}

