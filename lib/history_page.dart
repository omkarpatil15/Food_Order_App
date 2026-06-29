import 'package:flutter/material.dart';
import 'database/database_helper.dart';
import 'history_details_page.dart';



class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}


class _HistoryPageState extends State<HistoryPage> {

Future<List<Map<String, dynamic>>>? historyFuture;

  @override
void initState() {
  super.initState();
  historyFuture = DatabaseHelper().getHistory();
}
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(

        appBar: AppBar(title: const Text("History"),),

      body: FutureBuilder<List<Map<String, dynamic>>>(
         future: historyFuture,
          builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
           }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
           return const Center(
             child: Text("No History Found"),
              );
            }

            final history = snapshot.data!;

            return ListView.builder(
             itemCount: history.length,
             itemBuilder: (context, index) {

            final item = history[index];

            return Card(
              margin: const EdgeInsets.all(10),
              child: 
              ListTile(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context)=> HistoryDetailsPage(history: item,),),);
                },
              title: Text(item["customerName"] ?? ""),
              subtitle: Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
                 Text("Mobile : ${item["mobileNumber"]}"),
                 Text("Grand Total : ₹${item["grandTotal"]}"),
                 Text("Date : ${item["date"]}"),
                ],
              ),
          ),
        );
      },
    );
  },
),

    );
  }
}