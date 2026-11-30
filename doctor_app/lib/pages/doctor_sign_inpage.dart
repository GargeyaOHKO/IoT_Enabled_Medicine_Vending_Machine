import 'dart:convert';
import 'package:doctor_app/pages/prescription_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:doctor_app/Utils/loading_screen.dart';

class DoctorSignInpage extends StatefulWidget {
  const DoctorSignInpage({super.key});

  @override
  _DoctorSignInPageState createState() => _DoctorSignInPageState();
}

class _DoctorSignInPageState extends State<DoctorSignInpage> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _regno = '';
  List<Map<String, dynamic>> _doctors = [];

  @override
  void initState() {
    super.initState();
    _loadDoctorData();
  }

  void loading(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LoadingScreen(),
      ),
    );

    Future.delayed(Duration(seconds: 3), () {
      if (context.mounted) {
      Navigator.of(context).pop();
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const PrescriptionFormWidget()),
      );
    }
    });
  }


  Future<void> _loadDoctorData() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/ipd.json');
      
      if (jsonString.isEmpty) {
        print("Error: JSON file is empty.");
        return;
      }

      final List<dynamic> jsonList = json.decode(jsonString);

      if (jsonList.isEmpty) {
        print("Error: Parsed JSON is empty.");
        return;
      }

      setState(() {
        _doctors = jsonList.cast<Map<String, dynamic>>();
      });

      print("Loaded doctors: $_doctors");
    } catch (e) {
      print("Error loading JSON: $e");
    }
  }

  void _authenticateDoctor() {
    final match = _doctors.any((doctor) =>
        doctor['name'].toString().trim().toLowerCase() == _name.trim().toLowerCase() &&
        doctor['regno'].toString() == _regno.trim());

    if (match) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => LoadingScreen()),
      );
    } else {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Error'),
          content: const Text('Doctor not found. Please check your details.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
          ],
        ),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Doctor Authentication')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Doctor Name'),
                onChanged: (value) => _name = value,
                validator: (value) => value!.isEmpty ? 'Enter name' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Registration Number'),
                keyboardType: TextInputType.number,
                onChanged: (value) => _regno = value,
                validator: (value) => value!.isEmpty ? 'Enter reg. number' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: () {
                if(_formKey.currentState!.validate()) {
                  _authenticateDoctor();
                }
              }, 
              child: const Text('Authenticate'),
              )
            ],
          ),
        ),
      ),
    );
  }  
}
