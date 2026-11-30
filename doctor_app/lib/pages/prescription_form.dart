import 'dart:collection';
import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:doctor_app/inventory_provider.dart';
import 'package:doctor_app/secrets.dart';

enum Gender { male, female }

class PrescriptionFormWidget extends StatefulWidget {
  const PrescriptionFormWidget({super.key});

  @override
  _PrescriptionFormWidgetState createState() => _PrescriptionFormWidgetState();
}

class _PrescriptionFormWidgetState extends State<PrescriptionFormWidget> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _doctorController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  List<Medicine> _medicines = [Medicine(name: '')];
  String userId = "";

  final List<String> _allMeds = [
    'Cetrizine',
    'Pan 40',
    'Pan D',
    'Sinarest',
    'Cyclo',
    'Gp 200',
    'Augmentin 625',
    'Flavocip 200',
    'Diclogen'
  ];
  List<String> _filteredOptions = [];

  final Map<String, int> prices = HashMap();

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _doctorController.dispose();
    _phoneController.dispose();
    setState(() {
      for (var med in _medicines) {
        med.controller.clear();
      }
      _medicines = [Medicine(name: '')];
    });
    super.dispose();
  }

  // Fisher Yates Method to generate a 4-digit OTP
  String generateOtp() {
    List<int> digits = List.generate(10, (index) => index);
    Random random = Random();
    for (int i = digits.length - 1; i > 0; i--) {
      int j = random.nextInt(i + 1);
      int temp = digits[i];
      digits[i] = digits[j];
      digits[j] = temp;
    }
    return digits.take(6).join();
  }

  int generateBill(List<Medicine> medicines) {
    prices['Cetrizine'] = 50;
    prices['Pan 40'] = 100;
    prices['Pan D'] = 150;
    prices['Sinarest'] = 100;
    prices['Cyclo'] = 75;
    prices['Gp 200'] = 200;
    prices['Augmentin 625'] = 125;
    prices['Flavocip 200'] = 200;
    prices['Diclogen'] = 160;

    int bill = 0;

    for(var med in medicines) {
      bill += prices[med.name] ?? 0;
    }

    return bill;
  }

  Future<void> sendJsonToEsp32(String jsonData) async {
    try {
      final response = await http.post(
        Uri.parse(esp32Url),
        headers: {
          'Content-Type': 'application/json',
          'Access-Control-Allow-Origin': '*',
        },
        body: jsonData,
      );

      dev.log("Response status: ${response.statusCode}");
      dev.log("Response body: ${response.body}");

      if (response.statusCode == 200) {
        print('JSON sent successfully to ESP32');
      } else {
        print('Failed to send JSON. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error sending JSON to ESP32: $e');
    }
  }


  Future<void> sendOtpViaTwilio(
      String name, String otp, String phoneNumber) async {
    const String accountSid = twilioAccountSid;
    const String authToken = twilioAuthToken;

    if (!phoneNumber.startsWith('+')) {
      phoneNumber = '+$phoneNumber';
    }

    final uri = Uri.parse(
        'https://api.twilio.com/2010-04-01/Accounts/$accountSid/Messages.json');
    final response = await http.post(
      uri,
      headers: {
        'Authorization':
            'Basic ${base64Encode(utf8.encode('$accountSid:$authToken'))}',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'From': twilioNumber,
        'To': phoneNumber,
        'Body': 'Hi $name, Your OTP is: $otp.',
      },
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      print('OTP sent successfully!');
    } else {
      print(
          'Failed to send OTP. Error: ${response.statusCode} - ${response.body}');
      throw Exception('Failed to send OTP');
    }
  }

  void _resetForm() {
    _nameController.clear();
    _ageController.clear();
    _doctorController.clear();
    _phoneController.clear();
    setState(() {
      for (var med in _medicines) {
        med.controller.clear();
      }
      _medicines = [Medicine(name: '')];
    });
  }

  @override
  void initState() {
    super.initState();
    _filteredOptions = List.from(_allMeds);
  }

  Gender? _gender = Gender.male;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Medify", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color.fromARGB(255, 74, 6, 86),
      ),
      body: Padding(padding: const EdgeInsets.all(2.0),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(12.0),
            children: [
              // TextFormField(
              //   controller: _nameController,
              //   decoration: const InputDecoration(labelText: 'Name'),
              //   validator: (value) {
              //     if (value == null || value.isEmpty) {
              //       return 'Please enter your name';
              //     }
              //     return null;
              //   },
              // ),
              const Text("Prescription Form", style: TextStyle(fontSize: 25, color: Colors.purple),),
              const SizedBox(height: 10,),
              _buildTextFormField(_nameController, 'Name'),
              const SizedBox(height: 10,),
              // TextFormField(
              //   controller: _ageController,
              //   decoration: const InputDecoration(labelText: 'Age'),
              //   keyboardType: TextInputType.number,
              //   validator: (value) {
              //     if (value == null || value.isEmpty) {
              //       return 'Please enter your age';
              //     }
              //     return null;
              //   },
              // ),
              _buildTextFormField(_ageController, 'Age', keyboardType: TextInputType.number),
              const SizedBox(height: 10,),

              // TextFormField(
              //   controller: _phoneController,
              //   decoration: const InputDecoration(labelText: 'Phone Number'),
              //   keyboardType: TextInputType.number,
              //   validator: (value) {
              //     if (value == null || value.isEmpty) {
              //       return 'Please enter your phone number';
              //     }
              //     if (!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(value)) {
              //       return 'Please enter a valid phone number';
              //     }
              //     return null;
              //   },
              // ),
              _buildTextFormField(
                _phoneController, 
                'Phone Number',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if(value == null || value.isEmpty) {
                    return 'Please enter your phone number';
                  } 
                  if(!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(value)) {
                    return 'Please enter a valid phone number!';
                  }
                  return null;
                }
              ),
              const SizedBox(height: 10,),
              Row(
                children: <Widget>[
                  // const Expanded(child: Text("Gender:      ")),
                  const Text("Gender", style: TextStyle(fontSize: 18.0),),
                  Expanded(
                    child: ListTile(
                      title: const Text('Male'),
                      leading: Radio<Gender>(
                        value: Gender.male,
                        groupValue: _gender,
                        onChanged: (Gender? value) {
                          setState(() {
                            _gender = value;
                          });
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListTile(
                      title: const Text('Female'),
                      leading: Radio<Gender>(
                        value: Gender.female,
                        groupValue: _gender,
                        onChanged: (Gender? value) {
                          setState(() {
                            _gender = value;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Medicines:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10,),
              Column(
                children: _medicines.asMap().entries.map((entry) {
                  int index = entry.key;
                  Medicine medicine = entry.value;
                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: medicine.controller,
                              focusNode: medicine.focusNode,
                              decoration: InputDecoration(
                                labelText: 'Medicine ${index + 1}',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  medicine.name = value;
                                  medicine.filteredOptions = _allMeds
                                      .where((option) => option
                                          .toLowerCase()
                                          .contains(value.toLowerCase()))
                                      .toList();
                                });
                              },
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.remove),
                            onPressed: _medicines.length > 1
                                ? () {
                                    setState(() {
                                      _medicines.removeAt(index);
                                    });
                                  }
                                : null,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (medicine.focusNode.hasFocus &&
                          _filteredOptions.isNotEmpty)
                        SizedBox(
                          height: 200,
                          child: ListView.builder(
                            itemCount: medicine.filteredOptions.length,
                            itemBuilder: (context, idx) {
                              return ListTile(
                                title: Text(medicine.filteredOptions[idx]),
                                onTap: () {
                                  setState(() {
                                    medicine.name = medicine.filteredOptions[idx];
                                    medicine.controller.text =
                                        medicine.name;
                                    medicine.focusNode.unfocus();
                                  });
                                },
                              );
                            },
                          ),
                        ),
                    ],
                  );
                }).toList(),
              ),
              if (_medicines.length < 9)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _medicines.add(Medicine(name: ''));
                      const SizedBox(height: 10,);
                    });
                  },
                  child: const Text('Add Medicine', style: TextStyle(color: Colors.blue),),
                ),
              const SizedBox(height: 10),
              // TextFormField(
              //   controller: _doctorController,
              //   decoration: const InputDecoration(labelText: 'Doctor'),
              //   validator: (value) {
              //     if (value == null || value.isEmpty) {
              //       return 'Please enter doctor\'s name';
              //     }
              //     return null;
              //   },
              // ),
              // _buildTextFormField(_doctorController, 'Doctor'),
              // const SizedBox(height: 10),


              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () async {
                  if (_formKey.currentState != null && _formKey.currentState!.validate()) {
                    String otp = generateOtp();
                    // String otp = "354921";
                    try {
                      await sendOtpViaTwilio(
                          _nameController.text, otp, _phoneController.text);


                      String gender = _gender == Gender.male ? 'male' : 'female';

                      int bill = generateBill(_medicines);

                      Map<String, dynamic> formData = {
                        'otp': otp,
                        'name': _nameController.text,
                        'phone': _phoneController.text,
                        'age': _ageController.text,
                        'gender': gender,
                        'medicines': _medicines.map((medicine) => medicine.toJson()).toList(),
                        'bill': bill,
                        'doctor': _doctorController.text,
                      };

                      // convert to JSON string
                      String jsonData = json.encode(formData);
                      print('Form data as JSON: $jsonData');

                      // Send the JSON data to the ESP32
                      await sendJsonToEsp32(jsonData);

                      // Show OTP dialog after sending the data
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: const Text('OTP Generated'),
                            content: Text('Your OTP is: $otp'),
                            actions: <Widget>[
                              TextButton(
                                child: const Text('OK'),
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                              ),
                            ],
                          );
                        },
                      );

                      Map<String, int> prescriptionMap = {};
                      for (var med in formData['medicines']) {
                        String name = med['name'];
                        prescriptionMap[name] = (prescriptionMap[name] ?? 0) + 1;
                      }

                      Provider.of<InventoryProvider>(context, listen: false).updateInventory(prescriptionMap);

                      _resetForm();
                    } catch (e) {
                      print('Error sending OTP: $e');
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Failed to send OTP')),
                      );
                    }
                  }
                },
                child: const Text('Submit'),
              ),
            ],
          ),
        ),
      ),
    );    
  }

  Widget _buildTextFormField(TextEditingController controller, String labelText, {TextInputType keyboardType = TextInputType.text, String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: labelText,
        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      keyboardType: keyboardType,
      validator: validator ?? (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter $labelText';
        }
        return null;
      },
    );
  }
}

class Medicine {
  String name;
  TextEditingController controller;
  FocusNode focusNode;
  List<String> filteredOptions;

  Medicine({required this.name})
      : controller = TextEditingController(text: name),
        focusNode = FocusNode(),
        filteredOptions = [];

  Map<String, dynamic> toJson() {
    return {
      'name': name,
    };
  }
}
