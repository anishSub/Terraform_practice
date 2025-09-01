# Key Pair
resource "aws_key_pair" "my_key" {
  key_name   = "terraform-ec2"
  public_key = file("terraform-ec2.pub")
}

# VPC
resource "aws_default_vpc" "default" {
  tags = {
    Name = "default"
  }
}

# Security Group
resource "aws_security_group" "my_security_group" {
  name        = "automate_sg"
  description = "this will add a TF generated security group"
  vpc_id      = aws_default_vpc.default.id

  # inbound rules
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH Open"
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP Open"
  }

  ingress {
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Application Port Open"
  }

  # outbound rules
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "All Traffic open outbound"
  } 

  tags = {
    Name = "automate_sg"
  }
}

# EC2 Instance
resource "aws_instance" "my_ec2" {
  ami           = "ami-0360c520857e3138f" # Ubuntu 22.04 in us-east-1 (change if in different region)
  instance_type = "t2.micro"
  key_name      = aws_key_pair.my_key.key_name
  security_groups = [aws_security_group.my_security_group.name]

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
  }

  tags = {
    Name = "terraform-ec2-instance"
  }
}
