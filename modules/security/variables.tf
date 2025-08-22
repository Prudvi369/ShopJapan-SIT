variable "project"    { type = string }
variable "env"        { type = string }
variable "region"     { type = string }
variable "vpc_id"     { type = string }
variable "egress_cidrs" { type = list(string) }
variable "tags"       { type = map(string) }
