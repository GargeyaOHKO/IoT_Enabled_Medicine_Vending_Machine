import 'package:flutter/material.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttService {
  late MqttServerClient client;
  String topic = 'prescription/medicine';

  Future<void> connect() async {
    client = MqttServerClient('127.0.0.1', 'flutterClient');
    client.port = 1883;
    client.onConnected = onConnected;
    client.onDisconnected = onDisconnected;

    try {
      print("Connecting to MQTT client...");
      await client.connect();
    } catch (e) {
      print("Couldn't connect :(, $e");
    }
  }

  void onConnected() {
    print("Connected to MQTT broker.");
  }

  void onDisconnected() {
    print("Disconnected from MQTT broker.");
  }

  Future<void> sendJSONDataToESP32(String jsonData) async {
    final builder = MqttClientPayloadBuilder();
    builder.addString(jsonData);

    client.publishMessage(topic, MqttQos.atMostOnce, builder.payload!);
    print("Message Sent :)");
  }

  void disconnect() {
    client.disconnect();
    print('Disconnected from MQTT Broker');
  }
}

class MqttSenderPage extends StatefulWidget {
  final String jsonData;

  const MqttSenderPage({super.key, required this.jsonData});

  @override
  _MqttSenderPageState createState() => _MqttSenderPageState();
}

class _MqttSenderPageState extends State<MqttSenderPage> {
  late MqttService mqttService;

  @override
  void initState() {
    super.initState();
    mqttService = MqttService();
    mqttService.connect();  // Connect to MQTT broker
  }

  @override
  void dispose() {
    mqttService.disconnect();  // Disconnect when the page is disposed
    super.dispose();
  }

  // Send the received JSON data to ESP32 via MQTT
  void sendJsonToESP32() {
    mqttService.sendJSONDataToESP32(widget.jsonData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Send Data to ESP32")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Sending the following JSON to ESP32:"),
            const SizedBox(height: 10),
            Text(widget.jsonData), 
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: sendJsonToESP32,  
              child: const Text("Send to ESP32"),
            ),
          ],
        ),
      ),
    );
  }
}
