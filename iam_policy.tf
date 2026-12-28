#
# Project IAM Policy
#

# Define the IAM Policy object to set on the Project
data "google_iam_policy" "project" {
  count = var.iam_policy == null ? 0 : 1
  dynamic "binding" {
    for_each = local.iam_policy
    content {
      role    = binding.key
      members = binding.value
    }
  }
}

# Set the IAM Policy on the Project (only when var.iam_policy is set)
resource "google_project_iam_policy" "project" {
  count       = var.iam_policy == null ? 0 : 1
  project     = google_project.project.project_id
  policy_data = data.google_iam_policy.project[0].policy_data

  # Wait for the services too: enabling an API creates its service agent, and
  # a policy that names an agent that doesn't exist yet is rejected.
  depends_on = [
    google_project_service.services,
    google_service_account.service_account,
  ]
}

# Without an authoritative policy, grant the service accounts' roles one by one
resource "google_project_iam_member" "service_account" {
  for_each = var.iam_policy == null ? {
    for pair in flatten([
      for account, config in var.service_accounts : [
        for role in coalesce(config.roles, []) : { account = account, role = role }
      ]
    ]) : "${pair.account}:${pair.role}" => pair
  } : {}
  project = google_project.project.project_id
  role    = each.value.role
  member  = google_service_account.service_account[each.value.account].member
}
