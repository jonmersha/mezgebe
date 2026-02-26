import 'package:flutter/material.dart';

class CustomerFilterBar extends StatelessWidget {
  final List<String> customers;
  final String? selectedCustomer;
  final ValueChanged<String?> onChanged;

  const CustomerFilterBar({
    super.key,
    required this.customers,
    this.selectedCustomer,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF5CB85C),
      padding: const EdgeInsets.all(10),
      child: DropdownButtonFormField<String>(
        value: selectedCustomer,
        decoration: InputDecoration(
          fillColor: Colors.white,
          filled: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
        ),
        hint: const Text("ደንበኛ ይምረጡ"),
        items: customers.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
        onChanged: onChanged,
      ),
    );
  }
}