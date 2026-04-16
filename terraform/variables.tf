variable "resource_group_name" {
  type        = string
  default     = "rg-aks-ralph"
}

variable "location" {
  type        = string
  default     = "Southeast Asia"
}

variable "cluster_name" {
  type        = string
  default     = "aks-ralph"
}

variable "dns_prefix" {
  type        = string
  default     = "aks-ralph"
}

variable "kubernetes_version" {
  type        = string
  default     = "1.35"
}

variable "node_count" {
  type        = number
  default     = 1
}

variable "node_vm_size" {
  type        = string
  default     = "Standard_B2s_v2"
}

# Network variables
variable "vnet_name" {
  type        = string
  default     = "vnet-aks-ralph"
}

variable "vnet_address_space" {
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "aks_subnet_name" {
  type        = string
  default     = "subnet-aks"
}

variable "aks_subnet_cidr" {
  type        = string
  default     = "10.0.0.0/22"
}

variable "firewall_name" {
  type        = string
  default     = "fw-aks-ralph"
}


variable "firewall_subnet_cidr" {
  type        = string
  default     = "10.0.4.0/24"
}

variable "firewall_mgmt_subnet_cidr" {
  type        = string
  default     = "10.0.5.0/24"
}

variable "service_cidr" {
  type        = string
  default     = "10.1.0.0/16"
}

variable "dns_service_ip" {
  type        = string
  default     = "10.1.0.10"
}

variable "tags" {
  type = map(string)
  default = {
    Environment = "dev"
    Project     = "ralph-demo"
    ManagedBy   = "terraform"
  }
}
