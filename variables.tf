variable "create" {
  description = "Whether to create the parameters. Set to false to produce a plan with no resources, useful for conditional composition from a parent module."
  type        = bool
  default     = true
  nullable    = false
}

variable "parameters" {
  description = <<-EOT
    Map of SSM parameters to create. Keys are the parameter names used by the module
    and must match the SSM naming rules (one to 2048 characters of letters, digits
    and the characters _.-/; a leading slash is allowed; the reserved prefixes aws and
    ssm are rejected). Each value accepts:
      type            String | StringList | SecureString. Required.
      value           The parameter value. Required. Treated as sensitive.
      description     Optional free-text description.
      tier            Standard | Advanced | Intelligent-Tiering. Defaults to Standard.
      data_type       text | aws:ec2:image | aws:ssm:integration. Defaults to text.
      key_id          KMS key ID, ARN or alias. Required when type is SecureString.
                      Pass null and the service encrypts with the account default
                      alias/aws/ssm key when combined with use_aws_managed_key = true.
      overwrite       Whether Terraform should overwrite an existing parameter of the
                      same name. Defaults to true.
      allowed_pattern Regex the value must match. Null means no pattern check.
      tags            Per-parameter tags, merged on top of default_tags.
  EOT
  type = map(object({
    type            = string
    value           = string
    description     = optional(string)
    tier            = optional(string, "Standard")
    data_type       = optional(string, "text")
    key_id          = optional(string)
    overwrite       = optional(bool, true)
    allowed_pattern = optional(string)
    tags            = optional(map(string), {})
  }))
  default  = {}
  nullable = false

  validation {
    condition     = alltrue([for p in var.parameters : contains(["String", "StringList", "SecureString"], p.type)])
    error_message = "Each parameters[*].type must be one of String, StringList or SecureString. Set the type field on the offending map entry."
  }

  validation {
    condition     = alltrue([for p in var.parameters : contains(["Standard", "Advanced", "Intelligent-Tiering"], p.tier)])
    error_message = "Each parameters[*].tier must be one of Standard, Advanced or Intelligent-Tiering. Set the tier field on the offending map entry."
  }

  validation {
    condition     = alltrue([for p in var.parameters : contains(["text", "aws:ec2:image", "aws:ssm:integration"], p.data_type)])
    error_message = "Each parameters[*].data_type must be one of text, aws:ec2:image or aws:ssm:integration. Set the data_type field on the offending map entry."
  }

  validation {
    condition     = alltrue([for p in var.parameters : p.type != "SecureString" || p.key_id != null])
    error_message = "SecureString parameters require a KMS key. Set key_id to a customer-managed KMS key ID, ARN or alias on each SecureString entry, or change the type."
  }

  validation {
    condition = alltrue([
      for name in keys(var.parameters) :
      can(regex("^/?[-a-zA-Z0-9_./]+$", name)) && length(name) >= 1 && length(name) <= 2048
    ])
    error_message = "Each parameter name must be 1 to 2048 characters of letters, digits and the characters _.-/, optionally starting with a slash. Rename the offending map key."
  }

  validation {
    condition = alltrue([
      for name in keys(var.parameters) :
      !can(regex("^/?(aws|ssm)([/_]|$)", lower(name)))
    ])
    error_message = "Parameter names must not start with the reserved prefixes aws or ssm (case-insensitive). Rename the offending map key."
  }

  validation {
    condition = alltrue([
      for p in var.parameters :
      p.type == "SecureString" || p.data_type != "aws:ec2:image" || can(regex("^ami-[0-9a-f]+$", p.value))
    ])
    error_message = "Parameters with data_type aws:ec2:image must hold a value in the form ami-<hex id>. Fix the value field on the offending entry."
  }
}

variable "default_tags" {
  description = "Tags merged onto every parameter. Per-parameter tags override keys of the same name."
  type        = map(string)
  default     = {}
  nullable    = false
}
