variable "project"          { type = string }
variable "env"              { type = string }
variable "region"           { type = string }
variable "repositories"     { type = list(string) }   # e.g., ["backend"]
variable "scan_on_push"     { type = bool   default = true }
variable "tag_immutability" { type = bool   default = true }
variable "images_to_keep"   { type = number default = 10 }
variable "tags"             { type = map(string) }
