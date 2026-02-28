variable "project_name" { type = string }

variable "private_data_subnet_ids" {
  type = list(string)
}

variable "elasticache_sg_id" { type = string }

variable "node_type" {
  type    = string
  default = "cache.r7g.large"
}

variable "num_cache_nodes" {
  type    = number
  default = 2
}

variable "engine_version" {
  type    = string
  default = "7.1"
}

variable "snapshot_retention_days" {
  type    = number
  default = 5
}

variable "apply_immediately" {
  type    = bool
  default = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
