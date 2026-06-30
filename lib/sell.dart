
import 'package:database/history_page.dart';
import 'package:flutter/material.dart';
import 'cart_page.dart';

class B extends StatefulWidget {
  const B({super.key, required this.products});

  final List<Map<String, dynamic>> products;

  @override
  State<B> createState() => _BState();
}

class _BState extends State<B> {
  late List<Map<String, dynamic>> displayProducts;

  final TextEditingController searchController = TextEditingController();

  // productId -> quantity
  final Map<int, int> _cartQty = {};

  int get _totalItems => _cartQty.values.fold(0, (a, b) => a + b);

  @override
  void initState() {
    super.initState();
    displayProducts = List.from(widget.products);
  }

  void _sellProduct(int productId, Map<String, dynamic> product) {
    setState(() {
      _cartQty[productId] = (_cartQty[productId] ?? 0) + 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${product['name']?.toString() ?? 'Product'} sold. Qty: ${_cartQty[productId]}',
        ),
        duration: const Duration(milliseconds: 800),
      ),
    );
  }
  
  void _decreaseProduct(int ProductId){
    setState(() {
      if ((_cartQty[ProductId]?? 0)>0)
      {
        _cartQty[ProductId]=_cartQty[ProductId]! - 1 ;

        if(_cartQty[ProductId]==0)
        {_cartQty.remove(ProductId);
        }
    }
  });
  }

  void _searchProduct(String value) {
  setState(() {
    if (value.isEmpty) {
      displayProducts = List.from(widget.products);
    } else {
      displayProducts = widget.products.where((product) {
        return product["name"]
            .toString()
            .toLowerCase()
            .contains(value.toLowerCase());
      }).toList();
    }
  });
  }
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sell Products'),
        elevation: 4,

        actions: [
          IconButton(icon: const Icon(Icons.history),
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context)=> const HistoryPage(),),);
          },)
        ],

      ),


      body: Column(
             children: [
              Padding(padding: const EdgeInsets.all(10),
              child: TextField(
                controller: searchController,
                onChanged: _searchProduct,
                decoration: const InputDecoration(
                hintText: "Search Product...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                )
              ),),

              Expanded(child: displayProducts.isEmpty
                ? const Center(
                child: Text(
                "No Product Found",
                    style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    ),
                    ),
                    )
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: displayProducts.length,
                itemBuilder: (context, index) {
                final product = displayProducts[index];
                final id = product['id'] as int;
                final name = product['name']?.toString() ?? 'Unnamed product';
                final price = product['price']?.toString() ?? '0';
                final qty = _cartQty[id] ?? 0;

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: Theme.of(context).textTheme.titleLarge,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Price: ₹$price',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(onPressed: ()=>
                            _decreaseProduct(id),
                            icon: const
                            Icon(Icons.remove_circle,color:Colors.red),),

                            Padding(padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text("$qty",style: const TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),),

                            IconButton(onPressed: ()=>
                            _sellProduct(id,product),
                            icon: const
                            Icon(Icons.add_circle,color:Colors.green),),
                          ],
                        )

                        



                       ],
                     ),
                    ),
                  );
                 },
                ),
               )
             ],
            ),

            bottomNavigationBar: InkWell(
              onTap: () async {
             final result = await Navigator.push(
              context,
             MaterialPageRoute(
             builder: (context) => CartPage(
             products: widget.products,
             cartQty: _cartQty,
                  ),
                ),
              );

           if (result == true) {
           setState(() {
           _cartQty.clear();
           });

        ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(
            content: Text("Checkout Successful"),
            ),
           );
         }
        },

      child: Container(
        padding: const EdgeInsets.all(15),
        color: Colors.blue,
        child: Text(
          "🛒 TOTAL BUY : $_totalItems",
        textAlign: TextAlign.center,
        style: const TextStyle(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.bold,
          ),
         ),
        ),
      ),



    );
  }
}

