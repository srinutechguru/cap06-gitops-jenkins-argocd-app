variable "argocd_namespace" {
  description = "Kubernetes namespace where ArgoCD will be installed"
  type        = string
  default     = "argocd"
}

variable "argocd_chart_version" {
  description = "Pinned ArgoCD Helm chart version"
  type        = string
  default     = "7.6.8"
}

variable "server_insecure" {
  description = "Run ArgoCD server in insecure mode behind a TLS-terminating Ingress/ALB"
  type        = string
  default     = "true"
}
