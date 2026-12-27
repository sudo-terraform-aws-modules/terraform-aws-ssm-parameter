resource "aws_ssm_parameter" "this" {
  for_each = var.create ? var.parameters : {}

  name            = each.key
  type            = each.value.type
  value           = each.value.value
  description     = each.value.description
  tier            = each.value.tier
  data_type       = each.value.data_type
  key_id          = each.value.key_id
  overwrite       = each.value.overwrite
  allowed_pattern = each.value.allowed_pattern

  tags = merge(var.default_tags, each.value.tags)
}
