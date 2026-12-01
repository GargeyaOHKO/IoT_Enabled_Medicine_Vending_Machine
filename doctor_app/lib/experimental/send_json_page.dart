import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SendJsonPage extends StatelessWidget {
  final String esp32Ip = 'http://192.168.1.x'; // Replace with ESP32's IP address
  final String endpoint = '/upload';

  const SendJsonPage({super.key});

  Future<void> sendJsonFile() async {
    Map<String, dynamic> jsonData = {
      'name': 'Flutter App',
      'message': 'Hello from Flutter!',
    };

    try {
      final response = await http.post(
        Uri.parse('$esp32Ip$endpoint'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(jsonData),  
      );

      if (response.statusCode == 200) {
        print('Successfully sent JSON');
      } else {
        print('Failed to send JSON. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error sending JSON: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Send JSON to ESP32')),
      body: Center(
        child: ElevatedButton(
          onPressed: sendJsonFile,
          child: const Text('Send JSON to ESP32'),
        ),
      ),
    );
  }
}
