import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _products = [];
  final TextEditingController _serialController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _refreshProducts();
  }

  Future<void> _refreshProducts() async {
    final data = await _dbHelper.queryAllRows('products');
    setState(() {
      _products = data;
    });
  }

  Future<void> _addProduct() async {
    if (_formKey.currentState!.validate()) {
      final serial = _serialController.text.toUpperCase();
      await _dbHelper.insert('products', {
        'serial_number': serial,
      });
      
      // Subscribe to FCM topic
      await FirebaseMessaging.instance.subscribeToTopic('product_$serial');
      print('Subscribed to topic: product_$serial');

      _serialController.clear();
      if (!mounted) return;
      Navigator.of(context).pop();
      _refreshProducts();
    }
  }

  Future<void> _deleteProduct(Map<String, dynamic> product) async {
    final id = product['id'];
    final serial = product['serial_number'];

    // Unsubscribe from FCM topic
    await FirebaseMessaging.instance.unsubscribeFromTopic('product_$serial');
    print('Unsubscribed from topic: product_$serial');

    await _dbHelper.delete('products', id);
    _refreshProducts();
  }

  void _showAddProductDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Product'),
        content: Form(
          key: _formKey,
          child: TextFormField(
            controller: _serialController,
            decoration: const InputDecoration(
              hintText: '123-ABC-XYZ',
              labelText: 'Serial Number',
            ),
            textCapitalization: TextCapitalization.characters,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a serial number';
              }
              final RegExp regex = RegExp(r'^\d{3}-[A-Z]{3}-[A-Z]{3}$');
              if (!regex.hasMatch(value.toUpperCase())) {
                return 'Invalid format. Use 123-ABC-XYZ';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _addProduct,
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _products.isEmpty
          ? const Center(child: Text('No products added yet'))
          : ListView.builder(
              itemCount: _products.length,
              itemBuilder: (context, index) {
                final product = _products[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    leading: const Icon(Icons.qr_code),
                    title: Text(
                      product['serial_number'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteProduct(product),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddProductDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
