import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:showcaseview/showcaseview.dart';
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

  final GlobalKey _cusKey = GlobalKey();
  final GlobalKey _prodKey = GlobalKey();
  final GlobalKey _qtyKey = GlobalKey();

  String? _selectedCustomer;
  int? _selectedProductId;
  String _unitLabel = "መጠን";

  double _currentUnitPrice = 0.0;
  double _totalDisplay = 0.0;

  bool _isPaid = false;
  DateTime _selectedDate = DateTime.now();

  List<String> _customers = [];
  List<Map<String, dynamic>> _products = [];

  // ዝርዝሩ መለወጡን ለ Flutter ለማሳወቅ የምንጠቀምበት ቁጥር
  int _dataVersion = 0;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _qtyController.addListener(_calculateTotal);
  }

  Future<void> _loadInitialData() async {
    final customerList = await DatabaseHelper.instance.getCustomers();
    final productList = await DatabaseHelper.instance.getProducts();

    if (!mounted) return;

    setState(() {
      _customers = customerList;
      _products = productList;
      // ዳታው በታደሰ ቁጥር ይህ ቁጥር ይጨምራል
      _dataVersion++;

      if (productList.isNotEmpty && _selectedProductId == null) {
        _selectedProductId = productList[0]['id'];
        _currentUnitPrice = productList[0]['price'];
        _unitLabel = "መጠን (${productList[0]['unit']})";
      }
    });
  }

  void _calculateTotal() {
    if (!mounted) return;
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
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  void _submit() async {
    if (_selectedCustomer == null ||
        _selectedProductId == null ||
        _qtyController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("እባክዎ ደንበኛ፣ ምርት እና መጠን በትክክል ያስገቡ")),
      );
      return;
    }

    await DatabaseHelper.instance.recordSale(
      _selectedCustomer!,
      _selectedProductId!,
      double.parse(_qtyController.text),
      _currentUnitPrice,
      _isPaid,
      DateFormat('yyyy-MM-dd').format(_selectedDate),
    );

    if (!mounted) return;

    widget.onSave();
    _qtyController.clear();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            CustomerLedgerScreen(customerName: _selectedCustomer!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. ደንበኛ መምረጫ
        Row(
          children: [
            Expanded(
              child: Showcase(
                key: _cusKey,
                title: 'ደንበኛ ይምረጡ',
                description: 'ሽያጩ የተከናወነለትን ደንበኛ እዚህ ይምረጡ',
                // ValueKey መጨመሩ ዝርዝሩ እንዲታደስ ያስገድደዋል
                child: _buildDropdown<String>(
                  key: ValueKey('customer_dropdown_$_dataVersion'),
                  label: "ደንበኛ",
                  value: _selectedCustomer,
                  items: _customers
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) {
                    if (mounted) setState(() => _selectedCustomer = val);
                  },
                  hint: "ደንበኛ ይምረጡ",
                ),
              ),
            ),
            const SizedBox(width: 8),
            _buildAddButton(Icons.person_add, () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RegisterCustomerScreen(),
                ),
              );
              // ከገጹ ሲመለስ ሁልጊዜ ዳታውን ያድሳል
              await _loadInitialData();
            }),
          ],
        ),

        const SizedBox(height: 16),

        // 2. ምርት መምረጫ
        Row(
          children: [
            Expanded(
              child: Showcase(
                key: _prodKey,
                title: 'ምርት ይምረጡ',
                description: 'የተሸጠውን ምርት እዚህ ይምረጡ',
                child: _buildDropdown<int>(
                  key: ValueKey('product_dropdown_$_dataVersion'),
                  label: "ምርት",
                  value: _selectedProductId,
                  items: _products
                      .map(
                        (p) => DropdownMenuItem(
                          value: p['id'] as int,
                          child: Text("${p['name']} (${p['price']} ብር)"),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (!mounted) return;
                    setState(() {
                      _selectedProductId = val;
                      final prod = _products.firstWhere((p) => p['id'] == val);
                      _currentUnitPrice = prod['price'];
                      _unitLabel = "መጠን (${prod['unit']})";
                      _calculateTotal();
                    });
                  },
                  hint: "ምርት ይምረጡ",
                ),
              ),
            ),
            const SizedBox(width: 8),
            _buildAddButton(Icons.add_business, () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ManageProductsScreen()),
              );
              await _loadInitialData();
            }),
          ],
        ),

        const SizedBox(height: 16),

        // 3. ቀን እና መጠን
        Row(
          children: [
            Expanded(child: _buildDateField()),
            const SizedBox(width: 12),
            Expanded(
              child: Showcase(
                key: _qtyKey,
                title: 'መጠን',
                description: 'የተሸጠውን ምርት መጠን እዚህ ያስገቡ',
                child: TextField(
                  controller: _qtyController,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: _unitLabel,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                ),
              ),
            ),
          ],
        ),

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
          title: const Text(
            "ክፍያ ተፈጽሟል?",
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          value: _isPaid,
          onChanged: (v) {
            if (mounted) setState(() => _isPaid = v);
          },
        ),

        const SizedBox(height: 12),

        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF5CB85C),
            minimumSize: const Size(double.infinity, 55),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            "መዝግብ እና ዝርዝር አሳይ",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // --- ረዳት ዊጄቶች ---
  Widget _buildDropdown<T>({
    Key? key, // Key እዚህ ጋር መጨመሩ ወሳኝ ነው
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required Function(T?) onChanged,
    required String hint,
  }) {
    return DropdownButtonFormField<T>(
      key: key,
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
            const Icon(
              Icons.calendar_month,
              color: Color(0xFF5CB85C),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              DateFormat('dd MM yyyy').format(_selectedDate),
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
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
      child: IconButton(
        icon: Icon(icon, color: const Color(0xFF5CB85C)),
        onPressed: onTap,
      ),
    );
  }

  @override
  void dispose() {
    _qtyController.removeListener(_calculateTotal);
    _qtyController.dispose();
    super.dispose();
  }
}
