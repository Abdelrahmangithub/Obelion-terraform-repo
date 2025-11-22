terraform {
  backend "s3" {
    bucket         = "my-terraform-state-bucket11399"
    key            = "first_instance/terraform.tfstate" # path within the bucket
    region         = "eu-north-1"
    dynamodb_table = "terraform-state-locking11399"
    encrypt        = true
    
  }
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
    region = "eu-north-1"
}