# 📚 Tài liệu hướng dẫn sử dụng API - MQTT to Kafka

## 🚀 Tổng quan

API này cung cấp các endpoints để truy cập dữ liệu từ các sensors IoT thông qua MQTT và Kafka.

**Base URL:** `http://localhost:5000`

**Trạng thái:** API đang chạy và sẵn sàng sử dụng

---

## 📋 Mục lục

1. [Cài đặt và khởi động](#cài-đặt-và-khởi-động)
2. [Các API Endpoints](#các-api-endpoints)
3. [Ví dụ sử dụng](#ví-dụ-sử-dụng)
4. [Mã lỗi](#mã-lỗi)
5. [Cấu trúc dữ liệu](#cấu-trúc-dữ-liệu)

---

## 🔧 Cài đặt và khởi động

### Yêu cầu hệ thống

- Python 3.8+
- Docker và Docker Compose
- Các thư viện Python:
  - `flask`
  - `flask-cors`
  - `kafka-python`
  - `paho-mqtt`

### Cài đặt dependencies

```bash
pip install flask flask-cors kafka-python paho-mqtt
```

### Khởi động Kafka và Zookeeper

```bash
cd Doan
docker-compose up -d
```

### Chạy API Server

```bash
cd Doan
python mqtt_to_kafka.py
```

API sẽ chạy tại: `http://localhost:5000`

---

## 📡 Các API Endpoints

### 1. **Trang chủ**

**GET** `/`

Trả về trang web `web.html` để xem dữ liệu sensors.

**Ví dụ:**
```bash
curl http://localhost:5000/
```

---

### 2. **Lấy tất cả dữ liệu**

**GET** `/api/data`

Lấy tất cả dữ liệu từ tất cả các sensors.

**Response:**
```json
{
  "rainSensor": {
    "rainAnalog": 1024,
    "rainStatus": "Dry"
  },
  "mq2Sensor": {
    "gasADC": 500,
    "gasVoltage": 0.4,
    "gasAlert": "Safe"
  },
  "dht22Sensor": {
    "temperature": 25.5,
    "humidity": 60.0
  }
}
```

**Ví dụ:**
```bash
curl http://localhost:5000/api/data
```

---

### 3. **Danh sách sensors**

**GET** `/api/sensors`

Lấy danh sách tất cả các sensors có sẵn và số lượng.

**Response:**
```json
{
  "available_sensors": ["rainSensor", "mq2Sensor", "dht22Sensor"],
  "count": 3,
  "timestamp": 1700640000.0
}
```

**Ví dụ:**
```bash
curl http://localhost:5000/api/sensors
```

---

### 4. **Thông tin về API**

**GET** `/api`

Lấy thông tin về tất cả các API endpoints có sẵn.

**Response:**
```json
{
  "message": "MQTT to Kafka API",
  "endpoints": {
    "GET /api/data": "Lấy tất cả dữ liệu từ sensors",
    "GET /api/sensors": "Danh sách các sensors có sẵn",
    ...
  },
  "status": "running",
  "mqtt_connected": true,
  "sensors_count": 3
}
```

**Ví dụ:**
```bash
curl http://localhost:5000/api
```

---

### 5. **Kiểm tra trạng thái**

**GET** `/api/health`

Kiểm tra trạng thái API, kết nối MQTT và số lượng sensors.

**Response:**
```json
{
  "status": "ok",
  "mqtt_connected": true,
  "sensors_count": 3,
  "timestamp": 1700640000.0
}
```

**Ví dụ:**
```bash
curl http://localhost:5000/api/health
```

---

### 6. **Dữ liệu cảm biến mưa**

**GET** `/api/sensors/rain`

Lấy dữ liệu từ cảm biến mưa.

**Response:**
```json
{
  "sensor": "rainSensor",
  "data": {
    "rainAnalog": 1024,
    "rainStatus": "Dry"
  },
  "timestamp": 1700640000.0
}
```

**Ví dụ:**
```bash
curl http://localhost:5000/api/sensors/rain
```

**Lỗi (404):**
```json
{
  "error": "Không có dữ liệu cảm biến mưa"
}
```

---

### 7. **Dữ liệu cảm biến khí gas (MQ2)**

**GET** `/api/sensors/gas`

Lấy dữ liệu từ cảm biến khí gas MQ2.

**Response:**
```json
{
  "sensor": "mq2Sensor",
  "data": {
    "gasADC": 500,
    "gasVoltage": 0.4,
    "gasAlert": "Safe"
  },
  "timestamp": 1700640000.0
}
```

**Ví dụ:**
```bash
curl http://localhost:5000/api/sensors/gas
```

---

### 8. **Dữ liệu nhiệt độ và độ ẩm**

**GET** `/api/sensors/temperature`

Lấy dữ liệu nhiệt độ và độ ẩm từ cảm biến DHT22.

**Response:**
```json
{
  "sensor": "dht22Sensor",
  "data": {
    "temperature": 25.5,
    "humidity": 60.0
  },
  "timestamp": 1700640000.0
}
```

**Ví dụ:**
```bash
curl http://localhost:5000/api/sensors/temperature
```

---

### 9. **Dữ liệu cảm biến ánh sáng**

**GET** `/api/sensors/light`

Lấy dữ liệu từ cảm biến ánh sáng.

**Response:**
```json
{
  "sensor": "lightSensor",
  "data": {
    "lightADC": 2000,
    "lightVoltage": 1.6
  },
  "timestamp": 1700640000.0
}
```

**Ví dụ:**
```bash
curl http://localhost:5000/api/sensors/light
```

---

### 10. **Dữ liệu cảm biến chuyển động (PIR)**

**GET** `/api/sensors/motion`

Lấy dữ liệu từ cảm biến chuyển động PIR.

**Response:**
```json
{
  "sensor": "pirSensor",
  "data": {
    "motion": "Detected",
    "state": 1
  },
  "timestamp": 1700640000.0
}
```

**Ví dụ:**
```bash
curl http://localhost:5000/api/sensors/motion
```

---

### 11. **Dữ liệu fulloption**

**GET** `/api/sensors/fulloption`

Lấy tất cả dữ liệu từ topic fulloption (chứa tất cả thông tin từ các sensors).

**Response:**
```json
{
  "sensor": "fulloption",
  "data": {
    "rainAnalog": 1024,
    "rainStatus": "Dry",
    "gasADC": 500,
    "gasVoltage": 0.4,
    "gasAlert": "Safe",
    "lightADC": 2000,
    "lightVoltage": 1.6,
    "pirState": "Motion",
    "door": "Closed",
    "curtain": "Open",
    "drying": "In",
    "temperature": 25.5,
    "humidity": 60.0
  },
  "timestamp": 1700640000.0
}
```

**Ví dụ:**
```bash
curl http://localhost:5000/api/sensors/fulloption
```

---

### 12. **Lấy dữ liệu theo tên sensor**

**GET** `/api/sensors/<sensor_name>`

Lấy dữ liệu của một sensor cụ thể theo tên.

**Parameters:**
- `sensor_name` (path): Tên của sensor (ví dụ: `rainSensor`, `mq2Sensor`, `dht22Sensor`)

**Response:**
```json
{
  "sensor": "rainSensor",
  "data": {
    "rainAnalog": 1024,
    "rainStatus": "Dry"
  },
  "timestamp": 1700640000.0
}
```

**Ví dụ:**
```bash
curl http://localhost:5000/api/sensors/rainSensor
curl http://localhost:5000/api/sensors/mq2Sensor
curl http://localhost:5000/api/sensors/dht22Sensor
```

**Lỗi (404):**
```json
{
  "error": "Không tìm thấy sensor: sensor_name"
}
```

---

### 13. **Điều khiển cửa**

**POST** `/api/door/control`

Gửi lệnh điều khiển cửa qua MQTT.

**Request Body:**
```json
{
  "command": "OPEN"
}
```
hoặc
```json
{
  "command": "CLOSE"
}
```

**Response (Success):**
```json
{
  "status": "success",
  "message": "Đã gửi lệnh OPEN"
}
```

**Response (Error - 400):**
```json
{
  "status": "error",
  "message": "Lệnh không hợp lệ. Chỉ chấp nhận OPEN hoặc CLOSE"
}
```

**Ví dụ:**
```bash
# Mở cửa
curl -X POST http://localhost:5000/api/door/control \
  -H "Content-Type: application/json" \
  -d '{"command": "OPEN"}'

# Đóng cửa
curl -X POST http://localhost:5000/api/door/control \
  -H "Content-Type: application/json" \
  -d '{"command": "CLOSE"}'
```

---

## 💻 Ví dụ sử dụng

### JavaScript (Fetch API)

```javascript
// Lấy tất cả dữ liệu
fetch('http://localhost:5000/api/data')
  .then(response => response.json())
  .then(data => console.log(data));

// Lấy dữ liệu cảm biến mưa
fetch('http://localhost:5000/api/sensors/rain')
  .then(response => response.json())
  .then(data => console.log(data));

// Điều khiển cửa
fetch('http://localhost:5000/api/door/control', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({ command: 'OPEN' })
})
  .then(response => response.json())
  .then(data => console.log(data));
```

### Python (requests)

```python
import requests

# Lấy tất cả dữ liệu
response = requests.get('http://localhost:5000/api/data')
data = response.json()
print(data)

# Lấy dữ liệu cảm biến mưa
response = requests.get('http://localhost:5000/api/sensors/rain')
data = response.json()
print(data)

# Điều khiển cửa
response = requests.post(
    'http://localhost:5000/api/door/control',
    json={'command': 'OPEN'}
)
result = response.json()
print(result)
```

### cURL

```bash
# Lấy tất cả dữ liệu
curl http://localhost:5000/api/data

# Lấy danh sách sensors
curl http://localhost:5000/api/sensors

# Kiểm tra trạng thái
curl http://localhost:5000/api/health

# Lấy dữ liệu cảm biến mưa
curl http://localhost:5000/api/sensors/rain

# Điều khiển cửa
curl -X POST http://localhost:5000/api/door/control \
  -H "Content-Type: application/json" \
  -d '{"command": "OPEN"}'
```

---

## ⚠️ Mã lỗi

| Mã | Mô tả |
|---|---|
| 200 | Thành công |
| 400 | Bad Request - Lệnh không hợp lệ |
| 404 | Not Found - Không tìm thấy sensor hoặc endpoint |
| 500 | Internal Server Error - Lỗi server |

---

## 📊 Cấu trúc dữ liệu

### rainSensor
```json
{
  "rainAnalog": 1024,
  "rainStatus": "Dry" | "Rain"
}
```

### mq2Sensor
```json
{
  "gasADC": 500,
  "gasVoltage": 0.4,
  "gasAlert": "Safe" | "Danger"
}
```

### dht22Sensor
```json
{
  "temperature": 25.5,
  "humidity": 60.0
}
```

### lightSensor
```json
{
  "lightADC": 2000,
  "lightVoltage": 1.6
}
```

### pirSensor
```json
{
  "motion": "Detected" | "None",
  "state": 1 | 0
}
```

### fulloption
```json
{
  "rainAnalog": 1024,
  "rainStatus": "Dry",
  "gasADC": 500,
  "gasVoltage": 0.4,
  "gasAlert": "Safe",
  "lightADC": 2000,
  "lightVoltage": 1.6,
  "pirState": "Motion" | "Idle",
  "door": "Open" | "Closed",
  "curtain": "Open" | "Closed",
  "drying": "Out" | "In",
  "temperature": 25.5,
  "humidity": 60.0
}
```

---

## 🔗 Các topics MQTT

API đang subscribe các topics sau:
- `fulloption` - Tất cả dữ liệu
- `rainSensor` - Cảm biến mưa
- `mq2Sensor` - Cảm biến khí gas
- `dht22Sensor` - Cảm biến nhiệt độ và độ ẩm
- `lightSensor` - Cảm biến ánh sáng
- `pirSensor` - Cảm biến chuyển động

---

## 📝 Ghi chú

- API tự động cập nhật dữ liệu khi nhận được messages từ MQTT
- Dữ liệu được lưu trong bộ nhớ và chỉ giữ giá trị mới nhất từ mỗi topic
- API hỗ trợ CORS, có thể gọi từ bất kỳ domain nào
- Tất cả timestamps được trả về dưới dạng Unix timestamp (seconds)

---

## 🆘 Hỗ trợ

Nếu gặp vấn đề:
1. Kiểm tra API có đang chạy: `curl http://localhost:5000/api/health`
2. Kiểm tra Kafka có đang chạy: `docker ps | grep kafka`
3. Kiểm tra MQTT connection trong log của script
4. Đảm bảo ESP32 đang gửi dữ liệu lên MQTT broker

---

**Phiên bản:** 1.0  
**Cập nhật:** 22/11/2025

