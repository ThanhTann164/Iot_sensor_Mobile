# 📱 Flutter IoT Smart Home App

Ứng dụng Flutter điều khiển nhà thông minh IoT với UI đẹp, dark mode, và tích hợp MQTT realtime.

## 🎨 Tính năng UI

- ✅ **Dark Mode** chủ đạo với gradient header xanh lá
- ✅ **Dashboard Grid 2 cột** với sensor cards đẹp
- ✅ **Bottom Navigation** với 4 tabs
- ✅ **Gradient AppBar** với viền cong
- ✅ **Sensor Cards** với icon tròn màu sắc, giá trị lớn
- ✅ **Device Control** với toggle switches iOS style
- ✅ **Charts** với Syncfusion Flutter Charts
- ✅ **Settings** với các tùy chọn cá nhân hóa

## 📋 Yêu cầu

- Flutter SDK >= 3.22.0
- Dart SDK >= 3.0.0
- Android Studio / VS Code với Flutter extension

## 🚀 Cài đặt và chạy

### 1. Cài đặt dependencies

```bash
cd flutter_iot_app
flutter pub get
```

### 2. Cấu hình môi trường

Copy `.env.example` thành `.env` và cập nhật:

```env
API_BASE_URL=http://192.168.1.193:5000
MQTT_BROKER=e03df423236e44ddb9a9984b6d8d64d0.s1.eu.hivemq.cloud
MQTT_PORT=8883
MQTT_USERNAME=MinhTri
MQTT_PASSWORD=21032003@LvT
```

### 3. Chạy ứng dụng

```bash
# Development
flutter run

# Release build
flutter build apk --release
```

## 📁 Cấu trúc dự án

```
lib/
├── main.dart
├── common/
│   ├── theme/          # App colors, theme
│   ├── widgets/        # Reusable widgets
│   └── styles/         # Common styles
├── data/
│   └── models/         # Data models
├── services/
│   ├── api/            # API service
│   ├── mqtt/           # MQTT service
│   ├── fcm/            # Firebase Cloud Messaging
│   └── storage/        # Secure storage
└── features/
    ├── auth/           # Authentication
    ├── dashboard/      # Dashboard với sensor cards
    ├── devices/        # Device control
    ├── charts/         # Charts screen
    └── settings/        # Settings screen
```

## 🎯 Các màn hình chính

### 1. Dashboard
- Grid 2 cột hiển thị sensors
- Auto refresh mỗi 2 giây
- Pull to refresh
- Sensor cards với icon và màu sắc riêng

### 2. Devices
- Toggle switches cho 8 thiết bị
- Hiển thị trạng thái MQTT connection
- Publish MQTT khi toggle

### 3. Charts
- Biểu đồ nhiệt độ, độ ẩm, gas
- Time range selector (1h, 6h, 24h, 7d)
- Syncfusion charts

### 4. Settings
- Dark mode toggle
- Notifications toggle
- Account settings
- Logout

## 🔌 Kết nối API

App tự động detect API URL:
- Trên máy tính: `http://localhost:5000`
- Trên điện thoại: `http://192.168.1.193:5000`

## 📱 Build cho mobile

### Android:
```bash
flutter build apk --release
```

### iOS:
```bash
flutter build ios --release
```

## 🎨 UI Components

### SensorCard
- Icon tròn với màu sắc
- Giá trị lớn (32px)
- Subtitle trạng thái
- Bo góc 20px

### GradientAppBar
- Gradient xanh lá (#10B981 → #34D399)
- Viền cong ở dưới
- Actions: Dark mode, Settings

### BottomNavBar
- 4 tabs: Dashboard, Devices, Charts, Settings
- Material icons
- Active state với màu xanh lá

## 🔄 Realtime Updates

- Dashboard tự động cập nhật mỗi 2 giây từ API
- MQTT stream cho realtime sensor data (khi tích hợp)
- Pull to refresh trên mọi màn hình

## 📝 Lưu ý

- App hiện tại dùng HTTP API để lấy dữ liệu
- MQTT service đã được tích hợp sẵn, chỉ cần enable
- Firebase FCM đã setup nhưng cần cấu hình thêm

## 🐛 Troubleshooting

### Không kết nối được API:
1. Kiểm tra IP trong code (hiện tại: 192.168.1.193)
2. Đảm bảo server đang chạy
3. Kiểm tra firewall

### Build errors:
```bash
flutter clean
flutter pub get
flutter run
```

---

**Phiên bản:** 1.0.0  
**Cập nhật:** 2025


