terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
  }

  # The bootstrap creates the bucket that holds the other states, so its own state
  # stays local (terraform.tfstate in this folder, never committed). Keep a copy of
  # that file somewhere safe until the teardown in session 10.
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = "it-workshop"
      Stage     = "shared"
      ManagedBy = "terraform"
    }
  }
}
