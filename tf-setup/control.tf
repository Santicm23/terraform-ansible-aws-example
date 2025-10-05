data "http" "my_ip" {
  url = "https://ipv4.icanhazip.com"
}

locals {
  # Get my public IP address dynamically
  my_ip = chomp(data.http.my_ip.response_body)
}

resource "aws_security_group" "control_sg" {
  name        = "control-sg"
  description = "Security group for control node"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description = "Allow ssh from my ip"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["${local.my_ip}/32"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Terraform   = "true"
    Environment = "dev"
    Name        = "control-sg"
  }
}

resource "aws_instance" "my_control" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"

  subnet_id              = module.vpc.public_subnets[0]
  vpc_security_group_ids = [aws_security_group.control_sg.id]

  associate_public_ip_address = true

  key_name = aws_key_pair.key_pair.key_name

  root_block_device {
    volume_size           = 10    # 10 GB
    volume_type           = "gp3" # General Purpose SSD (cost-effective)
    delete_on_termination = true
  }

  tags = {
    Terraform   = "true"
    Environment = "dev"
    Name        = "MyControl"
  }
}

output "control_public_ip" {
  description = "The public IP address of the control node"
  value       = aws_instance.my_control.public_ip
}

output "control_private_ip" {
  description = "The private IP address of the control node"
  value       = aws_instance.my_control.private_ip
}
