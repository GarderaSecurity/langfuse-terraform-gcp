variable "name" {
  description = "Name to use for or prefix resources with"
  type        = string
  default     = "langfuse"
}

variable "domain" {
  description = "Domain name used to host langfuse on (e.g., langfuse.company.com)"
  type        = string
}

variable "use_encryption_key" {
  description = "Whether or not to use an Encryption key for LLM API credential and integration credential store"
  type        = bool
  default     = true
}

variable "kubernetes_namespace" {
  description = "Namespace to deploy langfuse to"
  type        = string
  default     = "langfuse"
}

variable "subnetwork_cidr" {
  description = "CIDR block for Subnetwork"
  type        = string
  default     = "10.0.0.0/16"
}

variable "database_instance_tier" {
  description = "The machine type to use for the database instance"
  type        = string
  default     = "db-perf-optimized-N-2"
}

variable "database_instance_edition" {
  description = "The edition of the database instance"
  type        = string
  default     = "ENTERPRISE_PLUS"
}

variable "database_instance_availability_type" {
  description = "The availability type to use for the database instance"
  type        = string
  default     = "REGIONAL"
}

variable "database_backup_enabled" {
  description = "Whether to enable Cloud SQL automated backups"
  type        = bool
  default     = true
}

variable "database_pitr_enabled" {
  description = "Whether to enable Cloud SQL point-in-time recovery"
  type        = bool
  default     = true
}

variable "cache_tier" {
  description = "The service tier of the instance"
  type        = string
  default     = "STANDARD_HA"
}

variable "cache_memory_size_gb" {
  description = "Redis memory size in GB"
  type        = number
  default     = 1
}

variable "storage_retention_days" {
  description = "Delete objects in the Langfuse storage bucket this many days after they were created, including noncurrent versions of the versioned bucket. Applies to the whole bucket: events, media and exports. Defaults to null, which keeps every object and leaves the bucket without a lifecycle rule. Langfuse re-reads raw events to retry failed ingestion, so do not set it shorter than you need for that (Langfuse Cloud uses 30 days)."
  type        = number
  default     = null

  validation {
    # Ternary instead of ||: Terraform 1.3 does not short-circuit logical
    # operators, so a comparison against the null default would error.
    condition     = var.storage_retention_days == null ? true : var.storage_retention_days >= 1
    error_message = "storage_retention_days must be at least 1, or null to keep every object."
  }
}

variable "deletion_protection" {
  description = "Whether or not to enable deletion_protection on data sensitive resources"
  type        = bool
  default     = true
}

variable "langfuse_chart_version" {
  description = "Version of the Langfuse Helm chart to deploy"
  type        = string
  default     = "1.5.14"
}

variable "additional_helm_values" {
  description = "Additional Helm values to pass to the Langfuse Helm chart. Each entry is a YAML-encoded string that will be merged with the default values."
  type        = list(string)
  default     = []
}

variable "additional_env" {
  description = "Additional environment variables to add to the Langfuse container. Supports both direct values and Kubernetes valueFrom references (secrets, configMaps)."
  type = list(object({
    name = string
    # Direct value (mutually exclusive with valueFrom)
    value = optional(string)
    # Kubernetes valueFrom reference (mutually exclusive with value)
    valueFrom = optional(object({
      # Reference to a Secret key
      secretKeyRef = optional(object({
        name = string
        key  = string
      }))
      # Reference to a ConfigMap key
      configMapKeyRef = optional(object({
        name = string
        key  = string
      }))
    }))
  }))
  default = []

  validation {
    condition = alltrue([
      for env in var.additional_env :
      (env.value != null && env.valueFrom == null) || (env.value == null && env.valueFrom != null)
    ])
    error_message = "Each environment variable must have either 'value' or 'valueFrom' specified, but not both."
  }
}
