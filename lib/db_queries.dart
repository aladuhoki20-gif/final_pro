import 'database.dart';

// ---------- Customers ----------

// Add a new customer
Future<void> addCustomer(
    String name,
    String phone,
    String address,
    String notes,
    ) async {
  await database.insert('customer', {
    'name': name,
    'phone': phone,
    'address': address,
    'notes': notes,
  });
}

// Get all customers (newest first)
Future<List<Map<String, dynamic>>> getCustomers() async {
  return database.query('customer', orderBy: 'customer_id DESC');
}

// Delete a customer and all his transactions
Future<void> deleteCustomer(int id) async {
  await database.delete(
    'transactions',
    where: 'customer_id = ?',
    whereArgs: [id],
  );
  await database.delete(
    'customer',
    where: 'customer_id = ?',
    whereArgs: [id],
  );
}

// ---------- Transactions (debts and payments) ----------

// Add a debt or a payment
Future<void> addTransaction(
    int customerId,
    String type,
    int amount,
    String date,
    String dueDate,
    String note,
    ) async {
  await database.insert('transactions', {
    'customer_id': customerId,
    'type': type,
    'amount': amount,
    'date': date,
    'due_date': dueDate,
    'note': note,
  });
}

// Get the transactions of ONE customer (newest first)
Future<List<Map<String, dynamic>>> getTransactions(int customerId) async {
  return database.query(
    'transactions',
    where: 'customer_id = ?',
    whereArgs: [customerId],
    orderBy: 'transaction_id DESC',
  );
}

// ---------- Shop ----------

// The shop table has only one row
Future<Map<String, dynamic>> getShop() async {
  final rows = await database.query('shop');
  return rows.first;
}

// Change the shop details
Future<void> updateShop(
    int id,
    String shopName,
    String ownerName,
    String phone,
    ) async {
  await database.update(
    'shop',
    {
      'shop_name': shopName,
      'owner_name': ownerName,
      'phone': phone,
    },
    where: 'shop_id = ?',
    whereArgs: [id],
  );
}

// ---------- Calculations (we do not save these, we calculate them) ----------

// Today as text, like 2026-11-27
String todayText() {
  return DateTime.now().toString().substring(0, 10);
}

// Balance = all debts minus all payments
int calculateBalance(List<Map<String, dynamic>> list) {
  int balance = 0;
  for (var t in list) {
    if (t['type'] == 'debt') {
      balance = balance + (t['amount'] as int);
    } else {
      balance = balance - (t['amount'] as int);
    }
  }
  return balance;
}

// Overdue = the customer still owes money AND one debt passed its due date
bool isOverdue(List<Map<String, dynamic>> list) {
  if (calculateBalance(list) <= 0) {
    return false;
  }
  for (var t in list) {
    if (t['type'] == 'debt' && t['due_date'] != '') {
      if ((t['due_date'] as String).compareTo(todayText()) < 0) {
        return true;
      }
    }
  }
  return false;
}

// Every customer with his balance and overdue status
Future<List<Map<String, dynamic>>> getCustomersWithBalance() async {
  final customers = await getCustomers();
  List<Map<String, dynamic>> result = [];

  for (var c in customers) {
    int id = c['customer_id'];
    final list = await getTransactions(id);

    result.add({
      'customer_id': id,
      'name': c['name'],
      'phone': c['phone'],
      'balance': calculateBalance(list),
      'overdue': isOverdue(list),
    });
  }

  return result;
}