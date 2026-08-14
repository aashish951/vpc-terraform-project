variable "tags" {
    default = {
    
    Name = "Ashish"
    
    }
}

variable "cidr_block"{
    default = ["0.0.0.0/0"]
    type = list(string)
}
variable "ami_id"{
    default = "ami-0b6d9d3d33ba97d99"
    type = string
}