# Altissimo - Google Project (Terraform Module)

[![Validate](https://github.com/altissimo-hq/terraform-google-project/actions/workflows/validate.yaml/badge.svg)](https://github.com/altissimo-hq/terraform-google-project/actions/workflows/validate.yaml)
[![Terraform Registry](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fregistry.terraform.io%2Fv1%2Fmodules%2Faltissimo-hq%2Fproject%2Fgoogle&query=%24.version&label=Terraform%20Registry&prefix=v&logo=terraform&logoColor=white&color=7B42BC)](https://registry.terraform.io/modules/altissimo-hq/project/google/latest)
[![Downloads](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fregistry.terraform.io%2Fv1%2Fmodules%2Faltissimo-hq%2Fproject%2Fgoogle&query=%24.downloads&label=downloads&color=blue)](https://registry.terraform.io/modules/altissimo-hq/project/google/latest)
[![Terraform >=1.3](https://img.shields.io/badge/Terraform-%3E%3D1.3-844FBA?logo=terraform&logoColor=white)](https://github.com/altissimo-hq/terraform-google-project/blob/main/versions.tf)
[![Google Provider >=6.0](https://img.shields.io/badge/google-%3E%3D6.0-4285F4?logo=googlecloud&logoColor=white)](https://registry.terraform.io/providers/hashicorp/google/latest)
[![External Provider >=2.2.0](https://img.shields.io/badge/external-%3E%3D2.2.0-5C4EE5?logo=hashicorp&logoColor=white)](https://registry.terraform.io/providers/hashicorp/external/latest)
[![Agent Skill](https://img.shields.io/badge/Agent_Skill-altissimo--hq%2Fagent--skills-0A7EA4)](https://github.com/altissimo-hq/agent-skills)
[![License](https://img.shields.io/github/license/altissimo-hq/terraform-google-project)](https://github.com/altissimo-hq/terraform-google-project/blob/main/LICENSE)

A Terraform module that creates a Google Cloud project, enables its APIs, creates its service accounts and grants their roles, and can optionally manage the project's whole IAM policy.

Published on the Terraform Registry as [`altissimo-hq/project/google`](https://registry.terraform.io/modules/altissimo-hq/project/google).

## Usage

```hcl
module "project" {
  source  = "altissimo-hq/project/google"
  version = "~> 3.0"

  project_id      = "my-project-id"
  folder_id       = "123456789012" # or org_id
  billing_account = "001122-334455-667788"

  services = ["run.googleapis.com"]

  service_accounts = {
    app = {
      display_name = "App"
      roles        = ["roles/logging.logWriter"]
    }
  }
}
```

More in [`examples/`](examples):

* [`basic`](examples/basic): a project with APIs and a service account, leaving the project's IAM policy alone.
* [`authoritative-iam`](examples/authoritative-iam): a project whose whole IAM policy is managed by Terraform.

## Behavior to know

* **Parent:** set exactly one of `org_id` or `folder_id`.
* **Default VPC network (`auto_create_network`):** defaults to `true` (since 3.0.0), deferring to your organization's policy. Altissimo recommends enforcing `constraints/compute.skipDefaultNetworkCreation` on the organization so GCP never creates a default network and Terraform does not have to enable `compute.googleapis.com` to delete one that does not exist. If your org does not enforce that policy and you do not want a default VPC network on the project, set `auto_create_network = false`.
* **Removing a service disables it.** Each entry in `services` is a `google_project_service` with `disable_on_destroy` and `disable_dependent_services` on, so taking an API out of the list turns it off, along with every API that depends on it.
* **Billing label:** when `billing_account` is set, the project gets a `billing` label with the billing account ID in lowercase. Your own `labels` win if they set `billing` too.
* **Deleting the project:** by default the project is abandoned, not deleted, when it leaves your config (`deletion_policy = "ABANDON"`). Set `deletion_policy = "DELETE"` to delete it, or `"PREVENT"` to refuse.
* **Drift reports:** set `gcloud_command` (for example `"gcloud"`) to fill the `unmanaged_project_services` and `unmanaged_service_accounts` outputs. The module then runs that gcloud command, through the `external` provider, on the machine running Terraform, so gcloud must be installed and logged in there. Without it, both outputs are null.

## Upgrading from 2.x

* **`auto_create_network` now defaults to `true`** (was `false`). Existing projects that left it unset plan an in-place `auto_create_network = false -> true` update; the Google provider does not modify existing projects or networks on update, so this is state-only and does not replace the project. For **new** projects in an org that does not enforce `constraints/compute.skipDefaultNetworkCreation`, set `auto_create_network = false` if you do not want a default VPC network.
* **`skip_delete` has been removed.** Replace `skip_delete = true` with `deletion_policy = "ABANDON"` (the default) or `skip_delete = false` with `deletion_policy = "DELETE"`.
* **`project_number` output has been removed.** Use `number` instead.

## Project IAM

* **`iam_policy = null` (the default since 2.0.0)** leaves the project's IAM policy alone. Roles listed under `service_accounts.*.roles` are granted one by one with `google_project_iam_member`.
* **Any map, even `{}`, makes the policy authoritative.** `google_project_iam_policy` replaces every binding on the project with the roles in `iam_policy` plus the `service_accounts` roles. That includes the service agent roles Google adds when an API is enabled, so list those you need (members can use the `PROJECT_NUMBER` and `PROJECT_ID` placeholders, e.g. `serviceAccount:service-PROJECT_NUMBER@gcp-sa-pubsub.iam.gserviceaccount.com`). Read the plan carefully.
* **The policy is set after the services are enabled,** so agents that Google creates when an API is enabled exist by then. Some agents are created only on first use (Artifact Registry and Firestore, for example). Create those with `google_project_service_identity`, setting `project = module.<name>.services["<api>"].project` so it waits for the API, and put its `member` in `iam_policy`.
* **Upgrading from 1.x:** configs that set `iam_policy` see no change. A config that left it out (and so had the authoritative `{}` default) plans to **destroy** `google_project_iam_policy`. **Don't apply that plan:** destroying this resource sets an empty IAM policy on the project, which removes every binding and locks out anyone without organization-level access. Before the first 2.0.0 apply, either set `iam_policy = {}` to keep managing the policy, or, to stop managing it and leave the live policy as it is, run `terraform state rm 'module.<name>.google_project_iam_policy.project[0]'`. (A `removed` block doesn't work here, because the module still declares the resource with `count = 0`.)

---

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3 |
| <a name="requirement_external"></a> [external](#requirement\_external) | >= 2.2.0 |
| <a name="requirement_google"></a> [google](#requirement\_google) | >= 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_external"></a> [external](#provider\_external) | >= 2.2.0 |
| <a name="provider_google"></a> [google](#provider\_google) | >= 6.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [google_project.project](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project) | resource |
| [google_project_iam_member.service_account](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_iam_member) | resource |
| [google_project_iam_policy.project](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_iam_policy) | resource |
| [google_project_service.services](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_service) | resource |
| [google_service_account.service_account](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/service_account) | resource |
| [external_external.gcloud_iam_service_accounts_list](https://registry.terraform.io/providers/hashicorp/external/latest/docs/data-sources/external) | data source |
| [external_external.gcloud_services_list](https://registry.terraform.io/providers/hashicorp/external/latest/docs/data-sources/external) | data source |
| [google_iam_policy.project](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/iam_policy) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_auto_create_network"></a> [auto\_create\_network](#input\_auto\_create\_network) | Defer default VPC network creation to the organization policy (defaults to true).<br/>When the organization enforces constraints/compute.skipDefaultNetworkCreation<br/>(recommended), keep this true so Terraform does not enable compute.googleapis.com<br/>to delete a default network that does not exist. Set to false if the organization<br/>does not enforce that policy and you do not want a default network. | `bool` | `true` | no |
| <a name="input_billing_account"></a> [billing\_account](#input\_billing\_account) | Billing Account ID (defaults to null). When set, the project also gets a billing label with this ID in lowercase. | `string` | `null` | no |
| <a name="input_deletion_policy"></a> [deletion\_policy](#input\_deletion\_policy) | The deletion policy for the Project (ABANDON, DELETE, or PREVENT). Defaults to ABANDON. | `string` | `"ABANDON"` | no |
| <a name="input_folder_id"></a> [folder\_id](#input\_folder\_id) | Parent Google Folder ID (only one of org\_id or folder\_id may be specified) | `string` | `null` | no |
| <a name="input_gcloud_command"></a> [gcloud\_command](#input\_gcloud\_command) | Path to the gcloud cli. Used to list enabled services and service accounts. | `string` | `null` | no |
| <a name="input_iam_policy"></a> [iam\_policy](#input\_iam\_policy) | Authoritative IAM policy for the project: a map of role to members.<br/>When set (even to {}), it replaces every binding on the project, including<br/>service agent roles Google adds when an API is enabled, with these roles<br/>plus the service\_accounts roles. null (the default) leaves the project's<br/>IAM policy alone; service\_accounts roles are then granted additively. | `map(list(string))` | `null` | no |
| <a name="input_labels"></a> [labels](#input\_labels) | A map of labels to assign to the project | `map(string)` | `{}` | no |
| <a name="input_org_id"></a> [org\_id](#input\_org\_id) | Parent Google Organization ID (only one of org\_id or folder\_id may be specified) | `string` | `null` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Google Project ID | `string` | n/a | yes |
| <a name="input_project_name"></a> [project\_name](#input\_project\_name) | Google Project Display Name (defaults to project\_id if not specified) | `string` | `null` | no |
| <a name="input_service_accounts"></a> [service\_accounts](#input\_service\_accounts) | Map of Google Service Accounts to Create | <pre>map(object({<br/>    description  = optional(string)<br/>    display_name = optional(string)<br/>    disabled     = optional(bool)<br/>    roles        = optional(list(string))<br/>  }))</pre> | `{}` | no |
| <a name="input_services"></a> [services](#input\_services) | List of Google Project Services to Enable | `list(string)` | `[]` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_iam_policy_etag"></a> [iam\_policy\_etag](#output\_iam\_policy\_etag) | Etag of the applied project IAM policy (string, null if iam\_policy is null). Reference it to make a resource wait until the policy is set; project\_iam\_policy does not, because it is known before apply. |
| <a name="output_name"></a> [name](#output\_name) | Google Project Name (string) |
| <a name="output_number"></a> [number](#output\_number) | Google Project Number (string) |
| <a name="output_project_iam_policy"></a> [project\_iam\_policy](#output\_project\_iam\_policy) | Google Project IAM Policy (list of binding objects, null if iam\_policy is null) |
| <a name="output_project_id"></a> [project\_id](#output\_project\_id) | Google Project ID (string) |
| <a name="output_service_accounts"></a> [service\_accounts](#output\_service\_accounts) | Google Service Accounts (map of objects) |
| <a name="output_services"></a> [services](#output\_services) | Google Project Services (map of objects) |
| <a name="output_unmanaged_project_services"></a> [unmanaged\_project\_services](#output\_unmanaged\_project\_services) | Google Project Services that are enabled but are not managed by Terraform (list of strings) |
| <a name="output_unmanaged_service_accounts"></a> [unmanaged\_service\_accounts](#output\_unmanaged\_service\_accounts) | Google Service Accounts that exist but are not managed by Terraform (list of strings) |
<!-- END_TF_DOCS -->

## Using this module with an AI agent

Altissimo publishes an [agent skill](https://github.com/altissimo-hq/agent-skills) for its
Terraform modules. It teaches AI coding agents how this module behaves, what to check
before an apply, how to upgrade it, and how to report a problem.

- **Claude Code:** `/plugin marketplace add altissimo-hq/agent-skills`, then
  `/plugin install terraform-modules@altissimo-skills`
- **Codex:** `codex plugin marketplace add https://github.com/altissimo-hq/agent-skills.git`,
  then `codex plugin add terraform-modules@altissimo-skills`
- **Other agents:** see the [agent-skills README](https://github.com/altissimo-hq/agent-skills#readme).
