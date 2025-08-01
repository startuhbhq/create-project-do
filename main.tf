variable "do_access_token" {
  description = "Digital ocean access token"
  type        = string
}

variable "do_project_name" {
  description = "Digital ocean project name"
  type        = string
}

variable "do_project_description" {
  description = "Digital ocean project description"
  type        = string
}

variable "do_project_purpose" {
  description = "Digital ocean project purpose"
  type        = string
}

variable "do_project_environment" {
  description = "Digital ocean project environment"
  type        = string
}

provider "digitalocean" {
  token = var.do_access_token
}

# Create project
resource "digitalocean_project" "playground" {
  name        = var.do_project_name
  description = var.do_project_description
  purpose     = var.do_project_purpose
  environment = var.do_project_environment
}