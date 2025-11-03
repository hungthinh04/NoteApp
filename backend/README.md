# Backend API - NoteBook

Backend API chuyên nghiệp được xây dựng với Express.js, MongoDB và các công nghệ hiện đại.

## 🚀 Cài đặt

1. Cài đặt dependencies:
```bash
npm install
```

2. Tạo file `.env` từ `.env.example`:
```bash
cp .env.example .env
```

3. Cấu hình các biến môi trường trong file `.env`

4. Chạy server:
```bash
# Development mode (với nodemon)
npm run dev

# Production mode
npm start
```

## 📁 Cấu trúc thư mục

```
backend/
├── config/           # Cấu hình (database, ...)
├── controllers/      # Logic xử lý request
├── middleware/       # Custom middleware
├── models/           # Mongoose models
├── routes/           # API routes
├── validations/      # Joi validation schemas
├── utils/            # Utility functions
├── app.js            # Express app configuration
├── server.js         # Server entry point
└── package.json
```

## 🔧 Biến môi trường

- `NODE_ENV`: Môi trường (development/production)
- `PORT`: Port server (mặc định: 5000)
- `MONGODB_URI`: MongoDB connection string
- `CLIENT_URL`: URL của frontend client

## 📡 API Endpoints

### Health Check
- `GET /health` - Kiểm tra trạng thái server

### Examples
- `GET /api/examples` - Lấy tất cả examples
- `GET /api/examples/:id` - Lấy example theo ID
- `POST /api/examples` - Tạo mới example
- `PUT /api/examples/:id` - Cập nhật example
- `DELETE /api/examples/:id` - Xóa example

## 🛠️ Công nghệ sử dụng

- **Express.js** - Web framework
- **MongoDB** - Database
- **Mongoose** - ODM cho MongoDB
- **Joi** - Schema validation
- **Helmet** - Security headers
- **Morgan** - HTTP request logger
- **CORS** - Cross-Origin Resource Sharing
- **dotenv** - Environment variables

## 📝 Ghi chú

- Sử dụng async/await với asyncHandler middleware để xử lý lỗi
- Validation được thực hiện với Joi
- Error handling tập trung trong errorHandler middleware
- Code được tổ chức theo mô hình MVC

