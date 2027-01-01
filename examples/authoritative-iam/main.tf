# A project whose whole IAM policy is managed here. Setting iam_policy (even
# to {}) replaces every binding on the project with these roles plus the
# service_accounts roles, including the service agent roles Google adds when
# an API is enabled, so list the ones your APIs need. PROJECT_NUMBER and
# PROJECT_ID in a member are replaced with the project's own values.

provider "google" {}

module "project" {
  # In your own config, use:
  #   source  = "altissimo-hq/project/google"
  #   version = "~> 3.0"
  source = "../.."

  project_id      = "my-project-id"
  org_id          = "123456789012"
  billing_account = "001122-334455-667788"

  services = [
    "run.googleapis.com",
  ]

  iam_policy = {
    "roles/owner" = [
      "group:platform-admins@example.com",
    ]
    "roles/run.serviceAgent" = [
      "serviceAccount:service-PROJECT_NUMBER@serverless-robot-prod.iam.gserviceaccount.com",
    ]
  }

  service_accounts = {
    app = {
      roles = ["roles/logging.logWriter"]
    }
  }
}

# Reference iam_policy_etag to make another resource wait until the policy is set.
output "iam_policy_etag" {
  value = module.project.iam_policy_etag
}
