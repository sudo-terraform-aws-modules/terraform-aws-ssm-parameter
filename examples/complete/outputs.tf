output "parameter_arns" {
  description = "ARNs of the parameters created by the example."
  value       = module.ssm_parameters.arns
}

output "parameter_versions" {
  description = "Current versions of the parameters."
  value       = module.ssm_parameters.versions
}

output "kms_key_arn" {
  description = "ARN of the KMS key encrypting the SecureString parameters."
  value       = aws_kms_key.app.arn
}
