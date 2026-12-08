# The prod stage. Connect it to the state bucket once (the bootstrap prints the command):
#   terraform init -backend-config="bucket=<state bucket>"
terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
  }

  backend "s3" {
    key          = "prod/terraform.tfstate"
    region       = "eu-central-1"
    encrypt      = true
    use_lockfile = true
  }
}

locals {
  tags = {
    Project   = "it-workshop"
    Stage     = "prod"
    ManagedBy = "terraform"
  }
}

provider "aws" {
  region = "eu-central-1"
  default_tags {
    tags = local.tags
  }
}

# CloudFront's firewall must be created in us-east-1.
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
  default_tags {
    tags = local.tags
  }
}

module "todo" {
  source = "../../modules/todo"
  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  stage    = "prod"
  vpc_cidr = "10.20.0.0/16"

  # How many copies of the API run at the same time.
  app_copies = 2

}

output "url" {
  value = module.todo.url
}

output "github_variables" {
  value = module.todo.github_variables
}
