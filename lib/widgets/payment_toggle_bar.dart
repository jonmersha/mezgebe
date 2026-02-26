import 'package:flutter/material.dart';

class PaymentToggleBar extends StatelessWidget {
  final int currentFilter;
  final ValueChanged<int> onToggle;

  const PaymentToggleBar({
    super.key,
    required this.currentFilter,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final labels = ["ያልከፈሉ", "የከፈሉ", "ሁሉንም"];
    return Row(
      children: List.generate(3, (i) {
        bool active = currentFilter == i;
        return Expanded(
          child: InkWell(
            onTap: () => onToggle(i),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: active ? Colors.green : Colors.transparent,
                    width: 3,
                  ),
                ),
              ),
              child: Text(
                labels[i],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: active ? Colors.green : Colors.grey,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}