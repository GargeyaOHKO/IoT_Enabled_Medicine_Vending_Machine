import 'package:flutter/material.dart';
import 'package:doctor_app/experimental/database_helper.dart';

class PatientHistoryPage extends StatefulWidget {
  const PatientHistoryPage({super.key});

  @override
  _PatientHistoryPageState createState() => _PatientHistoryPageState();
}

class _PatientHistoryPageState extends State<PatientHistoryPage> {
  DatabaseHelper dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> formDataList = [];

  @override
  void initState() {
    super.initState();
    _loadFormData();
  }

  void _loadFormData() async {
    List<Map<String, dynamic>> data = await dbHelper.getAllFormData();
    setState(() {
      formDataList = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Patient Info')),
      body: ListView.builder(
        itemCount: formDataList.length,
        itemBuilder: (context, index) {
          Map<String, dynamic> formData = formDataList[index]['json_data'];
          String datetime = formDataList[index]['date_time'];
          return ListTile(
            title: Text('Name: ${formData['name']}, Age: ${formData['age']}'),
            subtitle: Text('Date: $datetime'),
          );
        },
      ),
    );
  }
}
