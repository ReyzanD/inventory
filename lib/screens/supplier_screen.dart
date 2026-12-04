import 'package:flutter/material.dart';
import '../models/supplier.dart';
import '../widgets/supplier/supplier_card.dart';
import '../widgets/supplier/supplier_form_dialog.dart';

class SupplierScreen extends StatefulWidget {
  const SupplierScreen({super.key});

  @override
  State<SupplierScreen> createState() => _SupplierScreenState();
}

class _SupplierScreenState extends State<SupplierScreen> {
  final List<Supplier> _suppliers = [];
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    // Filter suppliers based on search query
    List<Supplier> filteredSuppliers = _suppliers.where((supplier) {
      if (_searchQuery.isEmpty) return true;
      return supplier.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          supplier.contactName.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          supplier.email.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          supplier.phone.contains(_searchQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Suppliers'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to add supplier screen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SupplierFormDialog(),
            ),
          ).then((value) {
            // Refresh suppliers after adding/editing
            setState(() {});
          });
        },
        child: Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search suppliers...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          // Suppliers list
          Expanded(
            child: filteredSuppliers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.business, size: 80, color: Colors.grey[400]),
                        SizedBox(height: 16),
                        Text(
                          'No suppliers found',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Tap the + button to add your first supplier',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredSuppliers.length,
                    itemBuilder: (context, index) {
                      final supplier = filteredSuppliers[index];
                      return SupplierCard(
                        supplier: supplier,
                        onTap: () {
                          // Navigate to supplier details screen
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  SupplierDetailsScreen(supplier: supplier),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}


class SupplierDetailsScreen extends StatelessWidget {
  final Supplier supplier;

  const SupplierDetailsScreen({super.key, required this.supplier});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Supplier Details'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
            IconButton(
              icon: Icon(Icons.edit),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SupplierFormDialog(supplier: supplier),
                  ),
                ).then((value) {
                  if (!context.mounted) return;
                  if (value == true) {
                    // Refresh the screen if supplier was updated
                    Navigator.of(context).pop();
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) =>
                            SupplierDetailsScreen(supplier: supplier),
                      ),
                    );
                  }
                });
              },
            ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Theme.of(context).primaryColor,
                  child: Icon(Icons.business, color: Colors.white, size: 30),
                ),
                SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      supplier.name,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      supplier.isActive ? 'Active' : 'Inactive',
                      style: TextStyle(
                        color: supplier.isActive ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 32),
            Text(
              'Contact Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            _buildDetailItem('Contact Name', supplier.contactName),
            _buildDetailItem('Email', supplier.email),
            _buildDetailItem('Phone', supplier.phone),
            _buildDetailItem('Tax/VAT ID', supplier.taxId),
            SizedBox(height: 24),
            Text(
              'Address',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            _buildDetailItem('Street', supplier.address),
            _buildDetailItem('City', supplier.city),
            _buildDetailItem('Country', supplier.country),
            SizedBox(height: 24),
            Text(
              'Dates',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            _buildDetailItem(
              'Created',
              supplier.dateCreated.toString().split('.')[0],
            ),
            if (supplier.dateUpdated != null)
              _buildDetailItem(
                'Last Updated',
                supplier.dateUpdated!.toString().split('.')[0],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label: ',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
