import 'package:flutter/material.dart';

import 'app_style.dart';
import 'db_queries.dart';

// =====================================================
// Form 1: New customer
// =====================================================
class NewCustomerScreen extends StatefulWidget {
  const NewCustomerScreen({super.key});

  @override
  State<NewCustomerScreen> createState() {
    return _NewCustomerScreenState();
  }
}

class _NewCustomerScreenState extends State<NewCustomerScreen> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final notesController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> saveCustomer() async {
    // validate() runs every validator. If one fails, the error shows under the field.
    if (formKey.currentState!.validate()) {
      await addCustomer(
        nameController.text,
        phoneController.text,
        addressController.text,
        notesController.text,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Customer saved')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: paperColor,
      appBar: AppBar(
        title: const Text('New customer'),
        backgroundColor: inkColor,
        foregroundColor: paperColor,
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Full name',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Name is required';
                }
                if (value.length < 2) {
                  return 'Name is too short';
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
                if (int.tryParse(value) == null) {
                  return 'Use digits only';
                }
                if (value.length < 10) {
                  return 'Enter at least 10 digits';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: addressController,
              decoration: const InputDecoration(
                labelText: 'Address (optional)',
                prefixIcon: Icon(Icons.location_on),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                prefixIcon: Icon(Icons.note),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: inkColor,
                foregroundColor: paperColor,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: saveCustomer,
              child: const Text('Save customer'),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// Form 2: New debt OR new payment
// The values come from the previous screen through the constructor
// =====================================================
class NewDebtScreen extends StatefulWidget {
  final int customerId;
  final String type; // 'debt' or 'payment'
  final int balance; // what the customer owes now

  const NewDebtScreen({
    super.key,
    required this.customerId,
    required this.type,
    required this.balance,
  });

  @override
  State<NewDebtScreen> createState() {
    return _NewDebtScreenState();
  }
}

class _NewDebtScreenState extends State<NewDebtScreen> {
  final formKey = GlobalKey<FormState>();

  final amountController = TextEditingController();
  final daysController = TextEditingController(text: '15');
  final noteController = TextEditingController();

  @override
  void dispose() {
    amountController.dispose();
    daysController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Future<void> saveTransaction() async {
    if (formKey.currentState!.validate()) {
      int amount = int.parse(amountController.text);

      // A debt has a due date (today + number of days). A payment has none.
      String dueDate = '';
      if (widget.type == 'debt') {
        int days = int.parse(daysController.text);
        dueDate = DateTime.now()
            .add(Duration(days: days))
            .toString()
            .substring(0, 10);
      }

      await addTransaction(
        widget.customerId,
        widget.type,
        amount,
        todayText(),
        dueDate,
        noteController.text,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDebt = widget.type == 'debt';

    // The "days" field is only shown for a debt
    Widget daysField = const SizedBox();
    if (isDebt) {
      daysField = Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextFormField(
          controller: daysController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Due in how many days?',
            prefixIcon: Icon(Icons.calendar_today),
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Number of days is required';
            }
            if (int.tryParse(value) == null) {
              return 'Enter a valid number';
            }
            if (int.parse(value) < 0) {
              return 'Days cannot be negative';
            }
            return null;
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: paperColor,
      appBar: AppBar(
        title: Text(isDebt ? 'New debt' : 'New payment'),
        backgroundColor: inkColor,
        foregroundColor: paperColor,
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Date: ${todayText()}'),
            const SizedBox(height: 16),
            TextFormField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount (IQD)',
                prefixIcon: Icon(Icons.money),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Amount is required';
                }
                if (int.tryParse(value) == null) {
                  return 'Enter a valid number';
                }
                if (int.parse(value) <= 0) {
                  return 'Enter a number above 0';
                }
                if (!isDebt && int.parse(value) > widget.balance) {
                  return 'More than the balance (${widget.balance})';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            daysField,
            TextFormField(
              controller: noteController,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                prefixIcon: Icon(Icons.note),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: inkColor,
                foregroundColor: paperColor,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: saveTransaction,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}