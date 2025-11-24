# 📱 Hướng dẫn sử dụng Mobile App - IoT Dashboard

## 🚀 Tổng quan

Ứng dụng mobile này cho phép bạn cá nhân hóa trải nghiệm giám sát thiết bị IoT với các tính năng:

- ✅ Đăng ký/Đăng nhập tài khoản cá nhân
- ✅ Cá nhân hóa giao diện (chế độ sáng/tối)
- ✅ Chọn cảm biến yêu thích để hiển thị
- ✅ Cập nhật dữ liệu realtime
- ✅ Giao diện tối ưu cho mobile

---

## 📋 Yêu cầu

- API server đang chạy tại `http://localhost:5000`
- Trình duyệt web trên điện thoại (Chrome, Safari, Firefox)
- Kết nối internet để truy cập API

---

## 🔧 Cài đặt và khởi động

### 1. Khởi động API Server

```bash
cd Doan
python mqtt_to_kafka.py
```

API sẽ chạy tại: `http://localhost:5000`

### 2. Truy cập Mobile App

**Trên máy tính:**
- Mở trình duyệt và truy cập: `http://localhost:5000/mobile`

**Trên điện thoại (cùng mạng WiFi):**
- Tìm địa chỉ IP của máy tính: 
  - Windows: `ipconfig` (tìm IPv4 Address)
  - Mac/Linux: `ifconfig` hoặc `ip addr`
- Mở trình duyệt trên điện thoại và truy cập: `http://[IP_ADDRESS]:5000/mobile`
  - Ví dụ: `http://192.168.1.100:5000/mobile`

**Lưu ý:** Đảm bảo firewall cho phép kết nối đến port 5000

---

## 📱 Sử dụng ứng dụng

### Đăng ký tài khoản mới

1. Mở ứng dụng, bạn sẽ thấy màn hình đăng nhập
2. Nhấn vào "Chưa có tài khoản? Đăng ký ngay"
3. Điền thông tin:
   - **Tên đăng nhập** (bắt buộc)
   - **Mật khẩu** (bắt buộc)
   - **Email** (tùy chọn)
4. Nhấn "Đăng ký"
5. Sau khi đăng ký thành công, bạn sẽ tự động đăng nhập

### Đăng nhập

1. Nhập **Tên đăng nhập** và **Mật khẩu**
2. Nhấn "Đăng nhập"
3. Nếu thông tin đúng, bạn sẽ vào màn hình Dashboard

### Dashboard - Xem dữ liệu sensors

- Dashboard hiển thị các cảm biến đang hoạt động
- Dữ liệu tự động cập nhật mỗi 2 giây
- Mỗi card hiển thị:
  - Tên cảm biến
  - Giá trị hiện tại
  - Đơn vị và thông tin bổ sung

**Các cảm biến có sẵn:**
- 🌡️ **Nhiệt độ & Độ ẩm** (DHT22)
- 💨 **Khí Gas** (MQ2)
- 🌧️ **Cảm biến mưa**
- ☀️ **Ánh sáng**
- 🚶 **Chuyển động** (PIR)

### Cài đặt - Cá nhân hóa

Nhấn vào icon ⚙️ ở góc trên bên phải hoặc chọn tab "Cài đặt" ở thanh điều hướng dưới.

#### 1. Chế độ tối (Dark Mode)

- Bật/tắt chế độ tối để bảo vệ mắt khi sử dụng ban đêm
- Tùy chọn này được lưu tự động

#### 2. Thông báo

- Bật/tắt thông báo từ hệ thống
- (Tính năng này sẽ được mở rộng trong tương lai)

#### 3. Cảm biến yêu thích

- Chọn các cảm biến bạn muốn hiển thị trên Dashboard
- Chỉ các cảm biến được chọn sẽ xuất hiện trên màn hình chính
- Nếu không chọn cảm biến nào, tất cả cảm biến sẽ được hiển thị

### Đăng xuất

1. Vào màn hình "Cài đặt"
2. Cuộn xuống và nhấn nút "Đăng xuất"
3. Xác nhận đăng xuất
4. Bạn sẽ quay lại màn hình đăng nhập

---

## 🔌 API Endpoints cho Mobile App

Ứng dụng mobile sử dụng các API endpoints sau:

### User Management

- `POST /api/users/register` - Đăng ký user mới
- `POST /api/users/login` - Đăng nhập
- `GET /api/users/<user_id>` - Lấy thông tin user
- `PUT /api/users/<user_id>/preferences` - Cập nhật preferences

### Sensor Data

- `GET /api/data` - Lấy tất cả dữ liệu sensors
- `GET /api/users/<user_id>/sensors` - Lấy dữ liệu sensors theo preferences

---

## 💾 Lưu trữ dữ liệu

- **Thông tin đăng nhập:** Được lưu trong `localStorage` của trình duyệt
- **Preferences:** Được lưu trên server và đồng bộ tự động
- **User data:** Được lưu trong memory của server (sẽ mất khi restart server)

**Lưu ý:** Trong production, nên sử dụng database để lưu trữ user data và preferences.

---

## 🎨 Tính năng cá nhân hóa

### 1. Theme (Chế độ sáng/tối)

- Mỗi user có thể chọn theme riêng
- Theme được lưu và tự động áp dụng khi đăng nhập lại

### 2. Favorite Sensors

- User có thể chọn các cảm biến quan trọng nhất với mình
- Dashboard chỉ hiển thị các cảm biến đã chọn
- Giúp giao diện gọn gàng và tập trung vào thông tin quan trọng

### 3. Notifications

- Tùy chọn bật/tắt thông báo
- (Sẽ được mở rộng với push notifications trong tương lai)

---

## 🐛 Xử lý lỗi

### Không thể kết nối API

- Kiểm tra API server có đang chạy không: `http://localhost:5000/api/health`
- Kiểm tra địa chỉ IP và port
- Kiểm tra firewall và network

### Đăng nhập thất bại

- Kiểm tra username và password đã đúng chưa
- Thử đăng ký tài khoản mới nếu chưa có

### Dữ liệu không cập nhật

- Kiểm tra kết nối internet
- Kiểm tra MQTT broker và sensors có đang hoạt động không
- Refresh trang web

---

## 📝 Ghi chú

- Ứng dụng này là Progressive Web App (PWA), có thể thêm vào màn hình chính điện thoại
- Dữ liệu user hiện tại được lưu trong memory, sẽ mất khi restart server
- Để production, nên tích hợp database (SQLite, PostgreSQL, MongoDB...)
- Có thể mở rộng thêm tính năng: push notifications, lịch sử dữ liệu, biểu đồ...

---

## 🔗 Liên kết

- **API Documentation:** Xem file `API_DOCUMENTATION.md`
- **Web Dashboard:** `http://localhost:5000/dashboard.html`
- **Mobile App:** `http://localhost:5000/mobile`

---

**Phiên bản:** 1.0  
**Cập nhật:** 2025


