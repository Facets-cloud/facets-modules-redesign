# Define your locals here
#
# var.instance declares spec/metadata attributes with optional(), so an attribute the
# blueprint omits arrives as null rather than being absent. lookup() then returns that
# null instead of its default, and the next lookup()/conditional fails at plan time
# ("argument must not be null" / "Null condition"). Read each value with try() and
# fall back to its default whenever it is null.
locals {
  user_defined_tags       = try(coalesce(var.instance.metadata.tags, {}), {})
  override_default_name   = try(coalesce(var.instance.spec.override_default_name, false), false)
  override_name           = try(coalesce(var.instance.spec.override_name, ""), "")
  description             = try(var.instance.spec.description, null)
  kms_key_id              = try(var.instance.spec.kms_key_id, null)
  policy                  = try(var.instance.spec.policy, null)
  recovery_window_in_days = try(var.instance.spec.recovery_window_in_days, null)
  rotation_enabled        = try(coalesce(var.instance.spec.rotation.enabled, false), false)
  rotation_lambda_arn     = try(var.instance.spec.rotation.lambda_arn, null)
  rotation_rules          = try(var.instance.spec.rotation.rotation_rules, null)
  rotate_immediately      = try(coalesce(var.instance.spec.rotation.rotate_immediately, false), false)
  secrets                 = try(coalesce(var.instance.spec.secrets, {}), {})
}
