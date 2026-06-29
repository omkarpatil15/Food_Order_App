import 'package:flutter/material.dart';
import 'package:database/database/database_helper.dart';



class CartPage extends StatefulWidget {
  final List<Map<String, dynamic>> products;
  final Map<int, int> cartQty;

  const CartPage({
    super.key,
    required this.products,
    required this.cartQty,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {

  int getGrandTotal() {
  int total = 0;

  for (var product in widget.products) {
    int id = product['id'];
    int qty = widget.cartQty[id] ?? 0;
    int price = product['price'];

    total += price * qty;
  }
  return total;
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
  appBar: AppBar(title: Text("CART"),),

  body: ListView.builder(

     itemCount: widget.products.length,
     itemBuilder: (context, index) {
    final product = widget.products[index];
    final id = product['id'] as int;
    final qty = widget.cartQty[id] ?? 0;

    if (qty == 0) {
      return const SizedBox();
    }

    return Card(
      margin: const EdgeInsets.all(10),
      child: ListTile(
          title: Text(product['name']),
            subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                     Text("Price: ₹${product['price']}"),
                     Text("Qty: $qty"),
                     Text(
                          "Total: ₹${(product['price'] as int) * qty}",
                          style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                            ),
                         ),
                           ],
                           ),
                     ),
              );
      },
      ),

      bottomNavigationBar: Container(
          padding: const EdgeInsets.all(16),
            child: Column(
            mainAxisSize: MainAxisSize.min,
          children: [
           Text(
            "Grand Total : ₹${getGrandTotal()}",
               style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.red,
                ),
              ),
          const SizedBox(height: 15),

          SizedBox(
               width: double.infinity,
               
              child: ElevatedButton(
              onPressed: () async {
                final nameController = TextEditingController();
                final mobileController = TextEditingController();

                  await showDialog(
                      context: context,
                      builder: (context) {
                      return AlertDialog(
                   title: const Text("Customer Details"),

                  content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                      labelText: "Customer Name",
                        ),
                      ),

                     const SizedBox(height: 10),

                    TextField(
                      controller: mobileController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                      labelText: "Mobile Number",
                         ),
                       ),

                    ],
                  ),

                  actions: [
                    TextButton(
                      onPressed: () {
                      Navigator.pop(context);
                      },
                      child: const Text("Cancel"),
                      ),

                    ElevatedButton(
                       onPressed: () async {
                       final historyId = await DatabaseHelper().addHistory(
                      nameController.text,
                      mobileController.text,
                      getGrandTotal(),
                      DateTime.now().toString(),
                      );

                      for (var product in widget.products) {

                         int id = product['id'];
                         int qty = widget.cartQty[id] ?? 0;

                        if (qty > 0) {

                          await DatabaseHelper().addHistoryItem(
                              historyId,
                              product['name'],
                              product['price'],
                              qty,
                              product['price'] * qty,
                            );
                           }
                      }
                       Navigator.pop(context);
                       Navigator.pop(context,true);
                    },
                      child: const Text("Save"),
                      ),


                    ],
                  );
                 },
                );
                },
              child: const Text("Checkout"),
              ),
            ),

            ],
           ),
       ),

    );
  }
}