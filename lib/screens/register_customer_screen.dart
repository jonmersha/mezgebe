import 'package:flutter/material.dart';
import '../data/database_helper.dart';

class RegisterCustomerScreen extends StatefulWidget {
  const RegisterCustomerScreen({super.key});

  @override
  _RegisterCustomerScreenState createState() => _RegisterCustomerScreenState();
}

class _RegisterCustomerScreenState extends State<RegisterCustomerScreen> {
  final _nameController = TextEditingController();
  List<String> _customerList = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  // ደንበኞችን ከዳታቤዝ መጫኛ
  Future<void> _loadCustomers() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final customers = await DatabaseHelper.instance.getCustomers();
    if (!mounted) return;
    setState(() {
      _customerList = customers;
      _isLoading = false;
    });
  }

  void _saveCustomer() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("እባክዎ የደንበኛውን ስም ያስገቡ")));
      return;
    }

    // 1. መረጃውን መመዝገብ
    await DatabaseHelper.instance.registerCustomer(name);

    if (!mounted) return;

    // 2. ስኬታማ መሆኑን ማሳወቅ
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("ደንበኛው በተሳካ ሁኔታ ተመዝግቧል!"),
        backgroundColor: Colors.green,
      ),
    );

    // 3. ወዲያውኑ ወደ ኋላ መመለስ (true ይዞ)
    // ይህ EntryForm ላይ ያለው Dropdown እንዲታደስ ያደርገዋል
    Navigator.pop(context, true);
  }

  void _deleteCustomer(String name) async {
    await DatabaseHelper.instance.deleteCustomer(name);
    _loadCustomers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("የደንበኞች ምዝገባ", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF5CB85C),
        iconTheme: const IconThemeData(color: Colors.white),
        // የኋሊት ቁልፍ ሲጫን ዳታው እንዲታደስ 'true' መላክ
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, true),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCustomers,
            tooltip: "ዝርዝሩን አድስ",
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "አዲስ ደንበኛ መዝግብ",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: _nameController,
                  textCapitalization:
                      TextCapitalization.words, // ስም ሲሆን ካፒታል እንዲጀምር
                  decoration: const InputDecoration(
                    labelText: "ሙሉ ስም",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(
                      Icons.person_add,
                      color: Color(0xFF5CB85C),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _saveCustomer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5CB85C),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      "ደንበኛ መዝግብ",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(thickness: 2),

          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadCustomers,
              color: const Color(0xFF5CB85C),
              child: _isLoading && _customerList.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : _customerList.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 100),
                        Center(child: Text("እስካሁን ምንም ደንበኛ አልተመዘገበም")),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 20),
                      itemCount: _customerList.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final customer = _customerList[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.grey[200],
                            child: Text(
                              customer.isNotEmpty
                                  ? customer[0].toUpperCase()
                                  : "?",
                            ),
                          ),
                          title: Text(customer),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                            ),
                            onPressed: () => _confirmDelete(customer),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(String customer) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("ደንበኛ ሰርዝ"),
        content: Text("$customer ን ከዝርዝር ውስጥ መሰረዝ ይፈልጋሉ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("አይ"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteCustomer(customer);
            },
            child: const Text("አዎ", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose(); // ሜሞሪ ሴፍቲ
    super.dispose();
  }
}
