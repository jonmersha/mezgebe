import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../models/sale_model.dart';

class SaleTile extends StatelessWidget {
  final Sale sale;
  final VoidCallback onChanged;

  const SaleTile({super.key, required this.sale, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final statusColor = sale.isPaid ? Colors.green : Colors.red;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // የላይኛው ክፍል፡ ስም እና የድርጊት ቁልፍ
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: statusColor.withOpacity(0.1),
                      child: Text(
                        sale.customerName[0].toUpperCase(),
                        style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      sale.customerName,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                  ],
                ),
                _buildPopupMenu(context),
              ],
            ),
          ),

          const Divider(indent: 16, endIndent: 16, height: 20),

          // የታችኛው ክፍል፡ ዝርዝር መረጃ እና ዋጋ
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // የሽያጭ ዝርዝር
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoRow(Icons.shopping_bag_outlined, "${sale.productName} (${sale.quantity} ${sale.unit})"),
                    const SizedBox(height: 6),
                    _infoRow(Icons.calendar_today_outlined, sale.date),
                  ],
                ),

                // የገንዘብ መጠን
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "${sale.totalPrice.toStringAsFixed(2)} ብር",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        sale.isPaid ? "ተከፍሏል" : "ያልተከፈለ",
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ትናንሽ መረጃዎችን ከነ አዶአቸው ለማሳየት
  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey[600]),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(color: Colors.grey[700], fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildPopupMenu(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.grey),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (value) async {
        if (value == 'pay') {
          await DatabaseHelper.instance.updatePaymentStatus(sale.id!, !sale.isPaid);
          onChanged();
        } else if (value == 'delete') {
          _showDeleteDialog(context);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'pay',
          child: Row(
            children: [
              Icon(sale.isPaid ? Icons.undo : Icons.check_circle, size: 18),
              const SizedBox(width: 10),
              Text(sale.isPaid ? "እንደ አልተከፈለ" : "እንደ ተከፈለ"),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline, color: Colors.red, size: 18),
              const SizedBox(width: 10),
              Text("ሰርዝ", style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }

  // የመሰረዣ ማሳሰቢያ (ባለፈው የነበረው ተመሳሳይ ነው)
  Future<void> _showDeleteDialog(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("መዝገብ ይሰረዝ?"),
        content: Text("የ${sale.customerName}ን የ${sale.totalPrice} ብር መዝገብ ለመሰረዝ እርግጠኛ ነዎት?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ተመለስ")),
          TextButton(
            onPressed: () async {
              await DatabaseHelper.instance.deleteSale(sale.id!);
              Navigator.pop(context);
              onChanged();
            },
            child: const Text("ሰርዝ", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}