terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }

    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket = "terraform-state-ibrahim-v2"
    key    = "terraform.tfstate"
    region = "eu-west-2"
  }
}


provider "cloudflare" {
  # API token will be read from CLOUDFLARE_API_TOKEN environment variable
}





