### 1. Aktifkan Buildx
Biasanya sudah ada di Docker versi terbaru, tapi pastikan builder aktif:

```bash
docker buildx create --use
docker buildx inspect --bootstrap
```

### 2. Build multi‑platform dan push
Jalankan perintah berikut di direktori yang berisi `Dockerfile` dan `docker-entrypoint.sh`:

```bash
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  -t {{user_name}}/mariadb:5.5 \
  --push .
```

Penjelasan:
- `--platform linux/amd64,linux/arm64` → target arsitektur.
- `-t {{user_name}}/mariadb:5.5` → nama image di Docker Hub.
- `--push` → langsung push ke Docker Hub setelah build selesai.
- `.` → konteks build (direktori saat ini).

### 3. Login ke Docker Hub
Pastikan sudah login sebelum push:

```bash
docker login -u {{user_name}}
```

### 4. Verifikasi hasil
Setelah build selesai, cek manifest multi‑arch:

```bash
docker buildx imagetools inspect {{user_name}}/mariadb:5.5
```

Output akan menunjukkan platform `linux/amd64` dan `linux/arm64`.

---

## Cara Menjalankan

### Basic run
Menjalankan container dengan root password:

```bash
docker run -d \
  --name mariadb55 \
  -e MYSQL_ROOT_PASSWORD=supersecret \
  -p 3306:3306 \
  {{user_name}}/mariadb:5.5
```

### Root tanpa password
Jika ingin root tanpa password (misalnya untuk development):

```bash
docker run -d \
  --name mariadb55 \
  -e MYSQL_ALLOW_EMPTY_PASSWORD=yes \
  -p 3306:3306 \
  {{user_name}}/mariadb:5.5
```

### Tambah database & user
Bisa langsung buat database dan user dengan environment variable:

```bash
docker run -d \
  --name mariadb55 \
  -e MYSQL_ROOT_PASSWORD=supersecret \
  -e MYSQL_DATABASE=mydb \
  -e MYSQL_USER=myuser \
  -e MYSQL_PASSWORD=mypass \
  -p 3306:3306 \
  {{user_name}}/mariadb:5.5
```

### Volume untuk data
Agar data tidak hilang saat container stop, mount volume:

```bash
docker run -d \
  --name mariadb55 \
  -e MYSQL_ROOT_PASSWORD=supersecret \
  -v $(pwd)/data:/var/lib/mysql \
  -p 3306:3306 \
  {{user_name}}/mariadb:5.5
```

## Connect ke database
Gunakan client `mysql`:

```bash
docker exec -it mariadb55 mysql -uroot -p
```

Jika menggunakan `MYSQL_ALLOW_EMPTY_PASSWORD=yes`, cukup:

```bash
docker exec -it mariadb55 mysql -uroot
```

## Environment Variables

| Variable                | Default    | Deskripsi                                    |
|--------------------------|------------|----------------------------------------------|
| `MYSQL_ROOT_PASSWORD`    | `root`     | Password root (abaikan jika `MYSQL_ALLOW_EMPTY_PASSWORD=yes`) |
| `MYSQL_ALLOW_EMPTY_PASSWORD` | `no` | Jika `yes`, root tanpa password              |
| `MYSQL_DATABASE`         | `testdb`   | Database yang otomatis dibuat                |
| `MYSQL_USER`             | `testuser` | User tambahan                                |
| `MYSQL_PASSWORD`         | `testpass` | Password user tambahan                       |

---

Image ini mendukung multi‑platform build (`linux/amd64` dan `linux/arm64`) sehingga bisa dijalankan di server x86_64 maupun ARM64.
```

# Alpine
## ▶️ Cara Pakai

### Root pakai password

```bash
docker run -d \
  -e MYSQL_ROOT_PASSWORD=secret \
  -e MYSQL_DATABASE=appdb \
  -e MYSQL_USER=app \
  -e MYSQL_PASSWORD=apppass \
  -p 3306:3306 \
  weda90/mariadb:alpine-arm64
```

### Root tanpa password (legacy)

```bash
docker run -d \
  -e MYSQL_ROOT_NO_PASSWORD=yes \
  -p 3306:3306 \
  weda90/mariadb:alpine-arm64
```
