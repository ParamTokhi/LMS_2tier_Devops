variable "key_name" {
  description = "Name of my existing EC2 key pair"
}

variable "my_ip" {
  description = "My public IP for SSH, like 1.2.3.4/32"
}

variable "db_password" {
  description = "Password for the database"
  sensitive   = true
}