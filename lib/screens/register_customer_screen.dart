import 'package:flutter/material.dart';
import '../data/database_helper.dart';

class RegisterCustomerScreen extends StatefulWidget {
  @override
  _RegisterCustomerScreenState createState() => _RegisterCustomerScreenState();
}

class _RegisterCustomerScreenState extends State<RegisterCustomerScreen> {
  final _nameController = TextEditingController();

  void _saveCustomer() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("እባክዎ የደንበኛውን ስም ያስገቡ")),
      );
      return;
    }

    await DatabaseHelper.instance.registerCustomer(name);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("ደንበኛው በተሳካ ሁኔታ ተመዝግቧል!")),
      );
      // 'true' መመለሱ በመነሻ ገጹ ላይ ያለው ዝርዝር ወዲያው እንዲታደስ (refresh) ያደርገዋል
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("አዲስ ደንበኛ", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF5CB85C),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "የደንበኛ መረጃ",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "ሙሉ ስም",
                hintText: "ለምሳሌ፦ አበበ ባልቻ",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_add, color: Color(0xFF5CB85C)),
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveCustomer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5CB85C),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text(
                  "ደንበኛ መዝግብ",
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}