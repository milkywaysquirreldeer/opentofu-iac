variable "aws_region" {
  type        = string
  description = "Region to set in AWS provider (defaults to 'us-west-2')"
  default     = "us-west-2"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block (defaults to '10.25.0.0/16)"
  default     = "10.25.0.0/16"
}

variable "vpc_name" {
  type        = string
  description = "Name of the VPC to create (defaults to 'WEBSVC-vpc')"
  default     = "WEBSVC-vpc"
}

variable "websvc_port" {
  type        = number
  description = "Port number for internet access to the deployed service (defaults to 3000)"
  default     = 3000
}

# Choose an AMI that has Node.js pre-installed
variable "ec2_ami_id" {
  type        = string
  description = "ID of AMI to use for EC2 Instance"
}

variable "deployer_ssh_pubkey_ec2" {
  type        = string
  description = "Authorized public ssh key for ec2 instance(s)"
}

variable "deployer_ssh_src_ip_cidr" {
  type        = string
  description = "IPv4 CIDR to allow for deployment via ssh"
  sensitive   = true
}
