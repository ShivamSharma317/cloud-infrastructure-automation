terraform {
  required_version = "~> 1.17.2"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}
provider "docker" {
  host = "unix:///var/run/docker.sock"
}
resource "docker_network" "lab" {
  name = "portfolio-p1-network"
}
resource "docker_image" "ubuntu" {
  name         = "ubuntu@sha256:562111b88caa79c71391c0c4d3c2114a7d5c35915c20561fd893cb1e07929e6b"
  keep_locally = true
}
resource "docker_container" "web" {
  name  = "portfolio-p1-web"
  image = docker_image.ubuntu.image_id
  networks_advanced {
    name = docker_network.lab.name
  }
  ports {
    ip       = "127.0.0.1"
    external = 18081
    internal = 80
  }
  # Ansible publishes the validated configuration before Nginx starts.
  command = ["sh", "-ec", "until test -s /etc/nginx/portfolio.conf; do sleep 1; done; exec nginx -c /etc/nginx/portfolio.conf -g 'daemon off;'"]
}
