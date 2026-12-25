output "created_namespaces" {
  description = "List of Terraform-managed Kubernetes namespaces for cap06-gitops-jenkins-argocd-app"
  value       = [for ns in kubernetes_namespace.cap06_envs : ns.metadata[0].name]
}
