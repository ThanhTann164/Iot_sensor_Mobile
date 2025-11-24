# Smart Home IoT Flutter App

Ứng dụng Flutter điều khiển nhà thông minh IoT với tích hợp MQTT realtime, Firebase Cloud Messaging, và API backend.

## 🚀 Tính năng

- ✅ **Đăng nhập/Đăng ký** với JWT authentication
- ✅ **Dashboard realtime** hiển thị dữ liệu cảm biến từ MQTT
- ✅ **Điều khiển thiết bị** (Đèn, Quạt, Cửa, Relay 1-4, Tự động)
- ✅ **Biểu đồ** theo thời gian (1h, 6h, 24h, 7 ngày)
- ✅ **Cảnh báo realtime** từ MQTT với popup và FCM push notifications
- ✅ **Camera streaming** (placeholder - sẵn sàng tích hợp RTSP/WebRTC)
- ✅ **Dark mode** UI hiện đại

## 📋 Yêu cầu

- Flutter SDK >= 3.22.0
- Dart SDK >= 3.0.0
- Android Studio / VS Code với Flutter extension
- Firebase project (cho FCM)
- MQTT Broker (HiveMQ Cloud hoặc tự host)

## 🔧 Cài đặt

### 1. Clone và cài đặt dependencies

```bash
cd flutter_iot_app
flutter pub get
```

### 2. Cấu hình môi trường

Copy file `.env.example` thành `.env`:

```bash
cp .env.example .env
```

Chỉnh sửa file `.env` với thông tin của bạn:

```env
# API Configuration
API_BASE_URL=http://192.168.1.193:5000

# MQTT Configuration
MQTT_BROKER=your-mqtt-broker.com
MQTT_PORT=8883
MQTT_USERNAME=your-username
MQTT_PASSWORD=your-password
MQTT_CLIENT_ID=flutter_iot_app

# Firebase Configuration
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_APP_ID=your-app-id
```

### 3. Cấu hình Firebase

#### Android:

1. Tải file `google-services.json` từ Firebase Console
2. Đặt vào `android/app/google-services.json`
3. Thêm vào `android/build.gradle`:
```gradle
dependencies {
    classpath 'com.google.gms:google-services:4.4.0'
}
```
4. Thêm vào `android/app/build.gradle`:
```gradle
apply plugin: 'com.google.gms.google-services'
```

#### iOS:

1. Tải file `GoogleService-Info.plist` từ Firebase Console
2. Đặt vào `ios/Runner/GoogleService-Info.plist`
3. Thêm vào `ios/Podfile`:
```ruby
pod 'Firebase/Messaging'
```

### 4. Cấu hình MQTT Broker

#### Sử dụng HiveMQ Cloud (khuyến nghị):

1. Đăng ký tài khoản tại [HiveMQ Cloud](https://www.hivemq.com/cloud/)
2. Tạo cluster mới
3. Lấy thông tin connection (broker URL, port, username, password)
4. Cập nhật vào file `.env`

#### Hoặc sử dụng MQTT broker của bạn:

Cập nhật `MQTT_BROKER`, `MQTT_PORT`, `MQTT_USERNAME`, `MQTT_PASSWORD` trong `.env`

## 🏃 Chạy ứng dụng

### Development mode:

```bash
flutter run
```

### Release build:

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

## 📁 Cấu trúc dự án

```
lib/
├── main.dart
├── core/
│   ├── config/          # App configuration
│   ├── constants/       # App constants
│   ├── theme/           # Theme configuration
│   └── utils/           # Utility functions
├── data/
│   ├── models/          # Data models
│   └── repository/      # Data repositories
├── services/
│   ├── api/             # API service
│   ├── mqtt/            # MQTT service
│   ├── fcm/             # Firebase Cloud Messaging
│   └── storage/         # Secure storage
├── features/
│   ├── auth/            # Authentication
│   ├── dashboard/       # Dashboard screen
│   ├── devices/         # Device control
│   ├── charts/          # Charts screen
│   ├── camera/          # Camera streaming
│   └── alerts/          # Alerts screen
└── widgets/             # Reusable widgets
```

## 🔌 MQTT Topics

### Subscribe:
- `home/sensors/#` - Tất cả dữ liệu cảm biến
- `home/device/state` - Trạng thái thiết bị
- `home/alerts/#` - Cảnh báo

### Publish:
- `home/device/control` - Điều khiển thiết bị

### Payload mẫu:

**Sensor data:**
```json
{
  "temp": 28.5,
  "humidity": 70,
  "gas": 300,
  "rain": 0,
  "light": 350,
  "motion": 1
}
```

**Device control:**
```json
{
  "device": "light_1",
  "state": "on"
}
```

## 🎨 Mở rộng thêm thiết bị

### Thêm thiết bị mới vào Dashboard:

1. **Thêm vào `devices_screen.dart`:**

```dart
DeviceControlCard(
  title: 'Tên thiết bị',
  deviceId: 'device_id',
  icon: Icons.your_icon,
  mqttService: mqttService,
),
```

2. **Cập nhật device control logic trong `mqtt_service.dart`:**

Thiết bị sẽ tự động publish MQTT message khi toggle.

3. **Thêm vào backend API (nếu cần):**

Tạo endpoint mới trong `mqtt_to_kafka.py` để xử lý device control.

## 🐛 Xử lý lỗi

### MQTT không kết nối được:

1. Kiểm tra MQTT broker URL và port
2. Kiểm tra username/password
3. Kiểm tra firewall/network
4. Xem logs trong console

### Firebase không hoạt động:

1. Kiểm tra `google-services.json` / `GoogleService-Info.plist`
2. Kiểm tra Firebase project configuration
3. Đảm bảo đã enable Cloud Messaging trong Firebase Console

### API không kết nối:

1. Kiểm tra `API_BASE_URL` trong `.env`
2. Đảm bảo backend server đang chạy
3. Kiểm tra CORS settings trên backend

## 📝 Ghi chú

- App sử dụng Riverpod cho state management
- MQTT service tự động reconnect khi mất kết nối
- JWT token tự động refresh khi hết hạn
- Dữ liệu cảm biến cập nhật realtime qua MQTT stream

## 🔗 Liên kết

- [Flutter Documentation](https://flutter.dev/docs)
- [MQTT Client Package](https://pub.dev/packages/mqtt_client)
- [Firebase Cloud Messaging](https://firebase.google.com/docs/cloud-messaging)
- [Riverpod Documentation](https://riverpod.dev/)

## 📄 License

MIT License

## 👨‍💻 Tác giả

Smart Home IoT Team

---

**Lưu ý:** Đảm bảo bạn đã cấu hình đúng MQTT broker và Firebase trước khi chạy app. Xem file `.env.example` để biết các biến môi trường cần thiết.


