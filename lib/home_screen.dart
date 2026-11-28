import 'package:flutter/material.dart';

import 'app_style.dart';
import 'customers_screen.dart';
import 'db_queries.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() {
    return _HomeScreenState();
  }
}

class _HomeScreenState extends State<HomeScreen> {
  String shopName = '';
  int totalOwed = 0;
  int customerCount = 0;
  List<Map<String, dynamic>> overdueList = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // Read the database, calculate the numbers, then refresh the screen
  Future<void> loadData() async {
    final shop = await getShop();
    final customers = await getCustomersWithBalance();

    int total = 0;
    List<Map<String, dynamic>> overdue = [];

    for (var c in customers) {
      total = total + (c['balance'] as int);
      if (c['overdue'] == true) {
        overdue.add(c);
      }
    }

    setState(() {
      shopName = shop['shop_name'];
      totalOwed = total;
      customerCount = customers.length;
      overdueList = overdue;
    });
  }

  @override
  Widget build(BuildContext context) {
    // One card for every overdue customer
    List<Widget> overdueCards = [];

    for (var c in overdueList) {
      overdueCards.add(
        Card(
          color: cardColor,
          child: ListTile(
            leading: const Icon(Icons.person, color: inkColor),
            title: Text(c['name']),
            subtitle: Text(
              '${c['balance']} IQD · Overdue',
              style: const TextStyle(color: redColor),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.arrow_forward_ios),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CustomerDetailScreen(
                      customerId: c['customer_id'],
                      name: c['name'],
                      phone: c['phone'],
                    ),
                  ),
                );
                loadData();
              },
            ),
          ),
        ),
      );
    }

    if (overdueCards.isEmpty) {
      overdueCards.add(const Text('No overdue customers'));
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          shopName,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: inkColor,
          ),
        ),
        const SizedBox(height: 16),

        // Big card: total owed
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: inkColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total owed to you',
                style: TextStyle(fontSize: 15, color: softColor),
              ),
              Text(
                '$totalOwed IQD',
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: paperColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Two small cards
        Row(
          children: [
            Expanded(
              child: Card(
                color: cardColor,
                child: ListTile(
                  title: const Text('Customers'),
                  subtitle: Text(
                    '$customerCount',
                    style: const TextStyle(fontSize: 24, color: inkColor),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Card(
                color: cardColor,
                child: ListTile(
                  title: const Text(
                    'Overdue',
                    style: TextStyle(color: redColor),
                  ),
                  subtitle: Text(
                    '${overdueList.length}',
                    style: const TextStyle(fontSize: 24, color: inkColor),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        const Text(
          'Needs attention',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: inkColor,
          ),
        ),
        const SizedBox(height: 10),
        Column(children: overdueCards),
      ],
    );
  }
}