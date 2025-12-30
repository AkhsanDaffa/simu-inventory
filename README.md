# Inventory Management System (Infrastructure Simulation)

Repository ini berisi simulasi sistem inventaris menggunakan arsitektur Microservices sederhana (Backend, Database, Redis) yang dijalankan menggunakan **Docker** dan diorkestrasi menggunakan **Terraform**.

## 📋 System Requirements (Tested Environment)

Project ini telah divalidasi dan berjalan stabil pada environment berikut (menggunakan versi Docker Kantor/Production):

| Component | Version | Details |
| :--- | :--- | :--- |
| **Docker Engine** | `28.3.3` | Community Edition |
| **API Version** | `1.51` | Minimum supported: `1.24` |
| **OS/Arch** | `linux/amd64` | WSL 2 (Ubuntu) |

<details>
<summary><b>Klik untuk melihat Output Lengkap 'docker version'</b></summary>

```text
Client: Docker Engine - Community
 Version:           28.3.3
 API version:       1.51
 Go version:        go1.24.5
 Git commit:        980b856
 Built:             Fri Jul 25 11:34:09 2025
 OS/Arch:           linux/amd64
 Context:           default

Server: Docker Engine - Community
 Engine:
  Version:          28.3.3
  API version:      1.51 (minimum version 1.24)
  Go version:       go1.24.5
  Git commit:       bea959c
  Built:            Fri Jul 25 11:34:09 2025
  OS/Arch:          linux/amd64
  Experimental:     false
 containerd:
  Version:          v2.2.1
  GitCommit:        dea7da592f5d1d2b7755e3a161be07f43fad8f75
 runc:
  Version:          1.3.4
  GitCommit:        v1.3.4-0-gd6d73eb8
 docker-init:
  Version:          0.19.0
  GitCommit:        de40ad0

## 🚀 Cara Menjalankan (Testing Guide)
Ikuti urutan pengujian di bawah ini untuk memastikan setiap komponen berjalan dengan benar.

1. Test Backend (Unit Test Container)
Langkah ini memastikan image aplikasi backend dapat dibuild dan dijalankan secara mandiri.

# 1. Masuk ke folder backend
cd backend/

# 2. Build Image
docker build -t inventory-backend:v1 .

# 3. Run Container
# (Mapping port 5000 di laptop ke 5000 di container)
docker run --name backend-test -p 5000:5000 --rm inventory-backend:v1

# 4. Kembali ke root folder setelah selesai (Ctrl+C untuk stop)
cd ..

2. Test Keseluruhan (Docker Compose)
Menjalankan seluruh stack (Backend + PostgreSQL + Redis) secara bersamaan untuk menguji koneksi antar service.

# Pastikan Anda berada di root folder (simu-inventory)

# 1. Jalankan stack
docker compose up -d --build

# 2. Cek status container (Pastikan semua 'Healthy' / 'Up')
docker compose ps

# 3. Matikan service (PENTING: Agar port tidak bentrok dengan Terraform)
docker compose down

3. Test Terraform (Infrastructure as Code)
Melakukan provisioning infrastruktur Docker secara deklaratif menggunakan Terraform.

# 1. Inisialisasi Provider (Download plugin docker)
terraform init

# 2. Rencana Eksekusi (Preview resource yang akan dibuat)
terraform plan

# 3. Eksekusi (Deploy container)
terraform apply -auto-approve

# 4. Validasi
# Cek apakah container inventory-backend-tf, redis, dan db berjalan:
docker ps

# 5. Bersihkan Environment (Hapus infrastruktur)
terraform destroy -auto-approve