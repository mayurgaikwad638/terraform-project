#vpc structure

#vpc
resource "aws_vpc" "project1-terraform-vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
}

#igw
resource "aws_internet_gateway" "project1-terraform-igw" {
  vpc_id = aws_vpc.project1-terraform-vpc.id
}

#public subnets
resource "aws_subnet" "project1-public1" {
  vpc_id                  = aws_vpc.project1-terraform-vpc.id
  cidr_block              = "10.0.0.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1a"
}

resource "aws_subnet" "project1-public2" {
  vpc_id                  = aws_vpc.project1-terraform-vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1b"
}

#private subnets
resource "aws_subnet" "project1-private1" {
  vpc_id                  = aws_vpc.project1-terraform-vpc.id
  cidr_block              = "10.0.3.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = false
}

resource "aws_subnet" "project1-private2" {
  vpc_id                  = aws_vpc.project1-terraform-vpc.id
  cidr_block              = "10.0.4.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = false
}

#route table and association for public
resource "aws_route_table" "project1-public-rt" {
  vpc_id = aws_vpc.project1-terraform-vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.project1-terraform-igw.id
  }
}

resource "aws_route_table_association" "project1-public1-association" {
  subnet_id      = aws_subnet.project1-public1.id
  route_table_id = aws_route_table.project1-public-rt.id
}

resource "aws_route_table_association" "project1-public2-association" {
  subnet_id      = aws_subnet.project1-public2.id
  route_table_id = aws_route_table.project1-public-rt.id
}


#nat instance sg
resource "aws_security_group" "project1_nat_sg" {
  name        = "nat-instance-sg"
  description = "Security group for NAT instance"
  vpc_id      = aws_vpc.project1-terraform-vpc.id

  ingress {
    description = "Allow SSH from admin"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["103.160.27.96/32"]
  }

  ingress {
    description = "Allow traffic from private subnets"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [
      aws_subnet.project1-private1.cidr_block,
      aws_subnet.project1-private2.cidr_block
    ]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "nat-instance-sg"
  }
}

#nat instance 
resource "aws_instance" "project1_nat_instance" {
  ami                         = "ami-0ecb62995f68bb549"
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.project1-public1.id
  associate_public_ip_address = true
  key_name                    = "aws_login"
  source_dest_check           = false
  vpc_security_group_ids      = [aws_security_group.project1_nat_sg.id]

  user_data = <<-EOF
    #!/bin/bash
    # Enable IP forwarding
    echo 1 > /proc/sys/net/ipv4/ip_forward

    # Configure NAT using iptables
    iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE

    # Persist settings
    yum install -y iptables-services
    service iptables save
    systemctl enable iptables
  EOF

  tags = {
    Name = "nat-instance"
  }
}

#route table and association for private subnets
resource "aws_route_table" "project1-private-rt" {
  vpc_id = aws_vpc.project1-terraform-vpc.id

  route {
    cidr_block           = "0.0.0.0/0"
    network_interface_id = aws_instance.project1_nat_instance.primary_network_interface_id
  }
}

resource "aws_route_table_association" "project1-private1-assoc" {
  subnet_id      = aws_subnet.project1-private1.id
  route_table_id = aws_route_table.project1-private-rt.id
}

resource "aws_route_table_association" "project1-private2-assoc" {
  subnet_id      = aws_subnet.project1-private2.id
  route_table_id = aws_route_table.project1-private-rt.id
}







