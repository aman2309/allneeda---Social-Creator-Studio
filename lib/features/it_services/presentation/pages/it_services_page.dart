import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/widgets/error/error_widget.dart';
import '../../../../core/widgets/loaders/loading_indicator.dart';
import '../../../../core/widgets/empty/empty_state_widget.dart';
import '../providers/it_services_provider.dart';

/// IT services page
class ItServicesPage extends StatelessWidget {
  const ItServicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('IT Services'),
      ),
      body: Consumer<ItServicesProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: LoadingIndicator());
          }

          if (provider.error != null) {
            return AppErrorWidget(
              failure: provider.error!,
              onRetry: () => provider.loadItServices(),
            );
          }

          if (provider.itServices.isEmpty) {
            return const EmptyStateWidget(
              message: 'No IT services available',
            );
          }

          return ListView.builder(
            itemCount: provider.itServices.length,
            itemBuilder: (context, index) {
              final service = provider.itServices[index];
              return ListTile(
                title: Text(service.name),
                subtitle: Text(service.description),
              );
            },
          );
        },
      ),
    );
  }
}

