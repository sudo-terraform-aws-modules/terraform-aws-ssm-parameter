# Unit tests run against a mock provider, so they need no AWS credentials.
# Every validation on var.parameters gets a rejection case; the acceptance case
# asserts the resource graph expected on a happy-path plan.

mock_provider "aws" {}

run "plans_two_parameters_with_defaults" {
  command = plan

  variables {
    parameters = {
      "/app/example/flag" = {
        type  = "String"
        value = "on"
      }
      "/app/example/secret" = {
        type   = "SecureString"
        value  = "s3cret"
        key_id = "alias/aws/ssm"
      }
    }
  }

  assert {
    condition     = length(aws_ssm_parameter.this) == 2
    error_message = "Expected two parameters to be planned."
  }

  assert {
    condition     = aws_ssm_parameter.this["/app/example/flag"].type == "String"
    error_message = "Plain String parameter did not carry its type through."
  }

  assert {
    condition     = aws_ssm_parameter.this["/app/example/secret"].type == "SecureString"
    error_message = "SecureString parameter did not carry its type through."
  }

  assert {
    condition     = aws_ssm_parameter.this["/app/example/flag"].tier == "Standard"
    error_message = "Standard should be the default tier."
  }

  assert {
    condition     = aws_ssm_parameter.this["/app/example/flag"].data_type == "text"
    error_message = "text should be the default data_type."
  }

  assert {
    condition     = aws_ssm_parameter.this["/app/example/flag"].overwrite == true
    error_message = "overwrite should default to true so Terraform owns the value."
  }
}

run "merges_default_tags_into_each_parameter" {
  command = plan

  variables {
    default_tags = {
      Environment = "test"
      Team        = "platform"
    }
    parameters = {
      "/app/example/flag" = {
        type  = "String"
        value = "on"
        tags = {
          Role = "flag"
        }
      }
    }
  }

  assert {
    condition     = aws_ssm_parameter.this["/app/example/flag"].tags["Environment"] == "test"
    error_message = "default_tags should flow into each parameter."
  }

  assert {
    condition     = aws_ssm_parameter.this["/app/example/flag"].tags["Role"] == "flag"
    error_message = "Per-parameter tags should survive the merge."
  }
}

run "rejects_unknown_type" {
  command = plan

  variables {
    parameters = {
      "/app/bad" = {
        type  = "SecureBool"
        value = "x"
      }
    }
  }

  expect_failures = [var.parameters]
}

run "rejects_securestring_without_key_id" {
  command = plan

  variables {
    parameters = {
      "/app/example/secret" = {
        type   = "SecureString"
        value  = "s3cret"
        key_id = null
      }
    }
  }

  expect_failures = [var.parameters]
}

run "rejects_unknown_tier" {
  command = plan

  variables {
    parameters = {
      "/app/example/flag" = {
        type  = "String"
        value = "on"
        tier  = "Platinum"
      }
    }
  }

  expect_failures = [var.parameters]
}

run "rejects_unknown_data_type" {
  command = plan

  variables {
    parameters = {
      "/app/example/flag" = {
        type      = "String"
        value     = "on"
        data_type = "aws:ssm:magic"
      }
    }
  }

  expect_failures = [var.parameters]
}

run "rejects_reserved_aws_prefix" {
  command = plan

  variables {
    parameters = {
      "/aws/reserved/thing" = {
        type  = "String"
        value = "x"
      }
    }
  }

  expect_failures = [var.parameters]
}

run "rejects_reserved_ssm_prefix" {
  command = plan

  variables {
    parameters = {
      "/ssm/reserved/thing" = {
        type  = "String"
        value = "x"
      }
    }
  }

  expect_failures = [var.parameters]
}

run "rejects_bad_ami_value_for_image_data_type" {
  command = plan

  variables {
    parameters = {
      "/app/golden" = {
        type      = "String"
        value     = "not-an-ami"
        data_type = "aws:ec2:image"
      }
    }
  }

  expect_failures = [var.parameters]
}

run "create_false_produces_no_resources" {
  command = plan

  variables {
    create = false
    parameters = {
      "/app/example/flag" = {
        type  = "String"
        value = "on"
      }
    }
  }

  assert {
    condition     = length(aws_ssm_parameter.this) == 0
    error_message = "create = false must suppress every parameter resource."
  }
}
