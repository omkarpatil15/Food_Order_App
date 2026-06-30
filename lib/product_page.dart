

import 'package:database/database/database_helper.dart';
import 'package:flutter/material.dart';

class A extends StatefulWidget {

  const A({super.key});

  @override
  State<A> createState() => _AState();
}

class _AState extends State<A> {
  Future<List<Map<String, dynamic>>>? _productsFuture;

  final TextEditingController _searchController = TextEditingController();

   String searchText = "";

  @override
  void initState() {
    super.initState();
    _refreshProducts();
  }

  Future<void> _refreshProducts() async {
    if(!mounted) return;
    setState(() {
      _productsFuture = DatabaseHelper().getProducts(clearCache: true);
    });
    await _productsFuture;
  }

  Future<void> _deleteProduct(int id) async {
    await DatabaseHelper().deleteProduct(id);
    await _refreshProducts();
  }

  Future<void> _showAddProductDialog() async {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    
    try {
      final productData = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setStateDialog) {
              return AlertDialog(
                title: const Text('Add Product'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Name',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'Price',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),

                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      Navigator.of(context).pop();
                    },
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final name = nameController.text.trim();
                      final price = int.tryParse(priceController.text.trim()) ?? 0;
                      if (name.isEmpty || price <= 0) {
                        final messenger=ScaffoldMessenger.of(context);
                        messenger.showSnackBar(
                          const SnackBar(content: Text('Enter valid name and price')),
                        );
                        return;
                      }

                      Navigator.of(context).pop({
                        'name': name,
                        'price': price,
                        'image': '',
                      });

                    },
                    child: const Text('Save'),
                  ),
                ],
              );
            },
          );
        },
      );

      if (productData != null) {
        await DatabaseHelper().addProduct(
          productData['name'] as String,
          productData['price'] as int,
          
        );
        await _refreshProducts();
      }
    } finally {
      // nameController.dispose();
      // priceController.dispose();
    }
  }

  Future<void> _showEditProductDialog(Map<String, dynamic> product) async {
    final nameController = TextEditingController(text: product['name']?.toString() ?? '');
    final priceController = TextEditingController(text: product['price']?.toString() ?? '');
    

    try {
      final updated = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setStateDialog) {
              return AlertDialog(
                title: const Text('Edit Product'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Name',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'Price',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Image picker removed: keep existing image value as-is.
                      // To remove images entirely, set imageBase64 = '' before saving.

                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final name = nameController.text.trim();
                      final price = int.tryParse(priceController.text.trim()) ?? 0;
                      if (name.isEmpty || price <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Enter valid name and price')),
                        );
                        return;
                      }

                      Navigator.of(context).pop({
                        'id': product['id'],
                        'name': name,
                        'price': price,
                        'image': '',
                      });

                    },
                    child: const Text('Update'),
                  ),
                ],
              );
            },
          );
        },
      );

      if (updated != null) {
        await DatabaseHelper().updateProduct(
          updated['id'] as int,
          updated['name'] as String,
          updated['price'] as int,
          
        );
        await _refreshProducts();
      }
    } finally {
      // nameController.dispose();
      // priceController.dispose();
    }
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(product['name']?.toString() ?? 'Unnamed'),
        subtitle: Text('Price: ₹${product['price'] ?? 0}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, size: 20),
              tooltip: 'Edit',
              onPressed: () => _showEditProductDialog(product),
            ),
            IconButton(
              icon: const Icon(Icons.delete, size: 20, color: Colors.red),
              tooltip: 'Delete',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete Product'),
                    content: const Text('Are you sure you want to delete this product?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _deleteProduct(product['id'] as int);
                        },
                        child: const Text('Delete', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        centerTitle: true,
      ),
      body: Column(
  children: [

    Padding(
      padding: const EdgeInsets.all(10),
      child: TextField(
        controller: _searchController,
        decoration: const InputDecoration(
          hintText: "Search Product",
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(),
        ),
        onChanged: (value) {
          setState(() {
            searchText = value;
          });
        },
      ),
    ),

    Expanded(
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final products = snapshot.data ?? [];

          final filteredProducts = products.where((product) {
          final name = product["name"].toString().toLowerCase();

           return name.contains(searchText.toLowerCase());
            }).toList();


          if (products.isEmpty) {
            return const Center(child: Text('No products found.'));
          }
          if (filteredProducts.isEmpty) {
              return const Center(
             child: Text(
               "No Product Found",
              style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
                ),
                ),
                );
          }

          return RefreshIndicator(
            onRefresh: _refreshProducts,
            child: ListView.builder(
              itemCount: filteredProducts.length,
              itemBuilder: (context, index) {
                return _buildProductCard(filteredProducts[index]);
              },
            ),
            );
           },
          ),
        )
       ]
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddProductDialog,
        child: const Icon(Icons.add),
      ),
      );
  }
}




// import 'package:flutter/material.dart';
// import 'database/database_helper.dart';
// import 'model/product.dart';


// class ProductPage extends StatefulWidget {
//   const ProductPage({super.key});

//   @override
//   State<ProductPage> createState() => _ProductPageState();
  
// }

// class _ProductPageState extends State<ProductPage> {

  
//   List<Map<String, dynamic>> products = [];
//   //op
//   Future<void> loadProducts() async {
//   products = await DatabaseHelper().getProducts(
//     clearCache: true,
//   );

//   setState(() {});
// }
//   //op
//   @override
// void initState() {
//   super.initState();
//   loadProducts();
// }


//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//   appBar: AppBar(title: const Text("Products"),),

//   body: ListView.builder(
//   itemCount: products.length,

//   itemBuilder: (context, index) {

//     final product = products[index];

//     return Card(
//       margin: const EdgeInsets.all(10),

//       child: ListTile(
//         title: Text(
//           product['name'],
//         ),

//         subtitle: Text(
//           "₹${product['price']}",
//         ),
//       ),
//     );
//   },
// ),


// );
//   }
// }