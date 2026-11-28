import 'package:flutter/material.dart';

import 'app_style.dart';
import 'db_queries.dart';
import 'forms_screen.dart';

// =====================================================
// Screen: list of customers (with search)
// =====================================================
class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() {
    return _CustomersScreenState();
  }
}

class _CustomersScreenState extends State<CustomersScreen> {
  List<Map<String, dynamic>> customers = [];
  String searchText = '';

  @override
  void initState() {
    super.initState();
    loadCustomers();
  }

  Future<void> loadCustomers() async {
    final data = await getCustomersWithBalance();

    setState(() {
      customers = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    // One card for every customer that matches the search text
    List<Widget> cards = [];

    for (var c in customers) {
      String name = c['name'];
      int balance = c['balance'];

      if (!name.toLowerCase().contains(searchText.toLowerCase())) {
        continue;
      }

      String status = 'Owes';
      Color statusColor = mutedColor;
      if (balance <= 0) {
        status = 'Settled';
        statusColor = greenColor;
      } else if (c['overdue'] == true) {
        status = 'Overdue';
        statusColor = redColor;
      }

      cards.add(
        Card(
          color: cardColor,
          child: ListTile(
            leading: const Icon(Icons.person, color: inkColor),
            title: Text(name),
            subtitle: Text(
              '$status · $balance IQD',
              style: TextStyle(color: statusColor),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.arrow_forward_ios),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CustomerDetailScreen(
                      customerId: c['customer_id'],
                      name: name,
                      phone: c['phone'],
                    ),
                  ),
                );
                loadCustomers();
              },
            ),
          ),
        ),
      );
    }

    if (cards.isEmpty) {
      cards.add(const Text('No customers found.'));
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Button: add a new customer
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: redColor,
            foregroundColor: cardColor,
            minimumSize: const Size(double.infinity, 50),
          ),
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const NewCustomerScreen(),
              ),
            );
            loadCustomers();
          },
          child: const Text('+ Add customer'),
        ),
        const SizedBox(height: 14),

        // Search field
        TextField(
          onChanged: (value) {
            setState(() {
              searchText = value;
            });
          },
          decoration: const InputDecoration(
            labelText: 'Search by name',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),

        Column(children: cards),
      ],
    );
  }
}

// =====================================================
// Screen: one customer (balance + history)
// The data comes from the previous screen through the constructor
// =====================================================
class CustomerDetailScreen extends StatefulWidget {
  final int customerId;
  final String name;
  final String phone;

  const CustomerDetailScreen({
    super.key,
    required this.customerId,
    required this.name,
    required this.phone,
  });

  @override
  State<CustomerDetailScreen> createState() {
    return _CustomerDetailScreenState();
  }
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  List<Map<String, dynamic>> transactions = [];
  int balance = 0;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final data = await getTransactions(widget.customerId);

    setState(() {
      transactions = data;
      balance = calculateBalance(data);
    });
  }

  // Open the form for a debt or a payment, then reload the history
  Future<void> openForm(String type) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NewDebtScreen(
          customerId: widget.customerId,
          type: type,
          balance: balance,
        ),
      ),
    );
    loadData();
  }

  @override
  Widget build(BuildContext context) {
    // One card for every debt or payment
    List<Widget> history = [];

    for (var t in transactions) {
      bool isDebt = t['type'] == 'debt';

      String title = t['note'];
      if (title == '') {
        title = isDebt ? 'Debt' : 'Payment';
      }

      String subtitle = 'Date: ${t['date']}';
      if (isDebt) {
        subtitle = '$subtitle · Due: ${t['due_date']}';
      }

      history.add(
        Card(
          color: cardColor,
          child: ListTile(
            leading: Icon(
              isDebt ? Icons.add_circle : Icons.remove_circle,
              color: isDebt ? redColor : greenColor,
            ),
            title: Text(title),
            subtitle: Text(subtitle),
            trailing: Text(
              '${isDebt ? '+' : '-'}${t['amount']}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDebt ? redColor : greenColor,
              ),
            ),
          ),
        ),
      );
    }

    if (history.isEmpty) {
      history.add(const Text('No records yet.'));
    }

    return Scaffold(
      backgroundColor: paperColor,
      appBar: AppBar(
        title: Text(widget.name),
        backgroundColor: inkColor,
        foregroundColor: paperColor,
        actions: [
          // Delete this customer and go back
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              await deleteCustomer(widget.customerId);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(child: Text(widget.phone)),
          const SizedBox(height: 16),

          // Balance card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Text('Balance owed'),
                Text(
                  '$balance IQD',
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: inkColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Two buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: redColor,
                  foregroundColor: cardColor,
                ),
                onPressed: () {
                  openForm('debt');
                },
                child: const Text('Add debt'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: inkColor,
                  foregroundColor: cardColor,
                ),
                onPressed: () {
                  openForm('payment');
                },
                child: const Text('Add payment'),
              ),
            ],
          ),
          const SizedBox(height: 20),

          const Text(
            'History',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: inkColor,
            ),
          ),
          const SizedBox(height: 10),
          Column(children: history),
        ],
      ),
    );
  }
}