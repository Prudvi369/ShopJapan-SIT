variable "project"         { type = string }
variable "env"             { type = string }
variable "region"          { type = string }
variable "site_name"       { type = string } # admin or clinic
variable "use_custom_domain" { type = bool }
variable "domain_name"     { type = string, default = null }
variable "tags"            { type = map(string) }
