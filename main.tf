# Use the default VPC for simplicity
data "aws_vpc" "default" {
  default = true
}

# Security Group allowing SSH
resource "aws_security_group" "this" {
  name        = "ec2-module-sg"
  description = "Allow SSH inbound traffic"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    {
      Name = "ec2-module-sg"
    },
    var.tags
  )
}

# EC2 Instance
resource "aws_instance" "this" {
  ami               = var.ami_id
  instance_type     = var.instance_type
  availability_zone = var.availability_zone
  key_name          = var.key_name
  vpc_security_group_ids = [aws_security_group.this.id]

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = "gp3"
  }

  # Script to format, mount, and persist the EBS volume
  user_data = <<-EOF
              #!/bin/bash
              mkfs -t xfs /dev/xvdf
              mkdir -p /data
              mount /dev/xvdf /data
              echo "/dev/xvdf /data xfs defaults,nofail 0 2" >> /etc/fstab
              EOF

  tags = merge(
    {
      Name = "ec2-module-instance"
    },
    var.tags
  )
}

# Extra EBS Volume
resource "aws_ebs_volume" "extra" {
  availability_zone = var.availability_zone
  size              = var.extra_volume_size
  type              = var.extra_volume_type

  tags = merge(
    {
      Name = "ec2-module-volume"
    },
    var.tags
  )
}

# Attach the EBS to the EC2
resource "aws_volume_attachment" "ebs_att" {
  device_name = "/dev/xvdf"
  volume_id   = aws_ebs_volume.extra.id
  instance_id = aws_instance.this.id
}
