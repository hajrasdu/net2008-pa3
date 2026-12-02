terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

#create the docker network
resource "docker_network" "pa3_net" {
  name = "pa3-net"
}

#create the shared output volume 
resource "docker_volume" "pa3_out" {
  name = "pa3-out"
}

#find the locally built application image 
data "docker_image" "app" {
  name = "net2008-pa3:1.0"
}

#download the debian image 
resource "docker_image" "report" {
  name         = "debian:bookworm-slim"
  keep_locally = true
}

#create the log analysis container
resource "docker_container" "app" {
  name     = "pa3-app"
  image    = data.docker_image.app.id
  must_run = false

  command = ["/data/access.log", "/out"]

  networks_advanced {
    name = docker_network.pa3_net.name
  }

  volumes {
    host_path      = abspath("${path.module}/../data")
    container_path = "/data"
    read_only      = true
  }

  volumes {
    volume_name    = docker_volume.pa3_out.name
    container_path = "/out"
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }
}

#create the report container
resource "docker_container" "report" {
  name  = "pa3-report"
  image = docker_image.report.image_id

  command = ["sleep", "infinity"]

  networks_advanced {
    name = docker_network.pa3_net.name
  }

  volumes {
    volume_name    = docker_volume.pa3_out.name
    container_path = "/out"
  }

  ports {
    internal = 80
    external = var.report_port
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }

  depends_on = [docker_container.app]

}