variable "project"       { type = string }
variable "env"           { type = string }
variable "region"        { type = string }
variable "rds_secret_arn"{ type = string }
variable "params"        { type = map(string) } # key -> value
variable "tags"          { type = map(string) }
