import 'package:flutter/material.dart';
import 'inventory_info.dart'; 
import 'doctor_sign_inpage.dart';   

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Medify", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color.fromARGB(255, 74, 6, 86),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              child: const Text("Doctor Authentication"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DoctorSignInpage()),
                );
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              child: const Text("Inventory Info"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => InventoryInfo()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
