import ssl
import json
import time
import threading
import os
from kafka import KafkaProducer
from kafka.errors import KafkaError
import paho.mqtt.client as mqtt
from queue import Queue
from flask import Flask, jsonify, request, send_from_directory
from flask_cors import CORS
# ---------------- Kafka ----------------
KAFKA_BROKER = 'localhost:9094'
KAFKA_RETRIES = 5
KAFKA_FLUSH_INTERVAL = 1

def create_kafka_producer():
    for i in range(KAFKA_RETRIES):
        try:
            producer = KafkaProducer(
                bootstrap_servers=KAFKA_BROKER,
                value_serializer=lambda v: json.dumps(v).encode('utf-8'),
                retries=5,
                linger_ms=50,
                batch_size=16384,
                acks=1
            )
            print(f"[OK] Connected to Kafka at {KAFKA_BROKER}")
            return producer
        except KafkaError as e:
            print(f"[ERROR] Kafka connection failed, retry {i+1}/{KAFKA_RETRIES}... Error: {e}")
            time.sleep(5)
        except Exception as e:
            print(f"[ERROR] Kafka connection failed, retry {i+1}/{KAFKA_RETRIES}... Error: {e}")
            time.sleep(5)
    print("[WARNING] Khong the ket noi Kafka. API van chay nhung khong gui du lieu vao Kafka.")
    return None

producer = create_kafka_producer()

# ---------------- Queue cho MQTT → Kafka ----------------
queue = Queue()

def kafka_sender():
    while True:
        topic, payload = queue.get()
        try:
            if producer is not None:
                producer.send(topic, payload)
        except KafkaError as e:
            print(f"[ERROR] Kafka send error: {e}")
        except Exception as e:
            print(f"[ERROR] Kafka send error: {e}")
        queue.task_done()

threading.Thread(target=kafka_sender, daemon=True).start()

def kafka_flush_loop():
    while True:
        time.sleep(KAFKA_FLUSH_INTERVAL)
        if producer is not None:
            try:
                producer.flush()
            except Exception as e:
                print(f"[ERROR] Kafka flush error: {e}")

threading.Thread(target=kafka_flush_loop, daemon=True).start()

# ---------------- MQTT -----------------
MQTT_BROKER = "e03df423236e44ddb9a9984b6d8d64d0.s1.eu.hivemq.cloud"
MQTT_PORT = 8883
MQTT_USER = "MinhTri"
MQTT_PASS = "21032003@LvT"
MQTT_TOPICS = ["fulloption", "rainSensor", "mq2Sensor", "dht22Sensor", "lightSensor", "pirSensor"]

# Biến lưu dữ liệu mới nhất từ từng topic
latest_data = {}

def on_connect(client, userdata, flags, rc):
    if rc == 0:
        print(f"[OK] Connected to MQTT Broker {MQTT_BROKER}:{MQTT_PORT}")
        for topic in MQTT_TOPICS:
            client.subscribe(topic)
            print(f"Subscribed to topic: {topic}")
    else:
        print(f"[ERROR] MQTT connection failed with code {rc}")

def on_message(client, userdata, msg):
    try:
        payload_str = msg.payload.decode()
        payload_json = json.loads(payload_str)
        print(f"[RECEIVED] MQTT {msg.topic}: {payload_json}")
        latest_data[msg.topic] = payload_json  # Lưu dữ liệu mới nhất
        queue.put((msg.topic, payload_json))
    except json.JSONDecodeError:
        print(f"[ERROR] Failed to decode JSON from MQTT topic {msg.topic}")

mqtt_client = mqtt.Client()
mqtt_client.username_pw_set(MQTT_USER, MQTT_PASS)
mqtt_client.tls_set(cert_reqs=ssl.CERT_NONE)
mqtt_client.on_connect = on_connect
mqtt_client.on_message = on_message

threading.Thread(target=lambda: mqtt_client.connect(MQTT_BROKER, MQTT_PORT) or mqtt_client.loop_forever(), daemon=True).start()

# ---------------- Flask API ----------------
app = Flask(__name__)
CORS(app)  # Cho phép truy cập từ web.html

# Route chính - serve dashboard.html
@app.route('/', methods=['GET'])
def index():
    try:
        return send_from_directory(os.path.dirname(os.path.abspath(__file__)), 'dashboard.html')
    except Exception as e:
        return f"""
        <html>
        <head><title>MQTT to Kafka API</title></head>
        <body style="font-family: Arial; padding: 40px;">
            <h1>MQTT to Kafka API</h1>
            <p>API đang chạy thành công!</p>
            <h2>Các trang web:</h2>
            <ul>
                <li><a href="/dashboard.html">Dashboard</a> - Trang thống kê</li>
                <li><a href="/control.html">Control</a> - Trang điều khiển</li>
                <li><a href="/devices.html">Devices</a> - Trang quản lý thiết bị</li>
            </ul>
            <h2>Các API Endpoints:</h2>
            <ul>
                <li><a href="/api/data">GET /api/data</a> - Lấy tất cả dữ liệu</li>
                <li><a href="/api/sensors">GET /api/sensors</a> - Danh sách sensors</li>
                <li><a href="/api/health">GET /api/health</a> - Kiểm tra trạng thái</li>
                <li><a href="/api">GET /api</a> - Thông tin về API</li>
            </ul>
        </body>
        </html>
        """, 200

# Routes để serve các trang HTML
@app.route('/dashboard.html', methods=['GET'])
def dashboard():
    return send_from_directory(os.path.dirname(os.path.abspath(__file__)), 'dashboard.html')

@app.route('/control.html', methods=['GET'])
def control():
    return send_from_directory(os.path.dirname(os.path.abspath(__file__)), 'control.html')

@app.route('/devices.html', methods=['GET'])
def devices():
    return send_from_directory(os.path.dirname(os.path.abspath(__file__)), 'devices.html')

@app.route('/mobile', methods=['GET'])
@app.route('/mobile-app.html', methods=['GET'])
def mobile_app():
    return send_from_directory(os.path.dirname(os.path.abspath(__file__)), 'mobile-app.html')

# API endpoint tổng hợp - lấy tất cả dữ liệu
@app.route('/api/data', methods=['GET'])
def api_data():
    return jsonify(latest_data)

# API endpoint - lấy danh sách các sensors có sẵn
@app.route('/api/sensors', methods=['GET'])
def list_sensors():
    return jsonify({
        'available_sensors': list(latest_data.keys()),
        'count': len(latest_data),
        'timestamp': time.time()
    })

# API endpoint - lấy dữ liệu cảm biến mưa
@app.route('/api/sensors/rain', methods=['GET'])
def get_rain_sensor():
    if 'rainSensor' in latest_data:
        return jsonify({
            'sensor': 'rainSensor',
            'data': latest_data['rainSensor'],
            'timestamp': time.time()
        })
    return jsonify({'error': 'Không có dữ liệu cảm biến mưa'}), 404

# API endpoint - lấy dữ liệu cảm biến khí gas (MQ2)
@app.route('/api/sensors/gas', methods=['GET'])
def get_gas_sensor():
    if 'mq2Sensor' in latest_data:
        return jsonify({
            'sensor': 'mq2Sensor',
            'data': latest_data['mq2Sensor'],
            'timestamp': time.time()
        })
    return jsonify({'error': 'Không có dữ liệu cảm biến khí gas'}), 404

# API endpoint - lấy dữ liệu nhiệt độ và độ ẩm (DHT22)
@app.route('/api/sensors/temperature', methods=['GET'])
def get_temperature_sensor():
    if 'dht22Sensor' in latest_data:
        return jsonify({
            'sensor': 'dht22Sensor',
            'data': latest_data['dht22Sensor'],
            'timestamp': time.time()
        })
    return jsonify({'error': 'Không có dữ liệu cảm biến nhiệt độ'}), 404

# API endpoint - lấy dữ liệu cảm biến ánh sáng
@app.route('/api/sensors/light', methods=['GET'])
def get_light_sensor():
    if 'lightSensor' in latest_data:
        return jsonify({
            'sensor': 'lightSensor',
            'data': latest_data['lightSensor'],
            'timestamp': time.time()
        })
    return jsonify({'error': 'Không có dữ liệu cảm biến ánh sáng'}), 404

# API endpoint - lấy dữ liệu cảm biến chuyển động (PIR)
@app.route('/api/sensors/motion', methods=['GET'])
def get_motion_sensor():
    if 'pirSensor' in latest_data:
        return jsonify({
            'sensor': 'pirSensor',
            'data': latest_data['pirSensor'],
            'timestamp': time.time()
        })
    return jsonify({'error': 'Không có dữ liệu cảm biến chuyển động'}), 404

# API endpoint - lấy tất cả dữ liệu từ fulloption
@app.route('/api/sensors/fulloption', methods=['GET'])
def get_fulloption():
    if 'fulloption' in latest_data:
        return jsonify({
            'sensor': 'fulloption',
            'data': latest_data['fulloption'],
            'timestamp': time.time()
        })
    return jsonify({'error': 'Không có dữ liệu fulloption'}), 404

# API endpoint - lấy dữ liệu theo tên sensor
@app.route('/api/sensors/<sensor_name>', methods=['GET'])
def get_sensor_by_name(sensor_name):
    if sensor_name in latest_data:
        return jsonify({
            'sensor': sensor_name,
            'data': latest_data[sensor_name],
            'timestamp': time.time()
        })
    return jsonify({'error': f'Không tìm thấy sensor: {sensor_name}'}), 404

# API endpoint - điều khiển cửa
@app.route('/api/door/control', methods=['POST'])
def door_control():
    try:
        data = request.get_json()
        command = data.get('command', '').upper()
        
        if command in ['OPEN', 'CLOSE']:
            mqtt_client.publish('door/cmd', command)
            print(f"[SENT] Gui lenh cua: {command}")
            return jsonify({'status': 'success', 'message': f'Đã gửi lệnh {command}'})
        else:
            return jsonify({'status': 'error', 'message': 'Lệnh không hợp lệ. Chỉ chấp nhận OPEN hoặc CLOSE'}), 400
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500

# ==================== DEVICE CONTROL ENDPOINTS ====================
# Điều khiển rèm cửa
@app.route('/api/device/curtain/<action>', methods=['POST'])
def control_curtain(action):
    try:
        if action not in ['open', 'close', 'stop']:
            return jsonify({'status': 'error', 'message': 'Action không hợp lệ'}), 400
        
        command = action.upper()
        mqtt_client.publish('curtain/cmd', command)
        print(f"[SENT] Gui lenh rem cua: {command}")
        return jsonify({'status': 'success', 'message': f'Đã gửi lệnh {command} cho rèm cửa'})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500

# Điều khiển phơi đồ
@app.route('/api/device/hanger/<action>', methods=['POST'])
def control_hanger(action):
    try:
        if action not in ['out', 'in']:
            return jsonify({'status': 'error', 'message': 'Action không hợp lệ'}), 400
        
        command = action.upper()
        mqtt_client.publish('hanger/cmd', command)
        print(f"[SENT] Gui lenh phoi do: {command}")
        return jsonify({'status': 'success', 'message': f'Đã gửi lệnh {command} cho phơi đồ'})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500

# Điều khiển Relay
@app.route('/api/device/relay/<int:relay_num>', methods=['POST'])
def control_relay(relay_num):
    try:
        data = request.get_json()
        state = data.get('state', False)
        
        if relay_num not in [1, 2]:
            return jsonify({'status': 'error', 'message': 'Relay number phải là 1 hoặc 2'}), 400
        
        command = f"RELAY{relay_num}:{'ON' if state else 'OFF'}"
        mqtt_client.publish(f'relay/{relay_num}/cmd', command)
        print(f"[SENT] Gui lenh relay {relay_num}: {command}")
        return jsonify({'status': 'success', 'message': f'Relay {relay_num} đã được {"bật" if state else "tắt"}'})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500

# Điều khiển LED
@app.route('/api/device/led/<int:led_num>', methods=['POST'])
def control_led(led_num):
    try:
        data = request.get_json()
        state = data.get('state', False)
        
        if led_num not in [1, 2]:
            return jsonify({'status': 'error', 'message': 'LED number phải là 1 hoặc 2'}), 400
        
        command = f"LED{led_num}:{'ON' if state else 'OFF'}"
        mqtt_client.publish(f'led/{led_num}/cmd', command)
        print(f"[SENT] Gui lenh LED {led_num}: {command}")
        return jsonify({'status': 'success', 'message': f'LED {led_num} đã được {"bật" if state else "tắt"}'})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500

# Điều khiển Buzzer
@app.route('/api/device/buzzer', methods=['POST'])
def control_buzzer():
    try:
        data = request.get_json()
        state = data.get('state', False)
        
        command = 'ON' if state else 'OFF'
        mqtt_client.publish('buzzer/cmd', command)
        print(f"[SENT] Gui lenh buzzer: {command}")
        return jsonify({'status': 'success', 'message': f'Buzzer đã được {"bật" if state else "tắt"}'})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500

# ==================== USER MANAGEMENT ENDPOINTS ====================
# Lưu trữ users trong memory (có thể thay bằng database sau)
users_storage = []
user_id_counter = 1

# Tạo tài khoản mặc định để dễ dàng test
default_user = {
    'id': 1,
    'username': 'admin',
    'password': 'admin123',
    'email': 'admin@iot.local',
    'preferences': {
        'theme': 'light',
        'favoriteSensors': [],
        'notifications': True,
        'language': 'vi'
    },
    'createdAt': time.time()
}
users_storage.append(default_user)
user_id_counter = 2
print(f"[INFO] Tai khoan mac dinh da duoc tao: username='admin', password='admin123'")

# ==================== DEVICE MANAGEMENT ENDPOINTS ====================
# Lưu trữ thiết bị trong memory (có thể thay bằng database sau)
devices_storage = []
device_id_counter = 1

@app.route('/api/devices', methods=['GET'])
def get_devices():
    # Cập nhật trạng thái online/offline dựa trên latest_data
    for device in devices_storage:
        if device['topic'] in latest_data:
            device['status'] = 'online'
            device['lastActive'] = time.time()
        else:
            device['status'] = 'offline'
    
    return jsonify({
        'devices': devices_storage,
        'count': len(devices_storage)
    })

@app.route('/api/devices/add', methods=['POST'])
def add_device():
    try:
        global device_id_counter
        data = request.get_json()
        
        new_device = {
            'id': device_id_counter,
            'name': data.get('name', ''),
            'topic': data.get('topic', ''),
            'type': data.get('type', 'other'),
            'status': 'offline',
            'lastActive': None
        }
        
        devices_storage.append(new_device)
        device_id_counter += 1
        
        print(f"[INFO] Them thiet bi moi: {new_device}")
        return jsonify({'status': 'success', 'device': new_device}), 201
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500

@app.route('/api/devices/update/<int:device_id>', methods=['PUT'])
def update_device(device_id):
    try:
        data = request.get_json()
        device = next((d for d in devices_storage if d['id'] == device_id), None)
        
        if not device:
            return jsonify({'status': 'error', 'message': 'Không tìm thấy thiết bị'}), 404
        
        device['name'] = data.get('name', device['name'])
        device['topic'] = data.get('topic', device['topic'])
        device['type'] = data.get('type', device['type'])
        
        print(f"[INFO] Cap nhat thiet bi: {device}")
        return jsonify({'status': 'success', 'device': device})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500

@app.route('/api/devices/delete/<int:device_id>', methods=['DELETE'])
def delete_device(device_id):
    try:
        global devices_storage
        device = next((d for d in devices_storage if d['id'] == device_id), None)
        
        if not device:
            return jsonify({'status': 'error', 'message': 'Không tìm thấy thiết bị'}), 404
        
        devices_storage = [d for d in devices_storage if d['id'] != device_id]
        print(f"[INFO] Xoa thiet bi: {device_id}")
        return jsonify({'status': 'success', 'message': 'Đã xóa thiết bị'})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500

# ==================== USER AUTHENTICATION & PERSONALIZATION ====================
# Đăng ký user mới
@app.route('/api/users/register', methods=['POST'])
def register_user():
    try:
        global user_id_counter
        data = request.get_json()
        
        username = data.get('username', '').strip()
        password = data.get('password', '').strip()
        email = data.get('email', '').strip()
        
        if not username or not password:
            return jsonify({'status': 'error', 'message': 'Username và password là bắt buộc'}), 400
        
        # Kiểm tra username đã tồn tại chưa
        if any(u['username'] == username for u in users_storage):
            return jsonify({'status': 'error', 'message': 'Username đã tồn tại'}), 400
        
        new_user = {
            'id': user_id_counter,
            'username': username,
            'password': password,  # Trong production nên hash password
            'email': email,
            'preferences': {
                'theme': 'light',
                'favoriteSensors': [],
                'notifications': True,
                'language': 'vi'
            },
            'createdAt': time.time()
        }
        
        users_storage.append(new_user)
        user_id_counter += 1
        
        print(f"[INFO] Dang ky user moi: {username}")
        return jsonify({
            'status': 'success',
            'user': {
                'id': new_user['id'],
                'username': new_user['username'],
                'email': new_user['email'],
                'preferences': new_user['preferences']
            }
        }), 201
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500

# Đăng nhập
@app.route('/api/users/login', methods=['POST'])
def login_user():
    try:
        data = request.get_json()
        username = data.get('username', '').strip()
        password = data.get('password', '').strip()
        
        if not username or not password:
            return jsonify({'status': 'error', 'message': 'Username và password là bắt buộc'}), 400
        
        user = next((u for u in users_storage if u['username'] == username and u['password'] == password), None)
        
        if not user:
            return jsonify({'status': 'error', 'message': 'Username hoặc password không đúng'}), 401
        
        print(f"[INFO] User dang nhap: {username}")
        return jsonify({
            'status': 'success',
            'user': {
                'id': user['id'],
                'username': user['username'],
                'email': user['email'],
                'preferences': user['preferences']
            }
        })
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500

# Lấy thông tin user
@app.route('/api/users/<int:user_id>', methods=['GET'])
def get_user(user_id):
    try:
        user = next((u for u in users_storage if u['id'] == user_id), None)
        
        if not user:
            return jsonify({'status': 'error', 'message': 'Không tìm thấy user'}), 404
        
        return jsonify({
            'status': 'success',
            'user': {
                'id': user['id'],
                'username': user['username'],
                'email': user['email'],
                'preferences': user['preferences']
            }
        })
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500

# Cập nhật preferences của user
@app.route('/api/users/<int:user_id>/preferences', methods=['PUT'])
def update_user_preferences(user_id):
    try:
        data = request.get_json()
        user = next((u for u in users_storage if u['id'] == user_id), None)
        
        if not user:
            return jsonify({'status': 'error', 'message': 'Không tìm thấy user'}), 404
        
        # Cập nhật preferences
        if 'theme' in data:
            user['preferences']['theme'] = data['theme']
        if 'favoriteSensors' in data:
            user['preferences']['favoriteSensors'] = data['favoriteSensors']
        if 'notifications' in data:
            user['preferences']['notifications'] = data['notifications']
        if 'language' in data:
            user['preferences']['language'] = data['language']
        
        print(f"[INFO] Cap nhat preferences cho user {user_id}")
        return jsonify({
            'status': 'success',
            'preferences': user['preferences']
        })
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500

# Lấy dữ liệu sensors theo preferences của user (chỉ favorite sensors)
@app.route('/api/users/<int:user_id>/sensors', methods=['GET'])
def get_user_sensors(user_id):
    try:
        user = next((u for u in users_storage if u['id'] == user_id), None)
        
        if not user:
            return jsonify({'status': 'error', 'message': 'Không tìm thấy user'}), 404
        
        favorite_sensors = user['preferences'].get('favoriteSensors', [])
        
        if not favorite_sensors:
            # Nếu không có favorite sensors, trả về tất cả
            return jsonify(latest_data)
        
        # Chỉ trả về favorite sensors
        filtered_data = {sensor: latest_data[sensor] for sensor in favorite_sensors if sensor in latest_data}
        
        return jsonify(filtered_data)
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500

# API endpoint - health check
@app.route('/api/health', methods=['GET'])
def health_check():
    return jsonify({
        'status': 'ok',
        'mqtt_connected': mqtt_client.is_connected(),
        'sensors_count': len(latest_data),
        'timestamp': time.time()
    })

# Route hiển thị danh sách API endpoints
@app.route('/api', methods=['GET'])
def api_info():
    return jsonify({
        'message': 'MQTT to Kafka API',
        'endpoints': {
            'GET /api/data': 'Lấy tất cả dữ liệu từ sensors',
            'GET /api/sensors': 'Danh sách các sensors có sẵn',
            'GET /api/sensors/rain': 'Dữ liệu cảm biến mưa',
            'GET /api/sensors/gas': 'Dữ liệu cảm biến khí gas',
            'GET /api/sensors/temperature': 'Dữ liệu nhiệt độ và độ ẩm',
            'GET /api/sensors/light': 'Dữ liệu cảm biến ánh sáng',
            'GET /api/sensors/motion': 'Dữ liệu cảm biến chuyển động',
            'GET /api/sensors/fulloption': 'Tất cả dữ liệu từ fulloption',
            'GET /api/sensors/<sensor_name>': 'Lấy dữ liệu theo tên sensor',
            'GET /api/health': 'Kiểm tra trạng thái API',
            'POST /api/door/control': 'Điều khiển cửa (body: {"command": "OPEN" hoặc "CLOSE"})'
        },
        'status': 'running',
        'mqtt_connected': mqtt_client.is_connected(),
        'sensors_count': len(latest_data)
    })

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)