import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/sale_model.dart';

class CustomerSaleCard extends StatelessWidget {
  final String customerName;
  final double totalAmount;
  final List<Sale> sales;
  final Function(Sale) onAction;

  const CustomerSaleCard({
    super.key,
    required this.customerName,
    required this.totalAmount,
    required this.sales,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: ExpansionTile(
        initiallyExpanded: true,
        title: Text(
          customerName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: Text(
          "${totalAmount.toStringAsFixed(1)} ብር",
          style: const TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 20,
              columns: const [
                DataColumn(label: Text('ቀን')),
                DataColumn(label: Text('ምርት')),
                DataColumn(label: Text('ድምር')),
                DataColumn(label: Text('ሁኔታ')),
                DataColumn(label: Text('update')),
              ],
              rows: sales
                  .map(
                    (sale) => DataRow(
                      cells: [
                        DataCell(
                          Text(
                            DateFormat(
                              'MM/dd/yy',
                            ).format(DateTime.parse(sale.date)),
                          ),
                        ),
                        DataCell(
                          Text(
                            "${sale.productName}\n(${sale.quantity}${sale.unit})",
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        DataCell(Text(sale.totalPrice.toStringAsFixed(1))),
                        DataCell(
                          sale.isPaid
                              ? Icon(Icons.check_circle)
                              : Icon(Icons.cancel, color: Colors.red),
                        ),
                        DataCell(
                          IconButton(
                            icon: const Icon(
                              Icons.login,
                              color: Colors.red,
                              size: 28,
                            ),
                            onPressed: () => onAction(sale),
                          ),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
