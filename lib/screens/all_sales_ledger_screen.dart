// import 'package:flutter/material.dart';
// import 'package:share_plus/share_plus.dart';
// import '../data/database_helper.dart';
// import '../models/sale_model.dart';
// import '../widgets/customer_filter_bar.dart';
// import '../widgets/payment_toggle_bar.dart';
// import '../widgets/customer_sale_card.dart';

// class AllSalesLedgerScreen extends StatefulWidget {
//   const AllSalesLedgerScreen({super.key});

//   @override
//   State<AllSalesLedgerScreen> createState() => _AllSalesLedgerScreenState();
// }

// class _AllSalesLedgerScreenState extends State<AllSalesLedgerScreen> {
//   List<Sale> _allSales = [];
//   Map<String, List<Sale>> _groupedSales = {};
//   List<String> _customers = [];
//   String? _selectedCustomer;
//   int _paymentFilter = 0;

//   @override
//   void initState() {
//     super.initState();
//     _loadInitialData();
//   }

//   Future<void> _loadInitialData() async {
//     final sales = await DatabaseHelper.instance.getRecentSales();
//     final customers = await DatabaseHelper.instance.getCustomers();
//     setState(() {
//       _allSales = sales;
//       _customers = customers;
//       _applyFilters();
//     });
//   }

//   void _applyFilters() {
//     setState(() {
//       final filteredList = _allSales.where((sale) {
//         bool matchCustomer =
//             _selectedCustomer == null || sale.customerName == _selectedCustomer;
//         bool matchPayment = (_paymentFilter == 0)
//             ? !sale.isPaid
//             : (_paymentFilter == 1)
//             ? sale.isPaid
//             : true;
//         return matchCustomer && matchPayment;
//       }).toList();

//       _groupedSales = {};
//       for (var sale in filteredList) {
//         _groupedSales.putIfAbsent(sale.customerName, () => []).add(sale);
//       }
//     });
//   }

//   // --- Functions ---
//   void _shareAsPlainText(String customerName) {
//     List<Sale> unpaidSales = _allSales
//         .where((s) => s.customerName == customerName && !s.isPaid)
//         .toList();
//     if (unpaidSales.isEmpty) return;

//     String message = "ያልተከፈለ : $customerName\n--------------------\n";
//     double totalDebt = unpaidSales.fold(
//       0,
//       (sum, item) => sum + item.totalPrice,
//     );
//     for (var s in unpaidSales) {
//       message +=
//           "${s.date}: ${s.productName} (${s.quantity}${s.unit}) - ${s.totalPrice} ብር\n";
//     }
//     message += "\nጠቅላላ ያለበት እዳ: ${totalDebt.toStringAsFixed(2)} ብር";
//     Share.share(message);
//   }

//   void _exportCSVAction(String customerName) async {
//     List<Sale> unpaidSales = _allSales
//         .where((s) => s.customerName == customerName && !s.isPaid)
//         .toList();
//     if (unpaidSales.isEmpty) return;

//     String filePath = await DatabaseHelper.instance.exportToCSVFile(
//       customerName,
//       unpaidSales,
//     );
//     _showSnackBar("CSV ፋይል ተዘጋጅቷል", Colors.blue, filePath: filePath);
//   }

//   void _showSnackBar(String message, Color color, {String? filePath}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: color,
//         action: filePath != null
//             ? SnackBarAction(
//                 label: "ክፈት",
//                 textColor: Colors.white,
//                 onPressed: () => Share.shareXFiles([XFile(filePath)]),
//               )
//             : null,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF4F7F6),
//       appBar: AppBar(
//         title: const Text(
//           "የሽያጭ መዝገብ",
//           style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//         ),
//         backgroundColor: const Color(0xFF5CB85C),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.file_download),
//             onPressed: () => _showDialog(false),
//           ),
//           IconButton(
//             icon: const Icon(Icons.share),
//             onPressed: () => _showDialog(true),
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           CustomerFilterBar(
//             customers: _customers,
//             selectedCustomer: _selectedCustomer,
//             onChanged: (val) {
//               setState(() {
//                 _selectedCustomer = val;
//                 _applyFilters();
//               });
//             },
//           ),
//           PaymentToggleBar(
//             currentFilter: _paymentFilter,
//             onToggle: (val) {
//               setState(() {
//                 _paymentFilter = val;
//                 _applyFilters();
//               });
//             },
//           ),
//           Expanded(child: _buildList()),
//         ],
//       ),
//     );
//   }

//   Widget _buildList() {
//     if (_groupedSales.isEmpty) return const Center(child: Text("ምንም መረጃ የለም"));
//     return ListView.builder(
//       itemCount: _groupedSales.length,
//       itemBuilder: (context, index) {
//         String name = _groupedSales.keys.elementAt(index);
//         List<Sale> sales = _groupedSales[name]!;
//         double total = sales.fold(0, (sum, item) => sum + item.totalPrice);
//         return CustomerSaleCard(
//           customerName: name,
//           totalAmount: total,
//           sales: sales,
//           onAction: (sale) => _showActionMenu(sale),
//         );
//       },
//     );
//   }

//   // --- Dialogs & BottomSheet ---
//   void _showDialog(bool isSharing) {
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: Text(isSharing ? "በጽሁፍ አጋራ" : "CSV አውርድ"),
//         content: SizedBox(
//           width: double.maxFinite,
//           child: ListView.builder(
//             shrinkWrap: true,
//             itemCount: _customers.length,
//             itemBuilder: (c, i) => ListTile(
//               title: Text(_customers[i]),
//               onTap: () {
//                 Navigator.pop(ctx);
//                 isSharing
//                     ? _shareAsPlainText(_customers[i])
//                     : _exportCSVAction(_customers[i]);
//               },
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   void _showActionMenu(Sale sale) {
//     showModalBottomSheet(
//       context: context,
//       builder: (ctx) => SafeArea(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             ListTile(
//               title: Text(
//                 sale.productName,
//                 style: const TextStyle(fontWeight: FontWeight.bold),
//               ),
//             ),
//             if (!sale.isPaid)
//               ListTile(
//                 leading: const Icon(Icons.check_circle, color: Colors.green),
//                 title: const Text("እንደተከፈለ መዝግብ"),
//                 onTap: () async {
//                   await DatabaseHelper.instance.updatePaymentStatus(
//                     sale.id!,
//                     true,
//                   );
//                   Navigator.pop(ctx);
//                   _loadInitialData();
//                 },
//               ),
//             ListTile(
//               leading: const Icon(Icons.delete, color: Colors.red),
//               title: const Text("ሰርዝ"),
//               onTap: () async {
//                 await DatabaseHelper.instance.deleteSale(sale.id!);
//                 Navigator.pop(ctx);
//                 _loadInitialData();
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Import your custom widgets and helpers
import '../widgets/customer_filter_bar.dart';
import '../widgets/payment_toggle_bar.dart';
import '../widgets/customer_sale_card.dart';
import '../data/database_helper.dart';
import '../models/sale_model.dart';

class AllSalesLedgerScreen extends StatefulWidget {
  const AllSalesLedgerScreen({super.key});

  @override
  State<AllSalesLedgerScreen> createState() => _AllSalesLedgerScreenState();
}

class _AllSalesLedgerScreenState extends State<AllSalesLedgerScreen> {
  // 1. Showcase Keys
  final GlobalKey _csvKey = GlobalKey();
  final GlobalKey _shareKey = GlobalKey();
  final GlobalKey _filterKey = GlobalKey();

  // Data states
  List<Sale> _allSales = [];
  Map<String, List<Sale>> _groupedSales = {};
  List<String> _customers = [];
  String? _selectedCustomer;
  int _paymentFilter = 0;

  @override
  void initState() {
    super.initState();
    _loadInitialData();

    // 2. Check for first-time use before starting tutorial
    WidgetsBinding.instance.addPostFrameCallback((_) => _isFirstLaunch());
  }

  Future<void> _isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    bool isFirstTime = prefs.getBool('is_first_time_ledger') ?? true;

    if (isFirstTime) {
      // Start the tutorial
      ShowCaseWidget.of(
        context,
      ).startShowCase([_csvKey, _shareKey, _filterKey]);
      // Set the flag to false so it doesn't run again
      await prefs.setBool('is_first_time_ledger', false);
    }
  }

  Future<void> _loadInitialData() async {
    final sales = await DatabaseHelper.instance.getRecentSales();
    final customers = await DatabaseHelper.instance.getCustomers();
    setState(() {
      _allSales = sales;
      _customers = customers;
      _applyFilters();
    });
  }

  void _applyFilters() {
    setState(() {
      final filteredList = _allSales.where((sale) {
        bool matchCustomer =
            _selectedCustomer == null || sale.customerName == _selectedCustomer;
        bool matchPayment = (_paymentFilter == 0)
            ? !sale.isPaid
            : (_paymentFilter == 1)
            ? sale.isPaid
            : true;
        return matchCustomer && matchPayment;
      }).toList();

      _groupedSales = {};
      for (var sale in filteredList) {
        _groupedSales.putIfAbsent(sale.customerName, () => []).add(sale);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        title: const Text("የሽያጭ መዝገብ", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF5CB85C),
        actions: [
          // 3. Highlighted Export Button
          Showcase(
            key: _csvKey,
            title: 'Excel ፋይል',
            description: 'መረጃውን በ CSV (Excel) ለማውረድ ይጠቀሙ',
            child: IconButton(
              icon: const Icon(Icons.file_download),
              onPressed: () => _showDialog(false),
            ),
          ),
          // 4. Highlighted Share Button
          Showcase(
            key: _shareKey,
            title: 'ሪፖርት ላክ',
            description: 'ያልተከፈለ እዳ ለደንበኛው በጽሁፍ ለመላክ',
            child: IconButton(
              icon: const Icon(Icons.share),
              onPressed: () => _showDialog(true),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // 5. Highlighted Filter Bar
          Showcase(
            key: _filterKey,
            title: 'ደንበኛ መምረጫ',
            description: 'እዚህ ጋር የደንበኛ ስም በመምረጥ መፈለግ ይችላሉ',
            child: CustomerFilterBar(
              customers: _customers,
              selectedCustomer: _selectedCustomer,
              onChanged: (val) {
                setState(() {
                  _selectedCustomer = val;
                  _applyFilters();
                });
              },
            ),
          ),
          PaymentToggleBar(
            currentFilter: _paymentFilter,
            onToggle: (val) {
              setState(() {
                _paymentFilter = val;
                _applyFilters();
              });
            },
          ),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  // (Include _buildList, _showDialog, etc. from the previous code)
  Widget _buildList() {
    if (_groupedSales.isEmpty) return const Center(child: Text("ምንም መረጃ የለም"));
    return ListView.builder(
      itemCount: _groupedSales.length,
      itemBuilder: (context, index) {
        String name = _groupedSales.keys.elementAt(index);
        return CustomerSaleCard(
          customerName: name,
          totalAmount: _groupedSales[name]!.fold(
            0,
            (sum, item) => sum + item.totalPrice,
          ),
          sales: _groupedSales[name]!,
          onAction: (sale) => _showActionMenu(sale),
        );
      },
    );
  }

  void _showActionMenu(Sale sale) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                "${sale.customerName} - ${sale.productName}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text("${sale.totalPrice} ብር"),
            ),
            const Divider(),
            if (!sale.isPaid)
              ListTile(
                leading: const Icon(Icons.check_circle, color: Colors.green),
                title: const Text("እንደተከፈለ መዝግብ (Mark as Paid)"),
                onTap: () async {
                  await DatabaseHelper.instance.updatePaymentStatus(
                    sale.id!,
                    true,
                  );
                  Navigator.pop(ctx);
                  _loadInitialData(); // Refresh the list
                  _showSnackBar("ሂሳብ ተከፍሏል ተብሎ ተመዝግቧል", Colors.green);
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text("መዝገቡን ሰርዝ (Delete)"),
              onTap: () async {
                // Confirm before deleting
                bool? confirm = await _showDeleteDialog();
                if (confirm == true) {
                  await DatabaseHelper.instance.deleteSale(sale.id!);
                  Navigator.pop(ctx);
                  _loadInitialData();
                  _showSnackBar("መዝገቡ ተሰርዟል", Colors.red);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String message, Color color, {String? filePath}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
        action: filePath != null
            ? SnackBarAction(
                label: "ክፈት",
                textColor: Colors.white,
                onPressed: () => Share.shareXFiles([XFile(filePath)]),
              )
            : null,
      ),
    );
  }

  // Helper for delete confirmation
  Future<bool?> _showDeleteDialog() {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("እርግጠኛ ነዎት?"),
        content: const Text("ይህ መዝገብ በቋሚነት ይጠፋል።"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("ተመለስ"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("አዎ አጥፋ", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showDialog(bool isSharing) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isSharing ? "ሪፖርት የሚላክለት ደንበኛ" : "CSV የሚወጣለት ደንበኛ"),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _customers.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: const Icon(Icons.person, color: Color(0xFF5CB85C)),
                  title: Text(_customers[index]),
                  onTap: () {
                    Navigator.pop(context);
                    if (isSharing) {
                      _shareAsText(_customers[index]);
                    } else {
                      _exportToCSV(_customers[index]);
                    }
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("ተመለስ"),
            ),
          ],
        );
      },
    );
  }

  void _shareAsText(String customerName) {
    // 1. ለተመረጠው ደንበኛ ያልተከፈሉ (Unpaid) ሽያጮችን ብቻ መለየት
    final customerSales = _allSales
        .where((s) => s.customerName == customerName && s.isPaid == false)
        .toList();

    if (customerSales.isEmpty) {
      _showSnackBar("ለ${customerName} ምንም ያልተከፈለ ሂሳብ የለም", Colors.orange);
      return;
    }

    // 2. ጠቅላላ ድምርን ማስላት
    double total = customerSales.fold(0, (sum, item) => sum + item.totalPrice);

    // 3. የጽሁፍ መልዕክቱን ማዘጋጀት
    String message = "ሰላም ${customerName}፣ የሂሳብ ዝርዝርዎ የሚከተለው ነው፦\n\n";
    for (var s in customerSales) {
      message += "📅 ${s.date}: ${s.productName} - ${s.totalPrice} ብር\n";
    }
    message += "\n💰 ጠቅላላ እዳ፦ ${total.toStringAsFixed(2)} ብር።";

    // 4. ለሌላ አፕሊኬሽን ማጋራት
    Share.share(message);
  }

  Future<void> _exportToCSV(String customerName) async {
    try {
      // 1. ለተመረጠው ደንበኛ መረጃዎችን ማዘጋጀት
      final customerSales = _allSales
          .where((s) => s.customerName == customerName)
          .toList();

      if (customerSales.isEmpty) {
        _showSnackBar("ለዚህ ደንበኛ ምንም መዝገብ የለም", Colors.orange);
        return;
      }

      // 2. የ CSV ርዕሶችን ማዘጋጀት (Header)
      List<List<dynamic>> rows = [];
      rows.add(["ቀን", "የዕቃው ስም", "ዋጋ", "የክፍያ ሁኔታ"]);

      // 3. መረጃዎቹን ወደ ዝርዝር መቀየር
      for (var s in customerSales) {
        rows.add([
          s.date,
          s.productName,
          s.totalPrice,
          s.isPaid ? "ተከፍሏል" : "ያልተከፈለ",
        ]);
      }

      // 4. ፋይሉን ወደ String መቀየር
      String csvData = const ListToCsvConverter().convert(rows);

      // 5. ፋይሉን በስልኩ ጊዜያዊ ማህደር ውስጥ ማስቀመጥ
      final directory = await getTemporaryDirectory();
      final String filePath = "${directory.path}/${customerName}_መዝገብ.csv";
      final File file = File(filePath);
      await file.writeAsString(csvData);

      // 6. ለተጠቃሚው ማሳወቅና እንዲከፍተው አማራጭ መስጠት
      _showSnackBar(
        "የ ${customerName} መዝገብ ዝግጁ ነው",
        Colors.green,
        filePath: filePath,
      );
    } catch (e) {
      _showSnackBar("ፋይሉን ማዘጋጀት አልተቻለም፦ $e", Colors.red);
    }
  }
}
