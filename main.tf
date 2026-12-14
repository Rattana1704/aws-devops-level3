




resource "aws_instance" "devops_school_level3" {
  ami                         = local.ami_id
  instance_type               = var.ec2_type
  subnet_id                   = local.subnet_id
  key_name                    = local.keypair
  associate_public_ip_address = true
  vpc_security_group_ids      = [local.main_sg_id]

  user_data                   = file("${path.module}/user-data.web.sh")
  user_data_replace_on_change = true

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  credit_specification {
    cpu_credits = "standard"
  }

  tags = {
    Name = local.ec2_name
  }
}
