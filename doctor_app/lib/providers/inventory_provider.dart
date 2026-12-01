import 'package:flutter/material.dart';

class InventoryProvider with ChangeNotifier {
  Map<String, int> _inventory = {
    "Cetrizine": 7,
    "Pan 40": 7,
    "Pan D": 7,
    "Sinarest": 7,
    "Cyclo": 7,
    "Gp 200": 7,
    "Augmentin 625": 7,
    "Flavocip 200": 7,
    "Diclogen": 7
  };

  Map<String, int> get inventory => _inventory;

  void resetQuantity(String medicineName, [int defaultQty = 7]) {
    if (_inventory.containsKey(medicineName)) {
      _inventory[medicineName] = defaultQty;
      notifyListeners();
    }
  }


  void updateInventory(Map<String, int> prescribed) {
    prescribed.forEach((medicine, qty) {
      if (_inventory.containsKey(medicine)) {
        _inventory[medicine] = (_inventory[medicine]! - qty).clamp(0, double.infinity).toInt();
      }
    });
    notifyListeners();
  }
}
