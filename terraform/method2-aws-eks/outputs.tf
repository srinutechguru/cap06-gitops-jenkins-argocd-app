output "argocd_namespace" {
  description = "Namespace where ArgoCD is deployed"
  value       = kubernetes_namespace.argocd.metadata[0].name
}

output "argocd_release_status" {
  description = "Deployment status of the ArgoCD Helm release"
  value       = helm_release.argocd.status
}
