import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../domain/entities/it_service.dart';

/// IT service card widget
class ItServiceCard extends StatelessWidget {
  const ItServiceCard({
    super.key,
    required this.service,
    this.onTap,
  });

  final ItService service;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                service.name,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: 8.h),
              Text(
                service.description,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (service.price != null) ...[
                SizedBox(height: 8.h),
                Text(
                  '\$${service.price!.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
              if (service.serviceType != null) ...[
                SizedBox(height: 4.h),
                Text(
                  'Type: ${service.serviceType}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

