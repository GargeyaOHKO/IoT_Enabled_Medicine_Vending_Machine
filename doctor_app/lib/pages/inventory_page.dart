import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:doctor_app/providers/inventory_provider.dart';

class InventoryPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<InventoryProvider>().inventory;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Info', style: TextStyle(color: Colors.white),),
        backgroundColor: const Color.fromARGB(255, 74, 6, 86),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: inventory.entries.map((entry) {
          final isOutOfStock = entry.value == 0;

          return Card(
            color: isOutOfStock ? Colors.red[100] : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 4,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              title: Text(
                entry.key,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isOutOfStock ? Colors.red[900] : Colors.black87,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isOutOfStock ? Colors.red[300] : Colors.teal[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${entry.value}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isOutOfStock ? Colors.red[900] : Colors.teal[900],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(Icons.refresh, size: 22, color: Colors.blue),
                    tooltip: 'Reset to 7',
                    onPressed: () {
                      Provider.of<InventoryProvider>(context, listen: false)
                          .resetQuantity(entry.key);
                    },
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
