output "public_ip" {
  value = aws_instance.lab.public_ip
}
output "instance_id" {
  value = aws_instance.lab.id
}
output "ssh_username" {
  value = "ubuntu"
}
output "vpc_id" {
  value = aws_vpc.lab.id
}
