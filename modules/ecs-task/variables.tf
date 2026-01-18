


variable "cpu" {
  type    = number
  default = 256
  
}
variable "memory" {
    type    = number
    default = 512
}

variable "execution_role_arn" {
  type = string
}
variable "family" {
  type = string
}

variable "container_definitions" {
    type = string
}



