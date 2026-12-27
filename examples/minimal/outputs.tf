output "parameter_arns" {
  description = "ARNs of the parameters created by the example."
  value       = module.ssm_parameters.arns
}
