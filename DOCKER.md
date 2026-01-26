# Docker Setup - Language Learning App

Hướng dẫn sử dụng Docker để chạy ứng dụng Language Learning App.

## Yêu cầu

- [Docker](https://docs.docker.com/get-docker/) >= 20.10
- [Docker Compose](https://docs.docker.com/compose/install/) >= 2.0

## Cấu trúc Docker

```
language_learning_app/
├── docker-compose.yml        # File chính để orchestrate services
├── docker-compose.prod.yml   # Override cho môi trường production
├── .env.docker               # Template biến môi trường
├── .dockerignore             # Ignore files khi build
├── backend/
│   ├── Dockerfile           # Dockerfile cho backend API
│   └── .dockerignore        # Ignore files cho backend
└── database/
    └── schema.sql           # Schema được tự động import
```

## Các Services

| Service | Port | Mô tả |
|---------|------|-------|
| `backend` | 3000 | Node.js/Express API |
| `db` | 3306 | MySQL 8.0 Database |
| `phpmyadmin` | 8080 | Database management (optional) |

## Hướng dẫn sử dụng

### 1. Chuẩn bị môi trường

```bash
# Copy file environment
cp .env.docker .env

# Chỉnh sửa file .env theo nhu cầu
# Đặc biệt cần thay đổi JWT_SECRET cho production
```

### 2. Khởi động Development

```bash
# Khởi động backend + database
docker-compose up -d

# Xem logs
docker-compose logs -f

# Khởi động với phpMyAdmin (quản lý database)
docker-compose --profile tools up -d
```

### 3. Kiểm tra trạng thái

```bash
# Xem trạng thái các containers
docker-compose ps

# Kiểm tra health của API
curl http://localhost:3000/api/health

# Xem logs của từng service
docker-compose logs -f backend
docker-compose logs -f db
```

### 4. Dừng services

```bash
# Dừng tất cả containers
docker-compose down

# Dừng và xóa volumes (database data)
docker-compose down -v
```

## Khởi động Production

```bash
# Build và chạy với cấu hình production
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build

# Hoặc với file .env riêng
docker-compose -f docker-compose.yml -f docker-compose.prod.yml --env-file .env.prod up -d
```

## Kết nối Flutter App với Docker Backend

Trong Flutter app, cập nhật `api_service.dart`:

```dart
// Development (chạy trên máy local)
// Android Emulator: 10.0.2.2 (đại diện cho localhost của máy host)
// iOS Simulator: localhost hoặc 127.0.0.1
// Physical Device: IP address của máy chạy Docker

class ApiService {
  // Cho Android Emulator
  static const String baseUrl = 'http://10.0.2.2:3000/api';
  
  // Cho iOS Simulator hoặc Web
  // static const String baseUrl = 'http://localhost:3000/api';
  
  // Cho Physical Device (thay YOUR_IP bằng IP máy tính)
  // static const String baseUrl = 'http://YOUR_IP:3000/api';
}
```

## Commands hữu ích

```bash
# Rebuild containers sau khi thay đổi code
docker-compose up -d --build

# Vào container để debug
docker exec -it language_learning_api sh
docker exec -it language_learning_db mysql -u root -p

# Xem resource usage
docker stats

# Reset database (xóa data và tạo lại)
docker-compose down -v
docker-compose up -d

# Xem network
docker network ls
docker network inspect language_learning_app_app_network
```

## Troubleshooting

### 1. Container không start được

```bash
# Kiểm tra logs
docker-compose logs backend
docker-compose logs db

# Kiểm tra port đã được sử dụng chưa
netstat -an | findstr :3000
netstat -an | findstr :3306
```

### 2. Database connection failed

- Đảm bảo container `db` đã healthy trước khi `backend` start
- Kiểm tra credentials trong file `.env`
- Đợi khoảng 30s cho MySQL khởi động hoàn toàn

### 3. Permission denied

```bash
# Windows: Chạy Docker Desktop as Administrator
# Linux/Mac: Thêm user vào docker group
sudo usermod -aG docker $USER
```

### 4. Reset hoàn toàn

```bash
# Xóa tất cả containers, volumes, networks
docker-compose down -v --rmi all

# Xóa Docker cache
docker system prune -a
```

## Biến môi trường

| Variable | Default | Mô tả |
|----------|---------|-------|
| `NODE_ENV` | development | Môi trường chạy |
| `API_PORT` | 3000 | Port của backend API |
| `DB_ROOT_PASSWORD` | rootpassword | MySQL root password |
| `DB_NAME` | language_learning_db | Tên database |
| `DB_USER` | app_user | MySQL user |
| `DB_PASSWORD` | app_password | MySQL password |
| `DB_PORT` | 3306 | MySQL port |
| `JWT_SECRET` | ... | Secret key cho JWT |
| `JWT_EXPIRES_IN` | 7d | Thời gian hết hạn token |
| `PHPMYADMIN_PORT` | 8080 | Port của phpMyAdmin |

## Tài nguyên

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [MySQL Docker Image](https://hub.docker.com/_/mysql)
- [Node.js Docker Best Practices](https://github.com/nodejs/docker-node/blob/main/docs/BestPractices.md)
