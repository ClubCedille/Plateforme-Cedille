locals {
  # The cluster repositories already have a github_repository resource in repos.tf.
  repositories_to_import = setsubtract(
    local.organization_repositories,
    toset([for name in local.clusters_repos : "k8s-${name}"]),
  )
}

module "delete_branch_on_merge" {
  source = "./modules/delete_branch_on_merge"

  repositories = local.repositories_to_import
}

import {
  for_each = local.repositories_to_import
  to       = module.delete_branch_on_merge.github_repository.this[each.key]
  id       = each.value
}
