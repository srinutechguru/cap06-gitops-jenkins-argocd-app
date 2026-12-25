resource "kubernetes_namespace" "argocd" {
  metadata {
    name = var.argocd_namespace
    labels = {
      project    = "cap06-gitops-jenkins-argocd"
      managed-by = "terraform"
      owner      = "srinutechguru"
    }
  }
}

resource "helm_release" "argocd" {
  name       = "argocd"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  namespace  = kubernetes_namespace.argocd.metadata[0].name
  version    = var.argocd_chart_version
  timeout    = 600

  set {
    name  = "configs.params.server\\.insecure"
    value = var.server_insecure
  }

  depends_on = [kubernetes_namespace.argocd]
}
