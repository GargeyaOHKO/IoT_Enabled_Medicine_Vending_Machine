import 'package:flutter/material.dart';
import 'package:doctor_app/database/database_helper.dart';

class PatientInfo extends StatefulWidget {
  const PatientInfo({super.key});

  @override
  _PatientInfoState createState() => _PatientInfoState();
}

class _PatientInfoState extends State<PatientInfo> {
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
