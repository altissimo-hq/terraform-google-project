output "name" {
  description = "Google Project Name (string)"
  value       = google_project.project.name
}

output "number" {
  description = "Google Project Number (string)"
  value       = google_project.project.number
}

output "project_id" {
  description = "Google Project ID (string)"
  value       = google_project.project.project_id
}

output "project_number" {
  description = "Google Project Number (string) [deprecated - use number instead]"
  value       = google_project.project.number
}

output "project_iam_policy" {
  description = "Google Project IAM Policy (list of binding objects, null if iam_policy is null)"
  value       = var.iam_policy == null ? null : jsondecode(data.google_iam_policy.project[0].policy_data)
}

output "iam_policy_etag" {
  description = "Etag of the applied project IAM policy (string, null if iam_policy is null). Reference it to make a resource wait until the policy is set; project_iam_policy does not, because it is known before apply."
  value       = one(google_project_iam_policy.project[*].etag)
}

output "unmanaged_project_services" {
  description = "Google Project Services that are enabled but are not managed by Terraform (list of strings)"
  value       = var.gcloud_command == null ? null : setsubtract(local.gcloud_service_names, var.services)
}

output "unmanaged_service_accounts" {
  description = "Google Service Accounts that exist but are not managed by Terraform (list of strings)"
  value       = var.gcloud_command == null ? null : setsubtract(local.gcloud_service_account_emails, local.service_account_emails)
}
