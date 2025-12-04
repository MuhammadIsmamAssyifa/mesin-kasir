import 'package:flutter/material.dart';
import 'package:ikan_bakar_pos/data/models/order_model.dart';
import 'package:provider/provider.dart';
import 'package:ikan_bakar_pos/presentation/providers/order_provider.dart';

class OrderTypeStep extends StatelessWidget {
  final Function() onNext;

  const OrderTypeStep({super.key, required this.onNext});

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pilih Jenis Order',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          // Order Type Cards
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.2,
            children: [
              _buildOrderTypeCard(
                context,
                type: OrderType.dineIn,
                icon: Icons.restaurant,
                title: 'Dine-in',
                subtitle: 'Makan di tempat',
                isSelected: orderProvider.selectedOrderType == OrderType.dineIn,
                onTap: () {
                  orderProvider.setOrderType(OrderType.dineIn);
                },
              ),

              _buildOrderTypeCard(
                context,
                type: OrderType.takeaway,
                icon: Icons.takeout_dining,
                title: 'Takeaway',
                subtitle: 'Bawa pulang',
                isSelected:
                    orderProvider.selectedOrderType == OrderType.takeaway,
                onTap: () {
                  orderProvider.setOrderType(OrderType.takeaway);
                },
              ),

              _buildOrderTypeCard(
                context,
                type: OrderType.delivery,
                icon: Icons.delivery_dining,
                title: 'Delivery',
                subtitle: 'Antar ke alamat',
                isSelected:
                    orderProvider.selectedOrderType == OrderType.delivery,
                onTap: () {
                  orderProvider.setOrderType(OrderType.delivery);
                },
              ),
            ],
          ),

          const SizedBox(height: 30),

          // Next Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: orderProvider.selectedOrderType != null
                  ? onNext
                  : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'LANJUT KE PESANAN',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderTypeCard(
    BuildContext context, {
    required OrderType type,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        color: isSelected
            ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
            : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 40,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.shade600,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Colors.black,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
