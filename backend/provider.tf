terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws" # AWS Provider
      version = "~> 5.0" 
    }
  }
}

provider "aws" {
    region = "eu-north-1"
}