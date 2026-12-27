output "arns" {
  description = "Map of parameter name to ARN, keyed by the input key."
  value       = { for k, p in aws_ssm_parameter.this : k => p.arn }
}

output "names" {
  description = "Map of input key to the fully-qualified parameter name as stored in SSM."
  value       = { for k, p in aws_ssm_parameter.this : k => p.name }
}

output "versions" {
  description = "Map of input key to the current parameter version as reported by SSM."
  value       = { for k, p in aws_ssm_parameter.this : k => p.version }
}

output "types" {
  description = "Map of input key to the parameter type (String, StringList or SecureString)."
  value       = { for k, p in aws_ssm_parameter.this : k => p.type }
}

output "tiers" {
  description = "Map of input key to the resolved parameter tier (Standard, Advanced or Intelligent-Tiering)."
  value       = { for k, p in aws_ssm_parameter.this : k => p.tier }
}
