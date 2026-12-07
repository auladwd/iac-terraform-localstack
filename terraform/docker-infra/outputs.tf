output "docker_network_name" {
  description = "Name of the provisioned Docker bridge network."
  value       = docker_network.app_net.name
}

output "web_nodes" {
  description = "Provisioned target containers with mapped SSH and HTTP endpoints."
  value = [
    for idx, node in docker_container.web_nodes : {
      name     = node.name
      hostname = node.hostname
      ssh      = "ssh -i ../../ansible/.ssh/id_ed25519 -p ${var.ssh_base_port + idx} ansible@localhost"
      http_url = "http://localhost:${var.http_base_port + idx}"
    }
  ]
}

output "ansible_inventory_path" {
  description = "Path to the dynamically generated Ansible inventory file."
  value       = local_file.ansible_inventory.filename
}
