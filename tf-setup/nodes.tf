resource "aws_security_group" "nodes_sg" {
  name        = "nodes-sg"
  description = "Security group for nodes"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description     = "Allow ssh from control"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.control_sg.id]
  }

  ingress {
    description     = "Allow http from control"
    from_port       = 9103
    to_port         = 9103
    protocol        = "tcp"
    security_groups = [aws_security_group.control_sg.id]
  }

  ingress {
    description     = "Allow ICMP (ping) from control"
    from_port       = -1
    to_port         = -1
    protocol        = "icmp"
    security_groups = [aws_security_group.control_sg.id]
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
    Name        = "nodes-sg"
  }
}

resource "aws_instance" "my_nodes" {
  count         = 2
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"

  subnet_id              = module.vpc.private_subnets[0]
  vpc_security_group_ids = [aws_security_group.nodes_sg.id]

  key_name = aws_key_pair.key_pair.key_name

  root_block_device {
    volume_size           = 10    # 10 GB
    volume_type           = "gp3" # General Purpose SSD (cost-effective)
    delete_on_termination = true
  }

  tags = {
    Terraform   = "true"
    Environment = "dev"
    Name        = "MyNode-${count.index}"
  }
}

output "node_private_ips" {
  description = "The private IP addresses of the worker nodes"
  value       = aws_instance.my_nodes[*].private_ip
}
