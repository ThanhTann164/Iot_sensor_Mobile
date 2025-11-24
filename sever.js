const express = require('express');
const { Kafka } = require('kafkajs');

const app = express();
const PORT = 3000;

// Kafka config
const kafka = new Kafka({
  clientId: 'web-api',
  brokers: ['192.168.56.1:9094'],
});

const consumer = kafka.consumer({ groupId: 'web-group' });

async function startKafka() {
  await consumer.connect();
  await consumer.subscribe({ topics: ['fulloption', 'rainSensor', 'mq2Sensor', 'dht22Sensor'], fromBeginning: false });
}

let latestMessages = {};

consumer.run({
  eachMessage: async ({ topic, message }) => {
    latestMessages[topic] = message.value.toString();
  },
});

startKafka().catch(console.error);

// API endpoint để lấy dữ liệu mới nhất từ các topic
app.get('/api/data', (req, res) => {
  res.json(latestMessages);
});

app.listen(PORT, () => {
  console.log(`API server running at http://localhost:${PORT}`);
});