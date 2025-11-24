# 📱 Hướng dẫn truy cập từ điện thoại cùng mạng WiFi

## 🎯 Mục tiêu
Truy cập ứng dụng IoT Dashboard từ điện thoại thông qua cùng mạng WiFi với máy tính chạy server.

---

## 📋 Bước 1: Kiểm tra IP của máy tính

### Trên Windows:

1. Mở **Command Prompt** hoặc **PowerShell**
2. Chạy lệnh:
   ```bash
   ipconfig
   ```
3. Tìm dòng **IPv4 Address** trong phần **Wireless LAN adapter Wi-Fi** hoặc **Ethernet adapter**
   - Ví dụ: `192.168.1.193` (đây là IP của máy bạn trong mạng WiFi)

### Trên Mac/Linux:

1. Mở **Terminal**
2. Chạy lệnh:
   ```bash
   ifconfig
   ```
   hoặc
   ```bash
   ip addr
   ```
3. Tìm địa chỉ IP trong phần `wlan0` hoặc `en0`

---

## 🚀 Bước 2: Khởi động Server

### Cách 1: Chạy trực tiếp (xem log)

Mở PowerShell hoặc Command Prompt và chạy:

```powershell
cd "D:\Download\Doan (1)\Doan"
python mqtt_to_kafka.py
```

**Lưu ý:** Server sẽ hiển thị IP address khi khởi động:
```
* Running on http://127.0.0.1:5000
* Running on http://192.168.1.193:5000  ← Đây là IP để truy cập từ điện thoại
```

### Cách 2: Chạy trong background (Windows)

Tạo file `start-server.bat`:

```batch
@echo off
cd /d "D:\Download\Doan (1)\Doan"
start "IoT Server" python mqtt_to_kafka.py
pause
```

Double-click vào file `.bat` để chạy.

---

## 📱 Bước 3: Kết nối điện thoại

### Yêu cầu:
- ✅ Điện thoại và máy tính **cùng mạng WiFi**
- ✅ Firewall Windows cho phép kết nối đến port 5000
- ✅ Server đang chạy và hiển thị IP address

### Các bước:

1. **Mở trình duyệt trên điện thoại** (Chrome, Safari, Firefox...)

2. **Nhập địa chỉ** theo format:
   ```
   http://[IP_MÁY_TÍNH]:5000
   ```
   
   Ví dụ:
   ```
   http://192.168.1.193:5000
   ```

3. **Các trang có sẵn:**
   - **Dashboard:** `http://192.168.1.193:5000/dashboard.html`
   - **Điều khiển:** `http://192.168.1.193:5000/control.html`
   - **Quản lý thiết bị:** `http://192.168.1.193:5000/devices.html`
   - **Mobile App:** `http://192.168.1.193:5000/mobile` ⭐ (Khuyên dùng cho điện thoại)

---

## 🔥 Bước 4: Mở Firewall (Nếu cần)

Nếu không truy cập được, có thể cần mở port 5000 trong Firewall:

### Windows Firewall:

1. Mở **Windows Defender Firewall**
2. Chọn **Advanced settings**
3. Chọn **Inbound Rules** → **New Rule**
4. Chọn **Port** → **Next**
5. Chọn **TCP**, nhập port **5000** → **Next**
6. Chọn **Allow the connection** → **Next**
7. Chọn tất cả profiles → **Next**
8. Đặt tên: "IoT Server Port 5000" → **Finish**

### Hoặc chạy lệnh PowerShell (Admin):

```powershell
New-NetFirewallRule -DisplayName "IoT Server Port 5000" -Direction Inbound -LocalPort 5000 -Protocol TCP -Action Allow
```

---

## ✅ Kiểm tra kết nối

### Từ điện thoại:

1. Mở trình duyệt
2. Truy cập: `http://[IP]:5000/api/health`
3. Nếu thấy JSON response như sau là thành công:
   ```json
   {
     "status": "ok",
     "mqtt_connected": true,
     "sensors_count": 3,
     "timestamp": 1234567890.0
   }
   ```

### Từ máy tính:

Mở trình duyệt và truy cập:
- `http://localhost:5000/api/health`
- Hoặc `http://127.0.0.1:5000/api/health`

---

## 🎨 Gợi ý sử dụng trên điện thoại

### 1. Thêm vào màn hình chính (PWA)

**Trên Android (Chrome):**
1. Mở trang web trong Chrome
2. Nhấn menu (3 chấm) → **Add to Home screen**
3. Đặt tên và thêm icon

**Trên iOS (Safari):**
1. Mở trang web trong Safari
2. Nhấn nút **Share** (hình vuông với mũi tên)
3. Chọn **Add to Home Screen**

### 2. Sử dụng Mobile App

Truy cập: `http://[IP]:5000/mobile`

Ứng dụng này được tối ưu cho mobile với:
- ✅ Giao diện responsive
- ✅ Đăng nhập/Đăng ký
- ✅ Cá nhân hóa (theme, favorite sensors)
- ✅ Cập nhật realtime

---

## 🐛 Xử lý lỗi thường gặp

### ❌ "Không thể kết nối"

**Nguyên nhân:**
- IP không đúng
- Firewall chặn port 5000
- Server chưa chạy
- Khác mạng WiFi

**Giải pháp:**
1. Kiểm tra IP lại bằng `ipconfig`
2. Đảm bảo server đang chạy
3. Kiểm tra firewall
4. Đảm bảo cùng WiFi

### ❌ "404 Not Found"

**Nguyên nhân:**
- URL sai
- File không tồn tại

**Giải pháp:**
- Kiểm tra lại URL
- Đảm bảo server đã khởi động hoàn toàn

### ❌ "Connection refused"

**Nguyên nhân:**
- Server chưa khởi động
- Port bị chiếm

**Giải pháp:**
1. Kiểm tra server có đang chạy không
2. Thử restart server
3. Kiểm tra port 5000 có đang được sử dụng không:
   ```powershell
   netstat -ano | findstr :5000
   ```

---

## 📝 Lưu ý quan trọng

1. **IP có thể thay đổi:** Mỗi lần kết nối WiFi mới, IP có thể khác. Kiểm tra lại bằng `ipconfig`.

2. **Bảo mật:** 
   - Server này chỉ dùng cho mạng nội bộ
   - Không nên expose ra internet công cộng
   - Trong production, cần thêm authentication và HTTPS

3. **Performance:**
   - Server Flask development không tối ưu cho production
   - Nên dùng Gunicorn hoặc uWSGI cho production

4. **Kafka không bắt buộc:**
   - Server vẫn chạy được nếu Kafka không kết nối được
   - Chỉ không gửi dữ liệu vào Kafka, API vẫn hoạt động bình thường

---

## 🎯 Tóm tắt nhanh

1. ✅ Tìm IP máy tính: `ipconfig` → tìm IPv4 Address
2. ✅ Khởi động server: `python mqtt_to_kafka.py`
3. ✅ Mở firewall port 5000 (nếu cần)
4. ✅ Từ điện thoại: `http://[IP]:5000/mobile`
5. ✅ Thêm vào màn hình chính để dễ truy cập

---

**Ví dụ cụ thể:**

Nếu IP máy tính là `192.168.1.193`:

- Dashboard: `http://192.168.1.193:5000/dashboard.html`
- Control: `http://192.168.1.193:5000/control.html`
- Mobile App: `http://192.168.1.193:5000/mobile` ⭐

**Chúc bạn thành công! 🎉**


