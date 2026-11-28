import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

// The opened database (Week 11, slide 14).
late Database database;

// Opens the database file. main() calls this function before the app starts (Week 11, slide 15).
Future<void> openMyDatabase() async {
  final path = join(
    await getDatabasesPath(),
    'defteri_min.db',
  );

  database = await openDatabase(
    path,
    version: 1,
    onCreate: createTable,
  );
}

// Runs only ONE time: when the database file is created for the first time (Week 11, slide 16).
Future<void> createTable(Database db, int version) async {
  // Table 1: the shop (it will only ever have one row)
  await db.execute('''
    CREATE TABLE shop(
      shop_id INTEGER PRIMARY KEY AUTOINCREMENT,
      shop_name TEXT NOT NULL,
      owner_name TEXT,
      phone TEXT
    )
  ''');

  // Table 2: the customers
  await db.execute('''
    CREATE TABLE customer(
      customer_id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      phone TEXT,
      address TEXT,
      notes TEXT
    )
  ''');

  // Table 3: every debt and every payment.
  // type is 'debt' or 'payment'.
  // customer_id says which customer the row belongs to.
  await db.execute('''
    CREATE TABLE transactions(
      transaction_id INTEGER PRIMARY KEY AUTOINCREMENT,
      customer_id INTEGER NOT NULL,
      type TEXT NOT NULL,
      amount INTEGER NOT NULL,
      date TEXT NOT NULL,
      due_date TEXT,
      note TEXT
    )
  ''');

  // The app starts empty. Only the shop row is created,
  // because the shop table always has exactly one row.
  // The owner changes these values in the Settings screen.
  await db.insert('shop', {
    'shop_name': 'My shop',
    'owner_name': '',
    'phone': '',
  });
}