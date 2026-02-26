// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../data/database_helper.dart';
//
// class InventoryScreen extends StatefulWidget {
//   const InventoryScreen({super.key});
//
//   @override
//   _InventoryScreenState createState() => _InventoryScreenState();
// }
//
// class _InventoryScreenState extends State<InventoryScreen> {
//   final _qtyController = TextEditingController();
//   int _selectedProductId = 1; // 1 = Milk, 2 = Butter
//   DateTime _selectedDate = DateTime.now();
//   bool _isLoading = false;
//
//   double _totalMilk = 0.0;
//   double _totalButter = 0.0;
//   List<Map<String, dynamic>> _allStocks = [];
//
//   @override
//   void initState() {
//     super.initState();
//     _refreshData();
//   }
//
//   // 1. መረጃን ከዳታቤዝ አምጥቶ ድምር ማስላት
//   Future<void> _refreshData() async {
//     setState(() => _isLoading = true);
//     final List<Map<String, dynamic>> stocks = await DatabaseHelper.instance.getAllInventory();
//
//     double milkSum = 0;
//     double butterSum = 0;
//
//     for (var item in stocks) {
//       if (item['name'] == 'ወተት' || item['name'] == 'Milk') {
//         milkSum += (item['qty'] as num).toDouble();
//       } else {
//         butterSum += (item['qty'] as num).toDouble();
//       }
//     }
//
//     setState(() {
//       _allStocks = stocks;
//       _totalMilk = milkSum;
//       _totalButter = butterSum;
//       _isLoading = false;
//     });
//   }
//
//   // 2. መረጃን በቋሚነት ማስቀመጥ
//   void _saveStock() async {
//     final qtyStr = _qtyController.text;
//     if (qtyStr.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("እባክዎ መጠን ያስገቡ")));
//       return;
//     }
//
//     double? enteredQty = double.tryParse(qtyStr);
//     if (enteredQty == null) return;
//
//     Map<String, dynamic> row = {
//       'name': _selectedProductId == 1 ? 'ወተት' : 'ቅቤ',
//       'qty': enteredQty,
//       'date': DateFormat('dd/MM/yyyy').format(_selectedDate),
//     };
//
//     await DatabaseHelper.instance.insertInventory(row);
//     _qtyController.clear();
//     FocusScope.of(context).unfocus();
//     _refreshData(); // ስክሪኑን አድስ
//
//     ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("መረጃው ተመዝግቧል!"), backgroundColor: Colors.green)
//     );
//   }
//
//   // 3. መዝገብን ማጥፋት
//   void _confirmDelete(int id) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text("ይጥፋ?"),
//         content: const Text("ይህ መዝገብ በቋሚነት እንዲጠፋ ይፈልጋሉ?"),
//         actions: [
//           TextButton(onPressed: () => Navigator.pop(context), child: const Text("ተመለስ")),
//           TextButton(
//             onPressed: () async {
//               await DatabaseHelper.instance.deleteInventory(id);
//               Navigator.pop(context);
//               _refreshData();
//             },
//             child: const Text("ይጥፋ", style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAF9),
//       appBar: AppBar(
//         title: const Text("Inventory Management", style: TextStyle(color: Colors.white)),
//         backgroundColor: const Color(0xFF5CB85C),
//         actions: [
//           // PDF Export Button
//           IconButton(
//             icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
//             onPressed: () => DatabaseHelper.instance.exportInventoryToPDF(_allStocks),
//           ),
//           IconButton(
//             icon: const Icon(Icons.refresh, color: Colors.white),
//             onPressed: _refreshData,
//           ),
//         ],
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : RefreshIndicator(
//         onRefresh: _refreshData,
//         child: SingleChildScrollView(
//           physics: const AlwaysScrollableScrollPhysics(),
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             children: [
//               _buildSummary(),
//               const SizedBox(height: 20),
//               _buildForm(),
//               const SizedBox(height: 20),
//               const Align(
//                 alignment: Alignment.centerLeft,
//                 child: Text("Transaction History", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
//               ),
//               const Divider(),
//               _buildList(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSummary() {
//     return Row(
//       children: [
//         _card("Total Milk", _totalMilk, "L", Colors.blue),
//         const SizedBox(width: 10),
//         _card("Total Butter", _totalButter, "KG", Colors.orange),
//       ],
//     );
//   }
//
//   Widget _card(String title, double val, String unit, Color color) {
//     return Expanded(
//       child: Container(
//         padding: const EdgeInsets.all(15),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: color.withOpacity(0.3)),
//         ),
//         child: Column(
//           children: [
//             Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
//             Text("${val.toStringAsFixed(1)} $unit", style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildForm() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
//       child: Column(
//         children: [
//           Row(
//             children: [
//               Expanded(
//                 child: OutlinedButton.icon(
//                   onPressed: () async {
//                     DateTime? p = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime(2024), lastDate: DateTime.now());
//                     if (p != null) setState(() => _selectedDate = p);
//                   },
//                   icon: const Icon(Icons.calendar_month),
//                   label: Text(DateFormat('dd/MM/yyyy').format(_selectedDate)),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: DropdownButtonFormField<int>(
//                   value: _selectedProductId,
//                   items: const [DropdownMenuItem(value: 1, child: Text("Milk")), DropdownMenuItem(value: 2, child: Text("Butter"))],
//                   onChanged: (v) => setState(() => _selectedProductId = v!),
//                   decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 10)),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           TextField(
//             controller: _qtyController,
//             keyboardType: TextInputType.number,
//             decoration: const InputDecoration(labelText: "Quantity Received", border: OutlineInputBorder(), prefixIcon: Icon(Icons.add_shopping_cart)),
//           ),
//           const SizedBox(height: 10),
//           ElevatedButton(
//             onPressed: _saveStock,
//             style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5CB85C), minimumSize: const Size(double.infinity, 50)),
//             child: const Text("Save Entry", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//           )
//         ],
//       ),
//     );
//   }
//
//   Widget _buildList() {
//     return ListView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       itemCount: _allStocks.length,
//       itemBuilder: (context, index) {
//         final item = _allStocks[index];
//         return Card(
//           child: ListTile(
//             leading: Icon(item['name'] == 'ወተት' ? Icons.opacity : Icons.layers, color: Colors.green),
//             title: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
//             subtitle: Text(item['date']),
//             trailing: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text("${item['qty']}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                 IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () => _confirmDelete(item['id'])),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../data/database_helper.dart';
// import 'manage_product_screen.dart';

// class InventoryScreen extends StatefulWidget {
//   const InventoryScreen({super.key});

//   @override
//   _InventoryScreenState createState() => _InventoryScreenState();
// }

// class _InventoryScreenState extends State<InventoryScreen> {
//   final _qtyController = TextEditingController();

//   // ዳይናሚክ የምርት ዝርዝር
//   List<Map<String, dynamic>> _availableProducts = [];
//   int? _selectedProductId;
//   String _selectedUnit = '';

//   DateTime _selectedDate = DateTime.now();
//   bool _isLoading = false;
//   List<Map<String, dynamic>> _allStocks = [];

//   @override
//   void initState() {
//     super.initState();
//     _loadInitialData();
//   }

//   // ምርቶችን እና የክምችት ታሪክን በአንድ ላይ መጫን
//   Future<void> _loadInitialData() async {
//     setState(() => _isLoading = true);

//     // ከዳታቤዝ መረጃዎችን ማምጣት
//     final products = await DatabaseHelper.instance.getProducts();
//     final stocks = await DatabaseHelper.instance.getAllInventory();

//     setState(() {
//       _availableProducts = products;
//       _allStocks = stocks;

//       // ምርቶች ካሉ የመጀመሪያውን በዲፎልት መምረጥ
//       if (products.isNotEmpty && _selectedProductId == null) {
//         _selectedProductId = products[0]['id'];
//         _selectedUnit = products[0]['unit'];
//       }
//       _isLoading = false;
//     });
//   }

//   // መረጃን በቋሚነት ማስቀመጥ
//   void _saveStock() async {
//     if (_selectedProductId == null || _qtyController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("እባክዎ ምርት እና መጠን በትክክል ያስገቡ"))
//       );
//       return;
//     }

//     final selectedProd = _availableProducts.firstWhere((p) => p['id'] == _selectedProductId);

//     Map<String, dynamic> row = {
//       'name': selectedProd['name'],
//       'qty': double.tryParse(_qtyController.text) ?? 0.0,
//       'date': DateFormat('dd/MM/yyyy').format(_selectedDate),
//     };

//     await DatabaseHelper.instance.insertInventory(row);
//     _qtyController.clear();
//     _loadInitialData(); // ዝርዝሩን ማደስ

//     ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("መረጃው በትክክል ተመዝግቧል!"), backgroundColor: Colors.green)
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAF9),
//       appBar: AppBar(
//         title: const Text("Inventory Management", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//         backgroundColor: const Color(0xFF5CB85C),
//         actions: [
//           // PDF ኤክስፖርት
//           IconButton(
//             icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
//             onPressed: () => DatabaseHelper.instance.exportInventoryToPDF(_allStocks),
//           ),
//           // ምርቶችን ለማስተዳደር (Add/Delete products)
//           IconButton(
//             icon: const Icon(Icons.settings_suggest, color: Colors.white),
//             onPressed: () {
//               Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => ManageProductsScreen())
//               ).then((_) => _loadInitialData()); // ሲመለስ ዝርዝሩን እንዲያድስ
//             },
//           ),
//         ],
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : RefreshIndicator(
//         onRefresh: _loadInitialData,
//         child: SingleChildScrollView(
//           physics: const AlwaysScrollableScrollPhysics(),
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildEntryForm(),
//               const SizedBox(height: 25),
//               const Text("Transaction History",
//                   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87)),
//               const Divider(),
//               _buildStockList(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildEntryForm() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]
//       ),
//       child: Column(
//         children: [
//           Row(
//             children: [
//               // የዳይናሚክ ምርት መምረጫ
//               Expanded(
//                 flex: 2,
//                 child: DropdownButtonFormField<int>(
//                   value: _selectedProductId,
//                   isExpanded: true,
//                   items: _availableProducts.map((p) => DropdownMenuItem(
//                     value: p['id'] as int,
//                     child: Text(p['name']),
//                   )).toList(),
//                   onChanged: (v) {
//                     setState(() {
//                       _selectedProductId = v;
//                       _selectedUnit = _availableProducts.firstWhere((p) => p['id'] == v)['unit'];
//                     });
//                   },
//                   decoration: const InputDecoration(labelText: "Product", border: OutlineInputBorder()),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               // የቀን መምረጫ
//               Expanded(
//                 flex: 1,
//                 child: InkWell(
//                   onTap: () async {
//                     DateTime? p = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime(2025), lastDate: DateTime.now());
//                     if (p != null) setState(() => _selectedDate = p);
//                   },
//                   child: InputDecorator(
//                     decoration: const InputDecoration(labelText: "Date", border: OutlineInputBorder()),
//                     child: Text(DateFormat('dd/MM').format(_selectedDate)),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 15),
//           TextField(
//             controller: _qtyController,
//             keyboardType: const TextInputType.numberWithOptions(decimal: true),
//             decoration: InputDecoration(
//                 labelText: "Quantity ($_selectedUnit)",
//                 prefixIcon: const Icon(Icons.add_chart),
//                 border: const OutlineInputBorder()
//             ),
//           ),
//           const SizedBox(height: 15),
//           ElevatedButton(
//             onPressed: _saveStock,
//             style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF5CB85C),
//                 minimumSize: const Size(double.infinity, 55),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
//             ),
//             child: const Text("Save Entry", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
//           )
//         ],
//       ),
//     );
//   }

//   Widget _buildStockList() {
//     if (_allStocks.isEmpty) {
//       return const Center(
//         child: Padding(
//           padding: EdgeInsets.all(40.0),
//           child: Text("No records found", style: TextStyle(color: Colors.grey)),
//         ),
//       );
//     }
//     return ListView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       itemCount: _allStocks.length,
//       itemBuilder: (context, index) {
//         final item = _allStocks[index];
//         return Card(
//           elevation: 0,
//           margin: const EdgeInsets.only(bottom: 8),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.shade200)),
//           child: ListTile(
//             leading: CircleAvatar(
//               backgroundColor: Colors.green.shade50,
//               child: const Icon(Icons.inventory_2_outlined, color: Colors.green, size: 20),
//             ),
//             title: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
//             subtitle: Text(item['date']),
//             trailing: Text(
//               "${item['qty']}",
//               style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 1. ለሾውኬዝ ቼክ
import 'package:showcaseview/showcaseview.dart'; // 2. ለሾውኬዝ
import '../data/database_helper.dart';
import 'manage_product_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  _InventoryScreenState createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _qtyController = TextEditingController();

  // 3. የሾውኬዝ ቁልፎች
  final GlobalKey _invFormKey = GlobalKey();
  final GlobalKey _pdfKey = GlobalKey();
  final GlobalKey _manageProdKey = GlobalKey();

  List<Map<String, dynamic>> _availableProducts = [];
  int? _selectedProductId;
  String _selectedUnit = '';
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  List<Map<String, dynamic>> _allStocks = [];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    // 4. ገጹ ተስሎ ሲያልቅ ሾውኬዝ እንዲጀምር
    WidgetsBinding.instance.addPostFrameCallback((_) => _isFirstLaunch());
  }

  Future<void> _isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    bool isFirstTime = prefs.getBool('first_time_inventory') ?? true;

    if (isFirstTime) {
      ShowCaseWidget.of(
        context,
      ).startShowCase([_invFormKey, _pdfKey, _manageProdKey]);
      await prefs.setBool('first_time_inventory', false);
    }
  }

  Future<void> _loadInitialData() async {
    if (mounted) setState(() => _isLoading = true);

    final products = await DatabaseHelper.instance.getProducts();
    final stocks = await DatabaseHelper.instance.getAllInventory();

    // 5. Async gap በኋላ mounted መሆኑን ማረጋገጥ
    if (!mounted) return;

    setState(() {
      _availableProducts = products;
      _allStocks = stocks;

      if (products.isNotEmpty && _selectedProductId == null) {
        _selectedProductId = products[0]['id'];
        _selectedUnit = products[0]['unit'];
      }
      _isLoading = false;
    });
  }

  void _saveStock() async {
    if (_selectedProductId == null || _qtyController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("እባክዎ ምርት እና መጠን በትክክል ያስገቡ")),
      );
      return;
    }

    final selectedProd = _availableProducts.firstWhere(
      (p) => p['id'] == _selectedProductId,
    );

    Map<String, dynamic> row = {
      'name': selectedProd['name'],
      'qty': double.tryParse(_qtyController.text) ?? 0.0,
      'date': DateFormat('dd/MM/yyyy').format(_selectedDate),
    };

    await DatabaseHelper.instance.insertInventory(row);

    if (!mounted) return; // 6. ከዳታቤዝ በኋላ mounted check

    _qtyController.clear();
    _loadInitialData();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("መረጃው በትክክል ተመዝግቧል!"),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        title: const Text(
          "የክምችት አስተዳደር",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF5CB85C),
        actions: [
          // 7. PDF ሾውኬዝ
          Showcase(
            key: _pdfKey,
            title: 'ሪፖርት ማውጫ',
            description: 'የክምችት ታሪክን በ PDF መልክ ለማውረድ እዚህ ይጫኑ',
            child: IconButton(
              icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
              onPressed: () =>
                  DatabaseHelper.instance.exportInventoryToPDF(_allStocks),
            ),
          ),
          // 8. ምርት ማስተዳደሪያ ሾውኬዝ
          Showcase(
            key: _manageProdKey,
            title: 'ምርቶች',
            description: 'አዳዲስ ምርቶችን ለመጨመር ወይም ነባሮችን ለማስተካከል እዚህ ይግቡ',
            child: IconButton(
              icon: const Icon(Icons.settings_suggest, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ManageProductsScreen(),
                  ),
                ).then((_) => _loadInitialData());
              },
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadInitialData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 9. የፎርም ሾውኬዝ
                    Showcase(
                      key: _invFormKey,
                      title: 'ክምችት መመዝገቢያ',
                      description: 'አዲስ የገቡ ምርቶችን ወይም ያለውን ክምችት እዚህ ይመዝግቡ',
                      child: _buildEntryForm(),
                    ),
                    const SizedBox(height: 25),
                    const Text(
                      "Transaction History",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black87,
                      ),
                    ),
                    const Divider(),
                    _buildStockList(),
                  ],
                ),
              ),
            ),
    );
  }

  // --- UI Widgets --- (ያልተለወጡ ግን mounted check የተጨመረባቸው)
  Widget _buildEntryForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<int>(
                  value: _selectedProductId,
                  isExpanded: true,
                  items: _availableProducts
                      .map(
                        (p) => DropdownMenuItem(
                          value: p['id'] as int,
                          child: Text(p['name']),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (mounted) {
                      setState(() {
                        _selectedProductId = v;
                        _selectedUnit = _availableProducts.firstWhere(
                          (p) => p['id'] == v,
                        )['unit'];
                      });
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: "Product",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 1,
                child: InkWell(
                  onTap: () async {
                    DateTime? p = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(2025),
                      lastDate: DateTime.now(),
                    );
                    if (p != null && mounted) setState(() => _selectedDate = p);
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: "Date",
                      border: OutlineInputBorder(),
                    ),
                    child: Text(DateFormat('dd/MM').format(_selectedDate)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _qtyController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: "Quantity ($_selectedUnit)",
              prefixIcon: const Icon(Icons.add_chart),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 15),
          ElevatedButton(
            onPressed: _saveStock,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5CB85C),
              minimumSize: const Size(double.infinity, 55),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              "Save Entry",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockList() {
    if (_allStocks.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40.0),
          child: Text("No records found", style: TextStyle(color: Colors.grey)),
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _allStocks.length,
      itemBuilder: (context, index) {
        final item = _allStocks[index];
        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.green.shade50,
              child: const Icon(
                Icons.inventory_2_outlined,
                color: Colors.green,
                size: 20,
              ),
            ),
            title: Text(
              item['name'],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(item['date']),
            trailing: Text(
              "${item['qty']}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }
}
