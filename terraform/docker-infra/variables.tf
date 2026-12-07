variable "project_name" {
  description = "Prefix for Docker network and container names."
  type        = string
  default     = "devops-iac"
}

variable "docker_host" {
  description = "Docker daemon socket URI."
  type        = string
  default     = "unix:///var/run/docker.sock"
}

variable "node_count" {
  description = "Number of Ubuntu SSH target nodes to provision for Ansible."
  type        = number
  default     = 2
}

variable "ssh_base_port" {
  description = "Starting host port mapped to container SSH port 22."
  type        = number
  default     = 2221
}

variable "http_base_port" {
  description = "Starting host port mapped to container HTTP port 80."
  type        = number
  default     = 8081
}
