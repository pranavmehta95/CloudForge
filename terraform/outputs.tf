output "monitor_public_ip" {
  value = aws_instance.monitor.public_ip
}

output "web_public_ip" {
  value = aws_instance.web.public_ip
}