import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/widgets/error/error_widget.dart';
import '../../../../core/widgets/loaders/loading_indicator.dart';
import '../../../../core/widgets/empty/empty_state_widget.dart';
import '../providers/food_provider.dart';

/// Food page
class FoodPage extends StatelessWidget {
  const FoodPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food'),
      ),
      body: Consumer<FoodProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: LoadingIndicator());
          }

          if (provider.error != null) {
            return AppErrorWidget(
              failure: provider.error!,
              onRetry: () => provider.loadFoodItems(),
            );
          }

          if (provider.foodItems.isEmpty) {
            return const EmptyStateWidget(
              message: 'No food items available',
            );
          }

          return ListView.builder(
            itemCount: provider.foodItems.length,
            itemBuilder: (context, index) {
              final item = provider.foodItems[index];
              return ListTile(
                title: Text(item.name),
                subtitle: Text(item.description),
                trailing: Text('\$${item.price.toStringAsFixed(2)}'),
              );
            },
          );
        },
      ),
    );
  }
}

