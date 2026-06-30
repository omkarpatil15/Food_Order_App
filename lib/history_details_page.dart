import 'package:flutter/material.dart';
import 'database/database_helper.dart';
// import 'history_page.dart';


class HistoryDetailsPage extends StatefulWidget {

  final Map<String, dynamic> history;

  const HistoryDetailsPage({
    super.key,
    required this.history,
  });

  @override
  State<HistoryDetailsPage> createState() => _HistoryDetailsPageState();
}

class _HistoryDetailsPageState extends State<HistoryDetailsPage> {

late Future<List<Map<String, dynamic>>> itemsFuture;

@override
void initState() {
  super.initState();

  itemsFuture = DatabaseHelper().getHistoryItems(
    widget.history["id"],
  );
}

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
               "Bill No : ${widget.history["id"]}",
              style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
                ),
              ),

            Text(
              "Customer : ${widget.history["customerName"]}",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              "Mobile : ${widget.history["mobileNumber"]}",
            ),

            const SizedBox(height: 10),

            Text(
              "Date : ${widget.history["date"]}",
            ),

            const Divider(),

            Text(
              "Grand Total : ₹${widget.history["grandTotal"]}",
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),


            const SizedBox(height: 20),

              const Text(
               "Products",
                     style: TextStyle(
                   fontSize: 20,
                    fontWeight: FontWeight.bold,
                    ),
                  ),

                const SizedBox(height: 10),

                Expanded(
                  child: FutureBuilder<List<Map<String, dynamic>>>(
                   future: itemsFuture,
                   builder: (context, snapshot) {

                   if (!snapshot.hasData) {
                    return const Center(
                    child: CircularProgressIndicator(),
                       );
                          }

                final items = snapshot.data!;

                    return ListView.builder(
                       itemCount: items.length,
                       itemBuilder: (context, index) {

          final item = items[index];

          return Card(
            child: ListTile(
              title: Text(item["productName"]),

              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text("Price : ₹${item["price"]}"),

                  Text("Qty : ${item["quantity"]}"),

                  Text(
                    "Total : ₹${item["total"]}",
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  ],
                 ),

                 
                  ),
                 );
                  },
                   );
                  },
                ),
              ),

          ],
        ),
      ),
    );
  }
}
