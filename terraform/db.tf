# =========================
# DB Security Group (3306 only from Moodle SG)
# =========================
resource "aws_security_group" "db" {
  name        = "${local.name}-db-sg"
  description = "Allow MySQL/MariaDB from Moodle SG"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "MySQL from Moodle SG"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.moodle.id]
  }

# ★ 追加: SSH は Workstation SG からのみ
  ingress {
    description     = "SSH from Workstation SG"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.ws.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.tags, { Name = "${local.name}-db-sg" })
}

# =========================
# DB Instance (separate EC2)
# =========================
resource "aws_instance" "db" {
  ami                         = data.aws_ssm_parameter.ubuntu_2404_amd64_gp3.value
  instance_type               = var.db_instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.db.id]
  associate_public_ip_address = true
  key_name                    = aws_key_pair.ssh.key_name

  root_block_device {
    volume_size = var.db_disk_size_gb
    volume_type = "gp3"
    encrypted   = true
  }

  tags = merge(local.tags, { Name = "${local.name}-db" })
}

output "db_private_ip" {
  value = aws_instance.db.private_ip
}

output "db_sg_id" {
  value = aws_security_group.db.id
}
