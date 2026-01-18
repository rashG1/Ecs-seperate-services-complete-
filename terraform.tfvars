region = "us-east-1"
env = "Rash-APP"
vpc_cidr = "10.70.0.0/16"
public_subnets  = ["10.70.1.0/24", "10.70.2.0/24"]
private_subnets = ["10.70.3.0/24"]
availability_zones = ["us-east-1a", "us-east-1b"]  
private_subnet_az  = "us-east-1a"      
instance_type = "t3.small"
key_name = "RashTeraKey"
app_port = 3000
image_url = "343218189535.dkr.ecr.us-east-1.amazonaws.com/rashmika/assignment:latest"

