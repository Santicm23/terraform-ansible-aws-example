resource "tls_private_key" "key_generator" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "key_pair" {
  key_name   = "my-keypair"
  public_key = tls_private_key.key_generator.public_key_openssh
}

resource "local_file" "private_key" {
  content         = tls_private_key.key_generator.private_key_pem
  filename        = "${path.module}/secrets/my-keypair.pem"
  file_permission = "0400"
}
