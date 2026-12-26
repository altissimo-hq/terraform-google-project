variable "auto_create_network" {
  description = "Automatically create a default VPC network (defaults to false)"
  type        = bool
  default     = false
}

variable "billing_account" {
  description = "Billing Account ID (defaults to null). When set, the project also gets a billing label with this ID in lowercase."
  type        = string
  default     = null
}

variable "deletion_policy" {
  description = "The deletion policy for the Project (ABANDON, DELETE, or PREVENT). If not specified, skip_delete is used."
  type        = string
  default     = null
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

variable "skip_delete" {
  description = "DEPRECATED: Use deletion_policy instead. Skip deletion of the Project when the Terraform resource is deleted (defaults to true)"
  type        = bool
  default     = true
}
