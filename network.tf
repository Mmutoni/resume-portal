//vpc

resource "aws_vpc" "rp-vpc" {
  cidr_block       = "10.0.0.0/16"
  instance_tenancy = "default"
  tags = {
    Name ="rp-vpc"
  }
}

//public subnet

resource "aws_subnet" "rp-public1" {
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true
  cidr_block              = "10.0.0.0/20"
  vpc_id                  = aws_vpc.rp-vpc.id
  tags = {
    Name = "rp-public-subnet1"
  }
}

resource "aws_subnet" "rp-public2" {
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true
  cidr_block              = "10.0.16.0/20"
  vpc_id                  = aws_vpc.rp-vpc.id
  tags = {
    Name = "rp-public-subnet2"
  }
}
//private subnet

resource "aws_subnet" "rp-private1" {
  availability_zone = "us-east-1a"
  cidr_block        = "10.0.128.0/20" ## public subnet association
  vpc_id            = aws_vpc.rp-vpc.id
  tags = {
    Name = "rp-private-subnet1"
  }
}

resource "aws_subnet" "rp-private2" {
  availability_zone = "us-east-1b"
  cidr_block        = "10.0.144.0/20"
  vpc_id            = aws_vpc.rp-vpc.id
  tags = {
    Name = "rp-private-subnet2"
  }
}

// Elastic IP and NAT gateway
resource "aws_eip" "rp-nat-eip" {
    domain = "vpc"
  
}
resource "aws_nat_gateway" "rp-nat" {
    allocation_id = aws_eip.rp-nat-eip.id
    subnet_id = aws_subnet.rp-public1.id
}
# Internet gateway

resource "aws_internet_gateway" "rp-gwy1" {
  vpc_id = aws_vpc.rp-vpc.id

}
# main route table

resource "aws_default_route_table" "rp-main-table" {
  default_route_table_id = aws_vpc.rp-vpc.default_route_table_id

  tags = {
    Name = "rp-main-route-table"
  }
}
# public route table

resource "aws_route_table" "rp-rtpublic" {
  vpc_id = aws_vpc.rp-vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.rp-gwy1.id
  }
  tags = {
    Name = "rp-public-route-table"
  }
}
#private route table

resource "aws_route_table" "rp-rtprivate" {
  vpc_id = aws_vpc.rp-vpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.rp-nat.id
  }
  tags = {
    Name = "rp-private-route-table"
  }
}
##private subnet association
resource "aws_route_table_association" "rp-rta1" {
  subnet_id      = aws_subnet.rp-private1.id
  route_table_id = aws_route_table.rp-rtprivate.id
}
resource "aws_route_table_association" "rta2" {
  subnet_id      = aws_subnet.rp-private2.id
  route_table_id = aws_route_table.rp-rtprivate.id
}
## public subnet association
resource "aws_route_table_association" "rp-rta3" {
  subnet_id      = aws_subnet.rp-public1.id
  route_table_id = aws_route_table.rp-rtpublic.id
}
resource "aws_route_table_association" "rta4" {
  subnet_id      = aws_subnet.rp-public2.id
  route_table_id = aws_route_table.rp-rtpublic.id
}