variable "project_name" { type = string }

variable "private_data_subnet_ids" {
  type = list(string)
}

variable "rds_sg_id" { type = string }

variable "db_name" {
  type    = string
  default = "socialmedia"
}

variable "db_username" {
  type    = string
  default = "dbadmin"
}

variable "engine_version" {
  type    = string
  default = "15.4"
}

variable "db_instance_class" {
  type    = string
  default = "db.r6g.large"
}

variable "db_reader_instance_class" {
  type    = string
  default = "db.r6g.large"
}

variable "reader_instance_count" {
  type    = number
  default = 1
}

variable "backup_retention_days" {
  type    = number
  default = 7
}

variable "deletion_protection" {
  type    = bool
  default = true
}

variable "skip_final_snapshot" {
  type    = bool
  default = false
}

variable "apply_immediately" {
  type    = bool
  default = false
}

variable "create_rds_proxy" {
  type    = bool
  default = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
