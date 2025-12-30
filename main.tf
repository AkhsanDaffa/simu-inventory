terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.2"
    }
  }
}

provider "docker" {
  host = "unix:///var/run/docker.sock"
}

resource "docker_network" "private_network" {
  name = "inventory_network_tf"
}

# --- REDIS ---
resource "docker_image" "redis" {
  name         = "redis:alpine"
  keep_locally = false
}

resource "docker_container" "redis" {
  image = docker_image.redis.image_id
  name  = "inventory-redis-tf" # NAMA DIPERBAIKI (Tadi namanya inventory_network_tf)
  networks_advanced {
    name    = docker_network.private_network.name
    aliases = ["redis"]
  }
}

# --- DATABASE (POSTGRES) ---
resource "docker_image" "postgres" {
  name         = "postgres:15-alpine"
  keep_locally = false
}

resource "docker_container" "db" {
  image = docker_image.postgres.image_id
  name  = "inventory-db-tf"
  env = [
    "POSTGRES_DB=inventory_db",
    "POSTGRES_USER=postgres",
    "POSTGRES_PASSWORD=rahasia"
  ]
  networks_advanced {
    name    = docker_network.private_network.name
    aliases = ["db"]
  }
}

# --- BACKEND (APP) ---
# BAGIAN INI YANG TADI HILANG DI SCRIPT ANDA
resource "docker_image" "backend" {
  name = "inventory-backend:alpine"
  
  build {
    # KUNCI SUKSES: Karena di WSL 24.04 folder Dockerfile ada di dalam 'backend'
    context    = "./backend"   
    dockerfile = "Dockerfile"
  }
}

resource "docker_container" "backend" {
  # Hubungkan ke image hasil build di atas
  image = docker_image.backend.image_id 
  name  = "inventory-backend-tf"
  
  ports {
    internal = 5000
    external = 5000
  }
  
  env = [
    "REDIS_HOST=redis",
    "DB_HOST=db",
    "DB_NAME=inventory_db",
    "DB_USER=postgres",
    "DB_PASS=rahasia"
  ]
  
  networks_advanced {
    name = docker_network.private_network.name
  }
}