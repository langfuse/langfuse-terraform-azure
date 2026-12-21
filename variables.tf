variable "name" {
  description = "Name prefix for resources"
  type        = string
  default     = "langfuse"
}

variable "domain" {
  description = "Domain name used for resource naming"
  type        = string
}

variable "location" {
  description = "Azure region to deploy resources"
  type        = string
  default     = "westeurope"
}

variable "virtual_network_address_prefix" {
  type        = string
  description = "VNET address prefix."
  default     = "10.224.0.0/12"
}

variable "aks_subnet_address_prefix" {
  description = "Subnet address prefix."
  type        = string
  default     = "10.224.0.0/16"
}

variable "app_gateway_subnet_address_prefix" {
  type        = string
  description = "Subnet address prefix."
  default     = "10.225.0.0/16"
}

variable "db_subnet_address_prefix" {
  description = "Subnet address prefix."
  type        = string
  default     = "10.226.0.0/24"
}

variable "redis_subnet_address_prefix" {
  description = "Subnet address prefix."
  type        = string
  default     = "10.226.1.0/24"
}

variable "storage_subnet_address_prefix" {
  description = "Subnet address prefix."
  type        = string
  default     = "10.226.2.0/24"
}

variable "kubernetes_version" {
  description = "Kubernetes version for AKS cluster"
  type        = string
  default     = "1.36"
}

variable "aks_service_cidr" {
  type        = string
  description = "The Network Range used by the Kubernetes service."
  default     = "192.168.0.0/20"
}

variable "aks_dns_service_ip" {
  type        = string
  description = "IP address within the Kubernetes service address range that will be used by cluster service discovery (kube-dns)."
  default     = "192.168.0.10"
}

variable "use_encryption_key" {
  description = "Whether or not to use an Encryption key for LLM API credential and integration credential store"
  type        = bool
  default     = true
}

variable "node_pool_vm_size" {
  description = "VM size for AKS node pool"
  type        = string
  default     = "Standard_D8s_v6"
}

variable "node_pool_min_count" {
  description = "Minimum number of nodes in the AKS node pool"
  type        = number
  default     = 2
}

variable "node_pool_max_count" {
  description = "Maximum number of nodes in the AKS node pool"
  type        = number
  default     = 10
}

variable "postgres_instance_count" {
  description = "Number of PostgreSQL instances to create"
  type        = number
  default     = 2 # Default to 2 instances for high availability
}

variable "postgres_ha_mode" {
  description = "HA Mode to use for Postgres. Ensure this is supported in your region https://learn.microsoft.com/en-us/azure/postgresql/flexible-server/overview#azure-regions"
  type        = string
  default     = "SameZone"
}

variable "postgres_sku_name" {
  description = "SKU name for Azure Database for PostgreSQL"
  type        = string
  default     = "GP_Standard_D2s_v3"
}

variable "postgres_storage_mb" {
  description = "Maximum storage size in MB for PostgreSQL"
  type        = number
  default     = 32768
}

variable "redis_sku_name" {
  description = "SKU name for Azure Managed Redis. See https://learn.microsoft.com/en-us/azure/redis/overview#choosing-the-right-tier for options. Common values: Balanced_B0 (dev/test), Balanced_B1, Balanced_B3, Balanced_B5 (production)."
  type        = string
  default     = "Balanced_B3"

  validation {
    condition     = can(regex("^(Balanced_B[0-9]+|ComputeOptimized_X[0-9]+|FlashOptimized_A[0-9]+|MemoryOptimized_M[0-9]+)$", var.redis_sku_name))
    error_message = "redis_sku_name must be a valid Azure Managed Redis SKU (e.g., Balanced_B0, Balanced_B1, ComputeOptimized_X3, MemoryOptimized_M10)."
  }
}

variable "redis_high_availability" {
  description = "Enable high availability for Azure Managed Redis. Recommended for production workloads."
  type        = bool
  default     = true
}

variable "app_gateway_capacity" {
  description = "Capacity for the Application Gateway"
  type        = number
  default     = 1
}

variable "ssl_certificate_key_vault_secret_id" {
  description = "Versionless Key Vault secret ID of a PKCS#12 certificate for the Application Gateway HTTPS listener. The secret must include the leaf certificate, private key, and CA chain (content type application/x-pkcs12). When set, the self-signed certificate is not created. The Application Gateway identity needs Key Vault Secrets User on that vault. When enable_ai_gateway is true and gateway_ssl_certificate_key_vault_secret_id is unset, this certificate is also used for gateway_domain and must cover it."
  type        = string
  default     = ""

  validation {
    condition     = var.ssl_certificate_key_vault_secret_id == "" || can(regex("^https://[^/]+/secrets/[^/]+(/[^/]+)?/?$", var.ssl_certificate_key_vault_secret_id))
    error_message = "ssl_certificate_key_vault_secret_id must be empty or a Key Vault secret URI such as https://<vault>.vault.azure.net/secrets/<name>."
  }
}

variable "use_ddos_protection" {
  description = "Wheter or not to use a DDoS protection plan"
  type        = bool
  default     = true
}

variable "clickhouse_replicas" {
  description = "Number of ClickHouse replicas (single shard). The default of 3 provides a highly available setup. Only used when ClickHouse is deployed in-cluster."
  type        = number
  default     = 3

  validation {
    condition     = var.clickhouse_replicas >= 1
    error_message = "clickhouse_replicas must be at least 1."
  }
}

variable "clickhouse_keeper_replicas" {
  description = "Number of ClickHouse Keeper replicas. Must be 1, 3 or 5 to maintain quorum. Only used when ClickHouse is deployed in-cluster."
  type        = number
  default     = 3

  validation {
    condition     = contains([1, 3, 5], var.clickhouse_keeper_replicas)
    error_message = "clickhouse_keeper_replicas must be 1, 3 or 5."
  }
}

variable "clickhouse_storage_size" {
  description = "Size of the persistent volume of each ClickHouse replica"
  type        = string
  default     = "100Gi"
}

variable "clickhouse_keeper_storage_size" {
  description = "Size of the persistent volume of each ClickHouse Keeper replica"
  type        = string
  default     = "10Gi"
}

variable "clickhouse_storage_class" {
  description = "StorageClass used for the ClickHouse and ClickHouse Keeper volumes"
  type        = string
  default     = "managed-csi-premium"
}

variable "clickhouse_resources" {
  description = "Resource requests and limits for each ClickHouse replica"
  type = object({
    cpu    = optional(string, "2")
    memory = optional(string, "8Gi")
  })
  default = {}
}

variable "clickhouse_operator_chart_version" {
  description = "Version of the ClickHouse operator Helm chart (oci://ghcr.io/clickhouse/clickhouse-operator-helm). The default matches the version the Langfuse Helm chart is tested against."
  type        = string
  default     = "0.0.5"
}

variable "cert_manager_chart_version" {
  description = "Version of the cert-manager Helm chart. cert-manager issues the certificates for the ClickHouse operator admission webhooks."
  type        = string
  default     = "v1.20.2"
}

variable "external_clickhouse" {
  description = "Use an external ClickHouse deployment (e.g. ClickHouse Cloud) instead of deploying ClickHouse into the AKS cluster. Set external_clickhouse_password as well. Prefix the host with https:// to connect via HTTPS. The defaults match ClickHouse Cloud; set cluster_enabled = false for ClickHouse Cloud on Azure or single-node deployments."
  type = object({
    host            = string
    http_port       = optional(number, 8443)
    native_port     = optional(number, 9440)
    username        = optional(string, "default")
    database        = optional(string, "default")
    cluster_enabled = optional(bool, true)
    migration_ssl   = optional(bool, true)
  })
  default = null
}

variable "external_clickhouse_password" {
  description = "Password for the external ClickHouse user. Required when external_clickhouse is set."
  type        = string
  default     = ""
  sensitive   = true
}

variable "langfuse_helm_chart_version" {
  description = "Version of the Langfuse Helm chart to deploy. The AI gateway needs >= 2.3 (written without a patch component so update-langfuse-versions.yml does not rewrite the floor), which wires Redis for spend limits into langfuse.gateway.*."
  type        = string
  default     = "2.4.1"
}

variable "app_version" {
  description = "Langfuse application version (Docker image tag) to deploy, e.g. \"4.101.0\". Defaults to the latest Langfuse release at the time this module version was published. See https://github.com/langfuse/langfuse/releases."
  type        = string
  default     = "4.101.0"
}

# AI gateway
variable "enable_ai_gateway" {
  description = "Deploy the Langfuse AI gateway behind Azure Application Gateway on gateway_domain with its own TLS certificate (unless reusing ssl_certificate_key_vault_secret_id) and Azure DNS A record. Requires langfuse_helm_chart_version >= 2.3."
  type        = bool
  default     = false
}

variable "gateway_domain" {
  description = "Domain name for the Langfuse AI gateway. Defaults to gateway.<domain>. Must be a subdomain of domain so its A record can be created in the module's Azure DNS zone."
  type        = string
  default     = null

  validation {
    # Ternary instead of ||: Terraform 1.3 does not short-circuit logical
    # operators, so trimspace() on the null default would error.
    condition     = var.gateway_domain == null ? true : (trimspace(var.gateway_domain) == var.gateway_domain && can(regex("^[a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?(\\.[a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?)+$", var.gateway_domain)))
    error_message = "gateway_domain must be a valid non-empty hostname without leading or trailing whitespace or dots."
  }
}

variable "gateway_ssl_certificate_key_vault_secret_id" {
  description = "Versionless Key Vault secret ID of a PKCS#12 certificate for the AI gateway HTTPS listener on gateway_domain when enable_ai_gateway is true. If unset, falls back to ssl_certificate_key_vault_secret_id when configured (which must then also cover gateway_domain); otherwise a dedicated self-signed certificate is created in Key Vault."
  type        = string
  default     = ""

  validation {
    condition     = var.gateway_ssl_certificate_key_vault_secret_id == "" || can(regex("^https://[^/]+/secrets/[^/]+(/[^/]+)?/?$", var.gateway_ssl_certificate_key_vault_secret_id))
    error_message = "gateway_ssl_certificate_key_vault_secret_id must be empty or a Key Vault secret URI such as https://<vault>.vault.azure.net/secrets/<name>."
  }
}

variable "additional_env" {
  description = "Additional environment variables to pass to the Langfuse deployment"
  type = list(object({
    name  = string
    value = optional(string)
    valueFrom = optional(object({
      secretKeyRef = optional(object({
        name = string
        key  = string
      }))
      configMapKeyRef = optional(object({
        name = string
        key  = string
      }))
    }))
  }))
  default = []

  validation {
    condition = alltrue([
      for env in var.additional_env : (env.value != null) != (env.valueFrom != null)
    ])
    error_message = "Each environment variable must have either 'value' or 'valueFrom' specified, but not both."
  }
}
