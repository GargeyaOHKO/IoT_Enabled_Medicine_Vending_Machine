import 'package:flutter/material.dart';

class DropdownSearchTextfield extends StatefulWidget {
  const DropdownSearchTextfield({super.key});

  @override
  _DropdownSearchTextfieldState createState() =>
      _DropdownSearchTextfieldState();
}

class _DropdownSearchTextfieldState extends State<DropdownSearchTextfield> {
  final TextEditingController _medController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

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
  bool _showDropdown = false;

  @override
  void initState() {
    super.initState();
    _filteredOptions = List.from(_allMeds);

    _medController.addListener(() {
      setState(() {
        _filteredOptions = _allMeds
            .where((option) => option
                .toLowerCase()
                .contains(_medController.text.toLowerCase()))
            .toList();
      });
    });

    _focusNode.addListener(() {
      setState(() {
        _showDropdown = _focusNode.hasFocus;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _medController,
              focusNode: _focusNode,
              decoration: InputDecoration(
                labelText: '',
                suffixIcon:
                    _showDropdown ? const Icon(Icons.arrow_drop_down) : null,
              ),
            ),
            if (_showDropdown && _filteredOptions.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 5),
                padding: const EdgeInsets.symmetric(vertical: 5),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(5),
                  color: Colors.white,
                ),
                child: ListView.builder(itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(_filteredOptions[index]),
                    onTap: () {
                      setState(() {
                        _medController.text = _filteredOptions[index];
                        _showDropdown = false;
                      });
                    },
                  );
                }),
              )
          ],
        ),
      ),
    );
  }
}
