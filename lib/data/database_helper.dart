import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart'; // ለ rootBundle


import '../models/sale_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    // v4 አዲስ ሰንጠረዦችን በትክክል እንዲፈጥር ያደርገዋል
    _database = await _initDB('dairy_ledger_v4.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // 1. Customers Table
    await db.execute('CREATE TABLE customers (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT UNIQUE)');

    // 2. Products Table (ከነ ዋጋው)
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        unit TEXT NOT NULL,
        price REAL DEFAULT 0.0
      )''');

    // 3. Sales Table (unit_price እና total_price ተጨምሯል)
    await db.execute('''
      CREATE TABLE sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_name TEXT,
        product_id INTEGER,
        quantity REAL,
        unit_price REAL,
        total_price REAL,
        is_paid INTEGER,
        date TEXT,
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');

    // 4. Inventory Table
    await db.execute('''
      CREATE TABLE inventory (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        qty REAL,
        date TEXT
      )
    ''');
  }

  // --- Product Operations ---
  Future<int> addProduct(String name, String unit, double price) async {
    final db = await instance.database;
    return await db.insert('products', {
      'name': name,
      'unit': unit,
      'price': price,
    });
  }

  Future<List<Map<String, dynamic>>> getProducts() async {
    final db = await instance.database;
    return await db.query('products', orderBy: 'name ASC');
  }

  Future<int> deleteProduct(int id) async {
    final db = await instance.database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // --- Customer Operations ---
  Future<int> registerCustomer(String name) async {
    final db = await instance.database;
    return await db.insert('customers', {'name': name}, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<String>> getCustomers() async {
    final db = await instance.database;
    final res = await db.query('customers', orderBy: 'name ASC');
    return res.map((e) => e['name'] as String).toList();
  }

  // --- Sales Operations ---
  Future<int> recordSale(String name, int prodId, double qty, double unitPrice, bool paid, String date) async {
    final db = await instance.database;
    return await db.insert('sales', {
      'customer_name': name,
      'product_id': prodId,
      'quantity': qty,
      'unit_price': unitPrice,
      'total_price': qty * unitPrice,
      'is_paid': paid ? 1 : 0,
      'date': date,
    });
  }

  Future<List<Sale>> getRecentSales() async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT s.*, p.name as product_name, p.unit 
      FROM sales s 
      JOIN products p ON s.product_id = p.id 
      ORDER BY s.date DESC LIMIT 50
    ''');
    return result.map((json) => Sale.fromMap(json)).toList();
  }

  Future<List<Sale>> getSalesByCustomer(String name) async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT s.*, p.name as product_name, p.unit 
      FROM sales s 
      JOIN products p ON s.product_id = p.id 
      WHERE s.customer_name = ?
      ORDER BY s.date DESC
    ''', [name]);
    return result.map((json) => Sale.fromMap(json)).toList();
  }

  Future<int> updatePaymentStatus(int id, bool isPaid) async {
    final db = await instance.database;
    return await db.update('sales', {'is_paid': isPaid ? 1 : 0}, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteSale(int id) async {
    final db = await instance.database;
    return await db.delete('sales', where: 'id = ?', whereArgs: [id]);
  }

  // --- Inventory Operations ---
  Future<int> insertInventory(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('inventory', row);
  }

  Future<List<Map<String, dynamic>>> getAllInventory() async {
    final db = await instance.database;
    return await db.query('inventory', orderBy: 'id DESC');
  }

  Future<int> deleteInventory(int id) async {
    final db = await instance.database;
    return await db.delete('inventory', where: 'id = ?', whereArgs: [id]);
  }

  // --- Export Operations (CSV & PDF) ---
  Future<void> exportSalesToCSV() async {
    final db = await instance.database;
    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT s.date, s.customer_name, p.name as product, s.quantity, s.total_price, s.is_paid 
      FROM sales s 
      JOIN products p ON s.product_id = p.id
      ORDER BY s.date DESC
    ''');

    List<List<dynamic>> rows = [["Date", "Customer", "Product", "Qty", "Total (Birr)", "Paid"]];
    for (var r in result) {
      rows.add([r['date'], r['customer_name'], r['product'], r['quantity'], r['total_price'], r['is_paid'] == 1 ? "YES" : "NO"]);
    }

    String csvData = const ListToCsvConverter().convert(rows);
    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/sales_report_${DateTime.now().millisecondsSinceEpoch}.csv");
    await file.writeAsString(csvData);
    await Share.shareXFiles([XFile(file.path)], text: 'Sales Report');
  }

  Future<void> exportInventoryToPDF(List<Map<String, dynamic>> data) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text("Inventory Stock Report", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 20),
            pw.TableHelper.fromTextArray(
              headers: ["Date", "Product", "Quantity"],
              data: data.map((item) => [item['date'], item['name'], item['qty'].toString()]).toList(),
            ),
          ],
        ),
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  // --- Security ---
  Future<void> secureAction(BuildContext context, VoidCallback onSuccess) async {
    final prefs = await SharedPreferences.getInstance();
    String? storedPin = prefs.getString('user_pin');

    if (storedPin == null) {
      onSuccess(); // PIN ካልተመረጠ ዝም ብሎ ያልፋል
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Enter PIN"),
        content: Pinput(
          length: 4,
          obscureText: true,
          onCompleted: (pin) {
            if (pin == storedPin) {
              Navigator.pop(context);
              onSuccess();
            } else {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Incorrect PIN")));
            }
          },
        ),
      ),
    );
  }

  // Future<void> exportSalesToPDF(List<Sale> sales, String title) async {
  //   final pdf = pw.Document();
  //   pdf.addPage(
  //     pw.MultiPage(
  //       pageFormat: PdfPageFormat.a4,
  //       build: (context) => [
  //         pw.Header(level: 0, child: pw.Text(title, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold))),
  //         pw.SizedBox(height: 20),
  //         pw.TableHelper.fromTextArray(
  //           headers: ["Date", "Customer", "Product", "Qty", "Total (Birr)", "Status"],
  //           data: sales.map((s) => [
  //             s.date,
  //             s.customerName,
  //             s.productName,
  //             "${s.quantity} ${s.unit}",
  //             s.totalPrice.toStringAsFixed(2),
  //             s.isPaid ? "Paid" : "Unpaid"
  //           ]).toList(),
  //         ),
  //         pw.SizedBox(height: 20),
  //         pw.Align(
  //           alignment: pw.Alignment.centerRight,
  //           child: pw.Text(
  //             "Total Sum: ${sales.fold(0.0, (sum, item) => sum + item.totalPrice).toStringAsFixed(2)} Birr",
  //             style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  //   await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  // }

  Future<void> exportSalesToPDF(List<Sale> sales, String title) async {
    final pdf = pw.Document();

    // 1. የአማርኛ ፎንቱን ከ Assets መጫን
    final fontData = await rootBundle.load("assets/fonts/Nyala Regular.ttf");
    final amharicFont = pw.Font.ttf(fontData);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        // 2. ለገጹ በሙሉ ፎንቱን ማሳወቅ
        theme: pw.ThemeData.withFont(base: amharicFont),
        build: (context) => [
          pw.Header(
              level: 0,
              child: pw.Text(title, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold))
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ["ቀን", "ደንበኛ", "ምርት", "መጠን", "ዋጋ", "ሁኔታ"],
            data: sales.map((s) => [
              s.date,
              s.customerName,
              s.productName,
              "${s.quantity} ${s.unit}",
              s.totalPrice.toStringAsFixed(2),
              s.isPaid ? "ተከፍሏል" : "ያልተከፈለ"
            ]).toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellAlignment: pw.Alignment.centerLeft,
          ),
          pw.SizedBox(height: 20),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              "ጠቅላላ ድምር፡ ${sales.fold(0.0, (sum, item) => sum + item.totalPrice).toStringAsFixed(2)} ብር",
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }
  Future<int> updateSale(Sale sale) async {
    final db = await instance.database;
    return await db.update(
      'sales', // እዚህ ጋር ያለው ስም 'sales' መሆኑን አረጋግጥ
      sale.toMap(),
      where: 'id = ?',
      whereArgs: [sale.id],
    );
  }

}