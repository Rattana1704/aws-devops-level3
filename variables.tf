variable "aws_owner" {
  type        = string
  description = "Owner suffix used in the existing lab key and security-group names"

  validation {
    condition     = can(regex("^[A-Za-z0-9._-]+$", var.aws_owner))
    error_message = "Use the exact resource-owner suffix: letters, numbers, dots, underscores, or hyphens."
  }
}

variable "ec2_type" {
  type        = string
  default     = "t3.micro"
  description = "EC2 instance type"
}

data "aws_ssm_parameter" "amazon_linux_ami_id" {
  name            = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-6.1-x86_64"
  with_decryption = false
}

data "aws_vpc" "default" {
  default = true
}

data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "zone-type"
    values = ["availability-zone"]
  }
}

data "aws_subnet" "default" {
  vpc_id            = data.aws_vpc.default.id
  availability_zone = sort(data.aws_availability_zones.available.names)[0]
  default_for_az    = true
  state             = "available"
}

data "aws_security_group" "main" {
  name   = "level3.iteration2.20261116161033"
  vpc_id = data.aws_vpc.default.id
}

data "aws_key_pair" "main" {
  key_name = format("devops.school.level3.%s", var.aws_owner)
}

locals {
  ec2_name   = format("devops-school-level3.%s", var.aws_owner)
  ami_id     = nonsensitive(data.aws_ssm_parameter.amazon_linux_ami_id.value)
  subnet_id  = data.aws_subnet.default.id
  keypair    = data.aws_key_pair.main.key_name
  main_sg_id = data.aws_security_group.main.id
}
