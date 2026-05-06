output "bastion_public_ip" {
  value = module.bastion.public_ip
}

output "private_instance_ip" {
  value = module.private.private_ip
}

output "ssh_bastion_command" {
  description = "SSH command for bastion host (run from your laptop)."
  value       = "ssh -i <path-to-key.pem> ec2-user@${module.bastion.public_ip}"
}

output "ssh_private_via_bastion_command" {
  description = "SSH to private instance through bastion using ProxyJump."
  value       = "ssh -i <path-to-key.pem> -J ec2-user@${module.bastion.public_ip} ec2-user@${module.private.private_ip}"
}

output "ssh_private_via_bastion_command_second" {
  description = "SSH to private instance through bastion; key is applied to both hops."
  value       = "ssh -i <path-to-key.pem> -o ProxyCommand='ssh -i <path-to-key.pem> -W %h:%p ec2-user@${module.bastion.public_ip}' ec2-user@${module.private.private_ip}"
}

output "ssh_notes" {
  description = "Quick troubleshooting notes for SSH access."
  value       = "Ensure your PEM matches the EC2 key pair used at launch, run chmod 400 <pem>, use ec2-user for Amazon Linux, and if ProxyJump fails use ProxyCommand with -i on the bastion hop."
}