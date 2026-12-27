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

resource "aws_kms_key" "app" {
  description             = "Application CMK for SSM SecureString parameters"
  enable_key_rotation     = true
  deletion_window_in_days = 30
}

resource "aws_kms_alias" "app" {
  name          = "alias/app-example-ssm"
  target_key_id = aws_kms_key.app.key_id
}

module "ssm_parameters" {
  source = "../.."

  default_tags = {
    Application = "example"
    Environment = "prod"
    ManagedBy   = "terraform"
  }

  parameters = {
    # Plain String with a value pattern guard
    "/app/example/log-level" = {
      type            = "String"
      value           = "info"
      description     = "Application log verbosity."
      allowed_pattern = "^(debug|info|warn|error)$"
    }

    # StringList for comma-separated feature flags
    "/app/example/feature-flags" = {
      type        = "StringList"
      value       = "flagA,flagB,flagC"
      description = "Comma-separated list of enabled feature flags."
    }

    # SecureString backed by a customer-managed key, Advanced tier for larger payload
    "/app/example/service-account-json" = {
      type        = "SecureString"
      value       = "{\"client_id\":\"replace-me\"}"
      description = "Encrypted service-account credentials."
      key_id      = aws_kms_key.app.arn
      tier        = "Advanced"
      overwrite   = true
      tags = {
        Secret = "true"
      }
    }

    # aws:ec2:image data type - pins an AMI reference
    "/app/example/golden-ami" = {
      type      = "String"
      value     = "ami-0123456789abcdef0"
      data_type = "aws:ec2:image"
    }

    # Intelligent-Tiering - auto-promotes to Advanced if the value grows past 4KB
    "/app/example/dynamic-config" = {
      type = "SecureString"
      value = jsonencode({
        version  = "1"
        features = ["a", "b", "c"]
      })
      tier   = "Intelligent-Tiering"
      key_id = aws_kms_key.app.arn
    }
  }
}
