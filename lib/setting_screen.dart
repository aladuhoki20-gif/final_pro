import 'package:flutter/material.dart';

import 'app_style.dart';
import 'db_queries.dart';
import 'help_screen.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() {
    return _SettingScreenState();
  }
}

class _SettingScreenState extends State<SettingScreen> {
  final formKey = GlobalKey<FormState>();

  final shopNameController = TextEditingController();
  final ownerController = TextEditingController();
  final phoneController = TextEditingController();

  int shopId = 1;

  @override
  void initState() {
    super.initState();
    loadShop();
  }

  @override
  void dispose() {
    shopNameController.dispose();
    ownerController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  // Read the shop from the database and put it inside the text fields
  Future<void> loadShop() async {
    final shop = await getShop();

    shopId = shop['shop_id'];
    shopNameController.text = shop['shop_name'];
    ownerController.text = shop['owner_name'];
    phoneController.text = shop['phone'];
  }

  Future<void> saveShop() async {
    if (formKey.currentState!.validate()) {
      await updateShop(
        shopId,
        shopNameController.text,
        ownerController.text,
        phoneController.text,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Shop details updated')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Shop details',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: inkColor,
          ),
        ),
        const SizedBox(height: 14),

        Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                controller: shopNameController,
                decoration: const InputDecoration(
                  labelText: 'Shop name',
                  prefixIcon: Icon(Icons.store),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Shop name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: ownerController,
                decoration: const InputDecoration(
                  labelText: 'Owner name',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Owner name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Phone is required';
                  }
                  if (value.length < 10) {
                    return 'Enter at least 10 digits';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: inkColor,
                  foregroundColor: paperColor,
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: saveShop,
                child: const Text('Save'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Link to the Help and About screen
        Card(
          color: cardColor,
          child: ListTile(
            leading: const Icon(Icons.help, color: inkColor),
            title: const Text('Help and About'),
            trailing: IconButton(
              icon: const Icon(Icons.arrow_forward_ios),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HelpScreen(),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}