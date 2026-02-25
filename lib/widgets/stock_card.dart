import 'package:flutter/material.dart';

class StockCard extends StatelessWidget {
  final String label;
  final String amount;

  const StockCard({super.key, required this.label, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        // የጥላው መጠን እንዲቀንስ ተደርጓል (ይበልጥ ዘመናዊ እንዲሆን)
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4)
          )
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    label,
                    style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                        fontWeight: FontWeight.w500
                    )
                ),
                const SizedBox(height: 5),
                Text(
                    amount,
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF5CB85C),
                        letterSpacing: 0.5
                    )
                ),
              ]
          ),
          // የመጋዘን ምልክት (Icon)
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF5CB85C).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
                Icons.inventory_2_outlined,
                size: 32,
                color: Color(0xFF5CB85C)
            ),
          ),
        ],
      ),
    );
  }
}