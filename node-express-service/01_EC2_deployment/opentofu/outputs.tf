output "websvc_ec2_availability_zone" {
  value = aws_instance.websvc.availability_zone
}

output "websvc_ec2_public_ip" {
  value = aws_instance.websvc.public_ip
}

output "websvc_ec2_public_dns" {
  value = aws_instance.websvc.public_dns
}

output "websvc_ec2_instance_id" {
  value = aws_instance.websvc.id
}
