
import 'package:flutter/material.dart';

import 'database/database_helper.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => AddProductPageState();
}

class AddProductPageState extends State<AddProductPage> {
//op
TextEditingController nameController =
    TextEditingController();

TextEditingController priceController =
    TextEditingController();

//op

//op
Future<void> saveProduct() async {

  if (nameController.text.isEmpty ||
    priceController.text.isEmpty) {

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text("Please fill all fields"),
    ),
  );

  return;
}

  await DatabaseHelper().addProduct(
    nameController.text,
    int.parse(priceController.text),
  );

  Navigator.pop(context);
}
//op
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("ADD PRODUCT"),),
      body: Padding(
  padding: const EdgeInsets.all(16),

  child: SingleChildScrollView(
  child: Column(
    children: [

      TextField(
        controller: nameController,
        decoration: const InputDecoration(
          labelText: "Product Name",
        ),
      ),

      const SizedBox(height: 10),

      TextField(
        controller: priceController,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: "Price",
        ),
      ),

      const SizedBox(height: 20),

      ElevatedButton(
        onPressed: saveProduct,
        child: const Text("Save"),
      ),
    ],
  ),
),
      )
    );
  }
}

