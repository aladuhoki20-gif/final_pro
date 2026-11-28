import 'package:flutter/material.dart';

import 'app_style.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: paperColor,
      appBar: AppBar(
        title: const Text('Help and About'),
        backgroundColor: inkColor,
        foregroundColor: paperColor,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          Card(
            color: cardColor,
            child: ListTile(
              title: Text('How do I add a debt?'),
              subtitle: Text(
                'Open the customer, press Add debt, enter the amount, then press Save.',
              ),
            ),
          ),
          Card(
            color: cardColor,
            child: ListTile(
              title: Text('How do I record a payment?'),
              subtitle: Text(
                'Open the customer, press Add payment, enter the amount, then press Save.',
              ),
            ),
          ),
          Card(
            color: cardColor,
            child: ListTile(
              title: Text('How do I add a new customer?'),
              subtitle: Text(
                'Go to the Customers tab, press Add customer and fill in the form.',
              ),
            ),
          ),
          Card(
            color: cardColor,
            child: ListTile(
              title: Text('Where is my data saved?'),
              subtitle: Text('On this phone only.'),
            ),
          ),
          SizedBox(height: 10),
          Card(
            color: inkColor,
            child: ListTile(
              title: Text(
                'Defteri Min',
                style: TextStyle(color: paperColor, fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'Your shop notebook · Version 1.0',
                style: TextStyle(color: softColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}