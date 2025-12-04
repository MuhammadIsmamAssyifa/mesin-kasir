import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ikan_bakar_pos/presentation/providers/order_provider.dart';
import 'package:ikan_bakar_pos/data/models/order_model.dart';

class CustomerInfoStep extends StatefulWidget {
  final Function() onCreateOrder;
  final Function() onBack;

  const CustomerInfoStep({
    super.key,
    required this.onCreateOrder,
    required this.onBack,
  });

  @override
  State<CustomerInfoStep> createState() => _CustomerInfoStepState();
}

class _CustomerInfoStepState extends State<CustomerInfoStep> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _guestCountController = TextEditingController(text: '1');
  final _tableController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    _nameController.text = orderProvider.customerName;
    _guestCountController.text = orderProvider.guestCount.toString();
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);
    final orderType = orderProvider.selectedOrderType;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Pelanggan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              // Nama Pelanggan
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Pelanggan',
                  hintText: 'Masukkan nama pelanggan',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama pelanggan harus diisi';
                  }
                  return null;
                },
                onChanged: (value) {
                  orderProvider.updateCustomerInfo(name: value);
                },
              ),

              const SizedBox(height: 20),

              // Conditional Fields berdasarkan Order Type
              if (orderType == OrderType.dineIn) ...[
                // Jumlah Tamu
                TextFormField(
                  controller: _guestCountController,
                  decoration: const InputDecoration(
                    labelText: 'Jumlah Tamu',
                    hintText: 'Masukkan jumlah tamu',
                    prefixIcon: Icon(Icons.people),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Jumlah tamu harus diisi';
                    }
                    final count = int.tryParse(value);
                    if (count == null || count <= 0) {
                      return 'Jumlah tamu harus lebih dari 0';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    final count = int.tryParse(value);
                    if (count != null) {
                      orderProvider.updateCustomerInfo(guestCount: count);
                    }
                  },
                ),

                const SizedBox(height: 16),

                // Nomor Meja (optional)
                TextFormField(
                  controller: _tableController,
                  decoration: const InputDecoration(
                    labelText: 'Nomor Meja (opsional)',
                    hintText: 'Contoh: 5, A3, dll',
                    prefixIcon: Icon(Icons.table_restaurant),
                  ),
                  onChanged: (value) {
                    orderProvider.updateCustomerInfo(tableNumber: value);
                  },
                ),
              ],

              if (orderType == OrderType.delivery) ...[
                // No. HP untuk Delivery
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'No. Handphone*',
                    hintText: '0812-3456-7890',
                    prefixIcon: Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'No. HP harus diisi untuk delivery';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    orderProvider.updateCustomerInfo(phone: value);
                  },
                ),

                const SizedBox(height: 16),

                // Alamat untuk Delivery
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Alamat Pengiriman',
                    hintText: 'Masukkan alamat lengkap',
                    prefixIcon: Icon(Icons.location_on),
                  ),
                  maxLines: 3,
                  onChanged: (value) {
                    orderProvider.updateCustomerInfo(address: value);
                  },
                ),
              ],

              if (orderType == OrderType.takeaway) ...[
                // No. HP untuk Takeaway (optional)
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'No. Handphone (opsional)',
                    hintText: '0812-3456-7890',
                    prefixIcon: Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.phone,
                  onChanged: (value) {
                    orderProvider.updateCustomerInfo(phone: value);
                  },
                ),
              ],

              const SizedBox(height: 30),

              // Order Summary
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ringkasan Order',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),

                      Text('Jenis: ${orderType?.displayName}'),
                      const SizedBox(height: 8),

                      Text(
                        'Jumlah Item: ${orderProvider.selectedItems.length}',
                      ),
                      const SizedBox(height: 8),

                      const Divider(),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Subtotal:'),
                          Text('Rp ${orderProvider.subtotal.toInt()}'),
                        ],
                      ),

                      if (orderType == OrderType.dineIn) ...[
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Service 10%:'),
                            Text('Rp ${orderProvider.serviceCharge.toInt()}'),
                          ],
                        ),
                      ],

                      const SizedBox(height: 8),
                      const Divider(),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'TOTAL',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Rp ${orderProvider.grandTotal.toInt()}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Create Order Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      widget.onCreateOrder();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.green,
                  ),
                  child: const Text(
                    'BUAT ORDER & PRINT',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _guestCountController.dispose();
    _tableController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }
}
