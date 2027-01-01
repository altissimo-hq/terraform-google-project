# A project in a folder, with billing, two APIs and a service account.
# The project's IAM policy is left alone: the service account's roles are
# granted one by one, next to whatever bindings the project already has.

provider "google" {}

module "project" {
  # In your own config, use:
  #   source  = "altissimo-hq/project/google"
  #   version = "~> 3.0"
  source = "../.."

  project_id      = "my-project-id"
  project_name    = "My Project"
  folder_id       = "123456789012"
  billing_account = "001122-334455-667788"

  services = [
    "run.googleapis.com",
    "secretmanager.googleapis.com",
  ]

  service_accounts = {
    app = {
      display_name = "App"
      description  = "Runs the app on Cloud Run"
      roles = [
        "roles/secretmanager.secretAccessor",
      ]
    }
  }

  labels = {
    environment = "dev"
  }
}

output "project_number" {
  value = module.project.number
}

output "app_service_account" {
  value = module.project.service_accounts["app"].email
}
