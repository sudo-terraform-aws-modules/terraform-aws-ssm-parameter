terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

data "aws_kms_alias" "ssm" {
  name = "alias/aws/ssm"
}

module "ssm_parameters" {
  source = "../.."

  parameters = {
    "/app/example/feature-flag" = {
      type  = "String"
      value = "enabled"
    }
    "/app/example/db-password" = {
      type   = "SecureString"
      value  = "change-me-after-apply"
      key_id = data.aws_kms_alias.ssm.target_key_id
    }
  }

  default_tags = {
    Application = "example"
    Environment = "dev"
  }
}
