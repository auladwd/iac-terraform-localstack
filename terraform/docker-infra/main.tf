resource "tls_private_key" "ansible_ssh" {
  algorithm = "ED25519"
}

resource "local_sensitive_file" "ansible_private_key" {
  content         = tls_private_key.ansible_ssh.private_key_openssh
  filename        = "${path.module}/../../ansible/.ssh/id_ed25519"
  file_permission = "0600"
}

resource "docker_image" "ansible_target" {
  name = "${var.project_name}-ansible-target:latest"

  build {
    context    = "${path.module}/../../docker/ansible-target"
    dockerfile = "Dockerfile"
  }

  triggers = {
    dockerfile_sha = filesha256("${path.module}/../../docker/ansible-target/Dockerfile")
    entrypoint_sha = filesha256("${path.module}/../../docker/ansible-target/entrypoint.sh")
  }
}

resource "docker_network" "app_net" {
  name   = "${var.project_name}-docker-net"
  driver = "bridge"
}

resource "docker_container" "web_nodes" {
  count = var.node_count

  name     = format("%s-web-%02d", var.project_name, count.index + 1)
  hostname = format("web-%02d", count.index + 1)
  image    = docker_image.ansible_target.image_id
  restart  = "unless-stopped"

  env = [
    "SSH_PUBLIC_KEY=${trimspace(tls_private_key.ansible_ssh.public_key_openssh)}"
  ]

  ports {
    internal = 22
    external = var.ssh_base_port + count.index
  }

  ports {
    internal = 80
    external = var.http_base_port + count.index
  }

  networks_advanced {
    name = docker_network.app_net.name
  }
}

resource "local_file" "ansible_inventory" {
  filename        = "${path.module}/../../ansible/inventory/hosts.ini"
  file_permission = "0644"
  content = templatefile("${path.module}/templates/hosts.ini.tftpl", {
    nodes = [
      for idx, node in docker_container.web_nodes : {
        name      = node.hostname
        ssh_port  = var.ssh_base_port + idx
        http_port = var.http_base_port + idx
      }
    ]
  })

  depends_on = [
    docker_container.web_nodes,
    local_sensitive_file.ansible_private_key
  ]
}
