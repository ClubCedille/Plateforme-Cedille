data "github_repository" "k8s_shared" {
  name = "k8s-shared"
}

# Dedicated self-hosted runners for the k8s-shared Terraform workflow.
# Restrict the group to the apply workflow on main so fork pull request
# workflows and unrelated workflows cannot schedule jobs on these runners.
resource "github_actions_runner_group" "open_tofu" {
  name                       = "open-tofu"
  visibility                 = "selected"
  selected_repository_ids    = [data.github_repository.k8s_shared.repo_id]
  allows_public_repositories = true

  restricted_to_workflows = true
  selected_workflows = [
    "ClubCedille/k8s-shared/.github/workflows/apply-tf.yml@refs/heads/main",
  ]
}
