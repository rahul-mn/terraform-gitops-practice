provider "aws" {
  region = "us-east-2"
}

terraform {
  required_providers {
    aws = {
        source = "hashicorp/aws"
    }
  }
  backend "s3" {
    bucket         = "gtn-tfstate-bucket"
    key            = "assessment.tfstate"
    region = "us-east-2"
  }
}

module "vpc" {
  source = "../../../modules/vpc"
  project_name = "the-foundation"
  environment = "dev"

}

# module "postgres" {
#   source = "../../../modules/postgres-rds"
# }