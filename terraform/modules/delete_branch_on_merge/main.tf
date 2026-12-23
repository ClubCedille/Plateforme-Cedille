terraform {
  required_version = ">= 1.12.0"

  required_providers {
    github = {
      source = "integrations/github"
    }
  }
}

variable "repositories" {
  description = "Existing active repositories imported by the root module."
  type        = set(string)
}

resource "github_repository" "this" {
  for_each = var.repositories

  name                   = each.key
  delete_branch_on_merge = true

  lifecycle {
    # OpenTofu must only forget repositories that leave the active set.
    destroy = false

    # Keep GitHub's existing settings instead of applying provider defaults.
    ignore_changes = [
      description,
      homepage_url,
      has_issues,
      has_discussions,
      has_projects,
      has_downloads,
      has_wiki,
      is_template,
      allow_merge_commit,
      allow_squash_merge,
      allow_rebase_merge,
      allow_auto_merge,
      allow_update_branch,
      squash_merge_commit_title,
      squash_merge_commit_message,
      merge_commit_title,
      merge_commit_message,
      archived,
      pages,
      template,
    ]
  }
}
