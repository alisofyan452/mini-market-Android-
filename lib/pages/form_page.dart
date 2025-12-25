import 'package:flutter/material.dart';
import '../database/database_helper.dart';

/// =======================
/// HALAMAN LIST PRODUK
/// =======================
class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  List<Map<String, dynamic>> products = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    final data = await DatabaseHelper.instance.getProducts();
    setState(() {
      products = data;
    });
  }

  Future<void> goToForm({Map<String, dynamic>? product}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormPage(product: product),
      ),
    );

    if (result == true) {
      print('RELOAD DATA SETELAH INSERT / UPDATE');
      loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mini Market')),
      body: ListView.builder(
        itemCount: products.length,
        itemBuilder: (context, index) {
          final item = products[index];
          return ListTile(
            title: Text(item['name']),
            subtitle: Text('Harga: ${item['price']} | Stok: ${item['stock']}'),
            trailing: IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => goToForm(product: item),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => goToForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// =======================
/// HALAMAN FORM (INSERT / EDIT)
/// =======================
class FormPage extends StatefulWidget {
  final Map<String, dynamic>? product;
  const FormPage({super.key, this.product});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();

  @override
  void initState() {
    super.initState();

    if (widget.product != null) {
      nameController.text = widget.product!['name'];
      priceController.text = widget.product!['price'].toString();
      stockController.text = widget.product!['stock'].toString();
    }
  }

  void saveData() async {
    print('TOMBOL SIMPAN DIKLIK');

    final data = {
      'name': nameController.text,
      'price': int.parse(priceController.text),
      'stock': int.parse(stockController.text),
    };

    if (widget.product == null) {
      await DatabaseHelper.instance.insertProduct(data);
      print('DATA BERHASIL DI-INSERT');
    } else {
      await DatabaseHelper.instance.updateProduct(
        data,
        widget.product!['id'],
      );
      print('DATA BERHASIL DI-UPDATE');
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? 'Tambah Produk' : 'Edit Produk'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nama Produk'),
            ),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: 'Harga'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: stockController,
              decoration: const InputDecoration(labelText: 'Stok'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveData,
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
