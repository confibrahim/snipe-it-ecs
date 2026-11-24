terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

# Configure the S3 backend for Terraform state storage and locking. This ensures that the state file is stored remotely and prevents concurrent modifications.
  backend "s3" {
    bucket = "terraform-state-ibrahim-v2"
    key    = "terraform.tfstate"
    region = "eu-west-2"
    use_locking = true
  }
}




