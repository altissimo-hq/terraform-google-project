mock_provider "google" {
  mock_data "google_iam_policy" {
    defaults = {
      policy_data = "{\"bindings\":[]}"
    }
  }

  mock_resource "google_project" {
    defaults = {
      number = "987654321098"
    }
  }

  mock_resource "google_service_account" {
    defaults = {
      email  = "app-runner@my-project-id.iam.gserviceaccount.com"
      member = "serviceAccount:app-runner@my-project-id.iam.gserviceaccount.com"
    }
  }
}

mock_provider "external" {}

run "minimal_defaults_plan_cleanly" {
  command = plan

  variables {
    project_id = "my-project-id"
    folder_id  = "123456789012"
  }

  assert {
    condition     = google_project.project.auto_create_network == true
    error_message = "Expected auto_create_network to default to true."
  }

  assert {
    condition     = google_project.project.deletion_policy == "ABANDON"
    error_message = "Expected deletion_policy to default to ABANDON."
  }

  assert {
    condition     = google_project.project.name == "my-project-id"
    error_message = "Expected project name to default to project_id."
  }

  assert {
    condition     = output.project_iam_policy == null
    error_message = "Expected project_iam_policy output to be null when iam_policy is null."
  }

  assert {
    condition     = output.iam_policy_etag == null
    error_message = "Expected iam_policy_etag output to be null when iam_policy is null."
  }

  assert {
    condition     = output.unmanaged_project_services == null
    error_message = "Expected unmanaged_project_services to be null when gcloud_command is null."
  }

  assert {
    condition     = output.unmanaged_service_accounts == null
    error_message = "Expected unmanaged_service_accounts to be null when gcloud_command is null."
  }
}

run "explicit_network_deletion_policy_and_billing_label" {
  command = plan

  variables {
    project_id          = "my-project-id"
    org_id              = "123456789012"
    billing_account     = "012345-6789AB-CDEF01"
    auto_create_network = false
    deletion_policy     = "DELETE"
    labels = {
      environment = "dev"
    }
  }

  assert {
    condition     = google_project.project.auto_create_network == false
    error_message = "Expected auto_create_network to honor explicit false."
  }

  assert {
    condition     = google_project.project.deletion_policy == "DELETE"
    error_message = "Expected deletion_policy to honor DELETE."
  }

  assert {
    condition     = google_project.project.labels["billing"] == "012345-6789ab-cdef01"
    error_message = "Expected billing label to be lowercased billing_account."
  }

  assert {
    condition     = google_project.project.labels["environment"] == "dev"
    error_message = "Expected custom labels to be preserved."
  }
}

run "authoritative_iam_replaces_placeholders_and_merges_sa_roles" {
  command = apply

  variables {
    project_id = "my-project-id"
    folder_id  = "123456789012"
    iam_policy = {
      "roles/run.serviceAgent" = [
        "serviceAccount:service-PROJECT_NUMBER@serverless-robot-prod.iam.gserviceaccount.com",
      ]
    }
    service_accounts = {
      app-runner = {
        roles = ["roles/logging.logWriter"]
      }
    }
  }

  assert {
    condition     = length(google_project_iam_policy.project) == 1
    error_message = "Expected authoritative google_project_iam_policy when iam_policy is set."
  }

  assert {
    condition     = length(google_project_iam_member.service_account) == 0
    error_message = "Expected no additive service_account IAM members when iam_policy is set."
  }

  assert {
    condition     = contains(local.iam_policy["roles/run.serviceAgent"], "serviceAccount:service-987654321098@serverless-robot-prod.iam.gserviceaccount.com")
    error_message = "Expected PROJECT_NUMBER placeholder to be replaced in iam_policy."
  }

  assert {
    condition     = contains(local.iam_policy["roles/logging.logWriter"], "serviceAccount:app-runner@my-project-id.iam.gserviceaccount.com")
    error_message = "Expected service account roles to be merged into local.iam_policy."
  }
}

run "invalid_deletion_policy_fails" {
  command = plan

  variables {
    project_id      = "my-project-id"
    folder_id       = "123456789012"
    deletion_policy = "INVALID"
  }

  expect_failures = [
    var.deletion_policy,
  ]
}

run "both_org_and_folder_fails" {
  command = plan

  variables {
    project_id = "my-project-id"
    org_id     = "123456789012"
    folder_id  = "987654321098"
  }

  expect_failures = [
    google_project.project,
  ]
}
