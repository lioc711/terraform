variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
  default = "ami-0360c520857e3138f"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "root_volume_size" {
  description = "Root EBS volume size in GB"
  type        = number
  default     = 20
}

variable "extra_volume_size" {
  description = "Extra EBS volume size in GB"
  type        = number
  default     = 10
}

variable "extra_volume_type" {
  description = "Extra EBS volume type"
  type        = string
  default     = "gp3"
}

variable "availability_zone" {
  description = "Availability Zone for EC2 and EBS"
  type        = string
  default = "us-east-1a"
}

variable "key_name" {
  description = "Name of the SSH key pair to use"
  type        = string
  default = "my-key"
}

variable "tags" {
  description = "Tags for resources"
  type        = map(string)
  default     = {}
}
