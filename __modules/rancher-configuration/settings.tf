resource "rancher2_setting" "global_settings" {
  for_each = var.global_settings

  name  = each.key
  value = try(tostring(each.value), jsonencode(each.value))
}