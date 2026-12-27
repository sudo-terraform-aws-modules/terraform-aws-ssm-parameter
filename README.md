<!-- prettier-ignore-start -->
# terraform-aws-ssm-parameter

| [![Terraform CI](https://github.com/sudo-terraform-aws-modules/terraform-aws-ssm-parameter/actions/workflows/main.yml/badge.svg)](https://github.com/sudo-terraform-aws-modules/terraform-aws-ssm-parameter/actions/workflows/main.yml) | [![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.6-7B42BC?logo=terraform)](versions.tf) | [![AWS provider](https://img.shields.io/badge/aws%20provider-%3E%3D6.0-FF9900)](versions.tf) | [![License](https://img.shields.io/github/license/sudo-terraform-aws-modules/terraform-aws-ssm-parameter)](LICENSE) |
| --- | --- | --- | --- |

<img width="600" alt="SUDO x AWS" src="https://github.com/user-attachments/assets/f7044ff9-afce-4811-91c6-2f3c95635abb" />

Terraform module that creates one or many AWS Systems Manager parameters from a single typed map, with KMS enforcement for SecureString values, allowlist validation for tier and data type, and per-parameter tagging merged on top of module-level defaults.

The defaults are conservative: Standard tier, text data type, `overwrite = true` so Terraform owns the value, and the module rejects SecureString entries that do not supply a KMS key.

## Usage

```hcl
module "ssm_parameters" {
  source  = "sudo-terraform-aws-modules/ssm-parameter/aws"
  version = "1.0.0"

  default_tags = {
    Application = "example"
    Environment = "prod"
  }

  parameters = {
    "/app/example/log-level" = {
      type  = "String"
      value = "info"
    }
    "/app/example/db-password" = {
      type   = "SecureString"
      value  = "change-me-after-apply"
      key_id = aws_kms_key.app.arn
    }
  }
}
```

See [examples/minimal](examples/minimal) and [examples/complete](examples/complete).

## Things to know before you apply

**SecureString values live in state.** Terraform state holds the plaintext secret used for `value`. Use remote state with encryption and tight IAM, or rotate secrets through Secrets Manager and hold only the ARN in SSM.

**overwrite defaults to true.** Terraform always writes the value it computes; if a human edits the parameter in the console, the next apply reverts it. Set `overwrite = false` per entry when another system owns the value.

**Reserved name prefixes.** AWS reserves names that start with `aws` or `ssm` (case-insensitive). The module rejects them at plan time.

**Tier promotion is not automatic between Standard and Advanced.** Once a parameter is promoted to Advanced, it cannot be moved back. Use `Intelligent-Tiering` if the value may grow past 4 KB and you accept the one-way promotion.

**Required caller permissions.** The identity running `terraform apply` needs `ssm:PutParameter`, `ssm:GetParameters`, `ssm:DeleteParameter`, `ssm:ListTagsForResource`, `ssm:AddTagsToResource`, `ssm:RemoveTagsFromResource` on `arn:aws:ssm:<region>:<account>:parameter/*` for the names being managed, plus `kms:Encrypt`/`kms:Decrypt`/`kms:DescribeKey` on any CMK referenced by `key_id`.

<!-- prettier-ignore-end -->
