import {
  to = module.ecr.aws_ecr_repository.snipe-it-ecr
  id = "snipe-it-app"
}

module "ecr" {
  source      = "../../module/ecr"
  environment = "production"
  app_name    = "snipe-it-app"
}



