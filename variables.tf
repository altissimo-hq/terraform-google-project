variable "auto_create_network" {
  description = <<-EOT
    Defer default VPC network creation to the organization policy (defaults to true).
    When the organization enforces constraints/compute.skipDefaultNetworkCreation
    (recommended), keep this true so Terraform does not enable compute.googleapis.com
    to delete a default network that does not exist. Set to false if the organization
    does not enforce that policy and you do not want a default network.
  EOT
  type        = bool
  default     = true
  nullable    = false
}

variable "billing_account" {
  description = "Billing Account ID (defaults to null). When set, the project also gets a billing label with this ID in lowercase."
  type        = string
  default     = null
}

variable "deletion_policy" {
  description = "The deletion policy for the Project (ABANDON, DELETE, or PREVENT). Defaults to ABANDON."
  type        = string
  default     = "ABANDON"
  nullable    = false

  validation {
    condition     = contains(["ABANDON", "DELETE", "PREVENT"], var.deletion_policy)
    error_message = "deletion_policy must be one of \"ABANDON\", \"DELETE\", or \"PREVENT\"."
  }
}

variable "folder_id" {
  description = "Parent Google Folder ID (only one of org_id or folder_id may be specified)"
  type        = string
  default     = null
}

variable "iam_policy" {
  description = <<-EOT
    Authoritative IAM policy for the project: a map of role to members.
    When set (even to {}), it replaces every binding on the project, including
    service agent roles Google adds when an API is enabled, with these roles
    plus the service_accounts roles. null (the default) leaves the project's
    IAM policy alone; service_accounts roles are then granted additively.
  EOT
  type        = map(list(string))
  default     = null
}

variable "labels" {
  description = "A map of labels to assign to the project"
  type        = map(string)
  default     = {}
}

variable "project_id" {
  description = "Google Project ID"
  type        = string
}

variable "project_name" {
  description = "Google Project Display Name (defaults to project_id if not specified)"
  type        = string
  default     = null
}

variable "org_id" {
  description = "Parent Google Organization ID (only one of org_id or folder_id may be specified)"
  type        = string
  default     = null
}
