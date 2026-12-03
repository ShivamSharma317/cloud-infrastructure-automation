terraform {
  required_version = "~> 1.17.2"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0, < 8.0"
    }
  }
}
provider "aws" {
  region = var.region
  default_tags {
    tags = { Project = "cloud-infrastructure-automation", Environment = "portfolio-lab" }
  }
}
