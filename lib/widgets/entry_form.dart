import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/database_helper.dart';
import '../screens/customer_ledger_screen.dart';
import '../screens/manage_product_screen.dart';
import '../screens/register_customer_screen.dart';

class EntryForm extends StatefulWidget {
  final VoidCallback onSave;
  const EntryForm({super.key, required this.onSave});

  @override
  _EntryFormState createState() => _EntryFormState();
}

class _EntryFormState extends State<EntryForm> {
  final _qtyController = TextEditingController();

  String? _selectedCustomer;
  int? _selectedProductId;
  String _unitLabel = "መጠን";

  double _currentUnitPrice = 0.0; // ለስሌት የሚያገለግል
  double _totalDisplay = 0.0;     // ለ UI ማሳያ

  bool _isPaid = false;
  DateTime _selectedDate = DateTime.now();

  List<String> _customers = [];
  List<Map<String, dynamic>> _products = [];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    // መጠኑ ሲቀየር ሂሳቡን እንዲያሰላ Listener እንጨምራለን
    _qtyController.addListener(_calculateTotal);
  }

  void _loadInitialData() async {
    final customerList = await DatabaseHelper.instance.getCustomers();
    final productList = await DatabaseHelper.instance.getProducts();

    setState(() {
      _customers = customerList;
      _products = productList;

      if (productList.isNotEmpty && _selectedProductId == null) {
        _selectedProductId = productList[0]['id'];
        _currentUnitPrice = productList[0]['price'];
        _unitLabel = "መጠን (${productList[0]['unit']})";
      }
    });
  }

  // ጠቅላላ ሂሳብ ስሌት
  void _calculateTotal() {
    final qty = double.tryParse(_qtyController.text) ?? 0.0;
    setState(() {
      _totalDisplay = qty * _currentUnitPrice;
    });
  }

  void _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _submit() async {
    if (_selectedCustomer == null || _selectedProductId == null || _qtyController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("እባክዎ ደንበኛ፣ ምርት እና መጠን በትክክል ያስገቡ")),
      );
      return;
    }

    // አዲሱን recordSale እንጠቀማለን (unit_priceን ይጨምራል)
    await DatabaseHelper.instance.recordSale(
      _selectedCustomer!,
      _selectedProductId!,
      double.parse(_qtyController.text),
      _currentUnitPrice, // ዋጋውን እንልካለን
      _isPaid,
      DateFormat('yyyy-MM-dd').format(_selectedDate),
    );

    widget.onSave();
    _qtyController.clear();

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CustomerLedgerScreen(customerName: _selectedCustomer!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. ደንበኛ መምረጫ
          Row(
            children: [
              Expanded(
                child: _buildDropdown<String>(
                  label: "ደንበኛ",
                  value: _selectedCustomer,
                  items: _customers.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (val) => setState(() => _selectedCustomer = val),
                  hint: "ደንበኛ ይምረጡ",
                ),
              ),
              const SizedBox(width: 8),
              _buildAddButton(Icons.person_add, () async {
                final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => RegisterCustomerScreen()));
                if (result == true) _loadInitialData();
              }),
            ],
          ),

          const SizedBox(height: 16),

          // 2. ምርት መምረጫ
          Row(
            children: [
              Expanded(
                child: _buildDropdown<int>(
                  label: "ምርት",
                  value: _selectedProductId,
                  items: _products.map((p) => DropdownMenuItem(
                      value: p['id'] as int,
                      child: Text("${p['name']} (${p['price']} ብር)")
                  )).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedProductId = val;
                      final prod = _products.firstWhere((p) => p['id'] == val);
                      _currentUnitPrice = prod['price'];
                      _unitLabel = "መጠን (${prod['unit']})";
                      _calculateTotal(); // ምርቱ ሲቀየር ሂሳቡን እንደገና አሰላ
                    });
                  },
                  hint: "ምርት ይምረጡ",
                ),
              ),
              const SizedBox(width: 8),
              _buildAddButton(Icons.add_business, () async {
                await Navigator.push(context, MaterialPageRoute(builder: (context) => ManageProductsScreen()));
                _loadInitialData();
              }),
            ],
          ),

          const SizedBox(height: 16),

          // 3. ቀን እና መጠን
          Row(
            children: [
              Expanded(
                child: _buildDateField(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _qtyController,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: _unitLabel,
                    labelStyle: const TextStyle(fontSize: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                ),
              ),
            ],
          ),

          // 4. የቀጥታ ሂሳብ ማሳያ (Live Total)
          if (_totalDisplay > 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  "ጠቅላላ ሂሳብ፡ ${_totalDisplay.toStringAsFixed(2)} ብር",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF5CB85C),
                  ),
                ),
              ),
            ),

          SwitchListTile(
            activeColor: const Color(0xFF5CB85C),
            contentPadding: EdgeInsets.zero,
            title: const Text("ክፍያ ተፈጽሟል?", style: TextStyle(fontWeight: FontWeight.w600)),
            value: _isPaid,
            onChanged: (v) => setState(() => _isPaid = v),
          ),

          const SizedBox(height: 12),

          ElevatedButton(
            onPressed: _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5CB85C),
              minimumSize: const Size(double.infinity, 55),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("መዝግብ እና ዝርዝር አሳይ",
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // --- ረዳት ዊጄቶች ---

  Widget _buildDropdown<T>({required String label, required T? value, required List<DropdownMenuItem<T>> items, required Function(T?) onChanged, required String hint}) {
    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      hint: Text(hint),
      items: items,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  Widget _buildDateField() {
    return InkWell(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_month, color: Color(0xFF5CB85C), size: 20),
            const SizedBox(width: 8),
            Text(DateFormat('dd MMM yyyy').format(_selectedDate), style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButton(IconData icon, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF5CB85C).withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(icon: Icon(icon, color: const Color(0xFF5CB85C)), onPressed: onTap),
    );
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }
}