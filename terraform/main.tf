data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

resource "aws_key_pair" "deployer" {
  key_name   = "cloudforge-key"
  public_key = file(pathexpand(var.public_key_path))
}

# ---------- Monitoring server security group ----------
resource "aws_security_group" "monitor" {
  name        = "cloudforge-sg-monitor"
  description = "Nagios server: SSH and dashboard from my IP only"

  ingress {
    description = "SSH from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  ingress {
    description = "Nagios dashboard (Apache) from my IP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ---------- Web server security group ----------
resource "aws_security_group" "web" {
  name        = "cloudforge-sg-web"
  description = "Web server: SSH/HTTP from my IP, monitoring only from sg-monitor"

  ingress {
    description = "SSH from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  ingress {
    description = "Website from my IP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  ingress {
    description     = "HTTP check from monitor"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.monitor.id]
  }

  ingress {
    description     = "SSH check from monitor"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.monitor.id]
  }

  ingress {
    description     = "NRPE from monitor"
    from_port       = 5666
    to_port         = 5666
    protocol        = "tcp"
    security_groups = [aws_security_group.monitor.id]
  }

  ingress {
    description     = "ICMP ping from monitor"
    from_port       = -1
    to_port         = -1
    protocol        = "icmp"
    security_groups = [aws_security_group.monitor.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ---------- Instances ----------
resource "aws_instance" "monitor" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.deployer.key_name
  vpc_security_group_ids = [aws_security_group.monitor.id]

  tags = {
    Name = "cloudforge-monitor"
  }
}

resource "aws_instance" "web" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.deployer.key_name
  vpc_security_group_ids = [aws_security_group.web.id]

  tags = {
    Name = "cloudforge-web"
  }
}

# ---------- Ansible inventory ----------
resource "local_file" "inventory" {
  filename = "${path.module}/../ansible/inventory.ini"
  content = templatefile("${path.module}/inventory.tpl", {
    monitor_public_ip  = aws_instance.monitor.public_ip
    monitor_private_ip = aws_instance.monitor.private_ip
    web_public_ip      = aws_instance.web.public_ip
    web_private_ip     = aws_instance.web.private_ip
    private_key_path   = replace(var.public_key_path, ".pub", "")
  })
}