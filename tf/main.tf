terraform {
  required_version = ">= 1.6"
}
variable "unused" {}
resource "null_resource"    "x" {
      triggers = { a = "b" }
}
