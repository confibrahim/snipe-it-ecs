terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket = "ecr-my-terraform-state"
    key    = "ecr/terraform.tfstate"
    region = "eu-west-2"
  }
}

