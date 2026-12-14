variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "prometheus-monitoring"
}

variable "vpc_cidr" {
  description = "VPC CIDR"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "Public subnet CIDR"
  type        = string
  default     = "10.0.1.0/24"
}

variable "availability_zone" {
  description = "AWS availability zone"
  type        = string
  default     = "ap-south-1a"
}

variable "ami_id" {
  description = "Ubuntu 24.04 AMI ID in ap-south-1"
  type        = string

}

variable "app_instance_type" {
  description = "Application server instance type"
  type        = string
  default     = "t3.micro"
}

variable "monitoring_instance_type" {
  description = "Monitoring server instance type"
  type        = string
  default     = "t3.small"
}

variable "my_ip_cidr" {
  description = "Your public IP address with /32"
  type        = string

}

variable "public_key_path" {
  description = "Path to your SSH public key"
  type        = string
}