import 'package:flutter/material.dart';

class HistoryDetailsPage extends StatelessWidget {

  final Map<String, dynamic> history;

  const HistoryDetailsPage({
    super.key,
    required this.history,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bill Details"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

             Text(
               "Bill No : ${history["id"]}",
              style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
                ),
              ),

            Text(
              "Customer : ${history["customerName"]}",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              "Mobile : ${history["mobileNumber"]}",
            ),

            const SizedBox(height: 10),

            Text(
              "Date : ${history["date"]}",
            ),

            const Divider(),

            Text(
              "Grand Total : ₹${history["grandTotal"]}",
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),

          ],
        ),
      ),
    );
  }
}