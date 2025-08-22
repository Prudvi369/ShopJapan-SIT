variable "project"              { type = string }
variable "env"                  { type = string }
variable "region"               { type = string }
variable "subnet_id"            { type = string }
variable "sg_ids"               { type = list(string) }
variable "key_name"             { type = string default = null }
variable "instance_type"        { type = string }
variable "additional_ebs_gb"    { type = number }
variable "iam_instance_profile" { type = string }
variable "user_data_file"       { type = string }
variable "tags"                 { type = map(string) }
