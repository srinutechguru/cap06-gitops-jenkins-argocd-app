locals {
  environments = toset(["dev", "qa", "perf", "uat", "pre-prod", "prod"])
}

resource "kubernetes_namespace" "cap06_envs" {
  for_each = local.environments

  metadata {
    name = "cap06-${each.key}"
    labels = {
      project     = "cap06-gitops-jenkins-argocd"
      environment = each.key
      managed-by  = "terraform"
      owner       = "srinutechguru"
    }
  }
}
