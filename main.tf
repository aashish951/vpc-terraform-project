resource "aws_vpc" "my_vpc" {
    cidr_block = "10.0.0.0/16"
    tags = var.tags
}

resource "aws_subnet" "public_subnet" {
    vpc_id = aws_vpc.my_vpc.id
    cidr_block = "10.0.1.0/24"
    tags = {
        Name = "public"
    }
}
resource "aws_subnet" "private_subnet" {
    vpc_id = aws_vpc.my_vpc.id
    cidr_block = "10.0.2.0/24"
    tags = {
        Name = "private"
    }
    
}

resource "aws_internet_gateway" "my_igw"{
    vpc_id = aws_vpc.my_vpc.id
     tags = var.tags
}

resource "aws_route_table" "my_rt"{
    vpc_id = aws_vpc.my_vpc.id
     route {
        cidr_block = "0.0.0.0/0"
         gateway_id = aws_internet_gateway.my_igw.id
     }
}

resource "aws_route_table_association" "public_subnet"{
    
          route_table_id= aws_route_table. my_rt.id 
          subnet_id = aws_subnet.public_subnet.id
}
resource "aws_security_group" "my_sg"{
    vpc_id = aws_vpc.my_vpc.id

    ingress{
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = var.cidr_block
        description = "ssh"

    }
    ingress{
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = var.cidr_block
        description = "http"

    }
    ingress{
        from_port = 8000
        to_port = 8000
        protocol = "tcp"
        cidr_blocks = var.cidr_block
        description = "flask app"

    }
    egress{
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = var.cidr_block
        description = "all port"


    }
}

resource "aws_instance" "my_instance"{
    
    ami = var.ami_id
    instance_type ="t2.micro"
    vpc_security_group_ids = [aws_security_group.my_sg.id]
    subnet_id = aws_subnet.public_subnet.id
    associate_public_ip_address  = true
    user_data =file("install_nginx.sh")
    

    root_block_device {
        volume_size=15
        volume_type="gp3"
    }
    tags = var.tags
}