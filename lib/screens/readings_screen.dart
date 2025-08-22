import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:intl/intl.dart';
import '../providers/electricity_provider.dart';
import '../models/meter_reading.dart';
import '../utils/constants.dart';

class ReadingsScreen extends StatefulWidget {
  const ReadingsScreen({super.key});

  @override
  State<ReadingsScreen> createState() => _ReadingsScreenState();
}

class _ReadingsScreenState extends State<ReadingsScreen> {
  String _selectedPeriod = 'all';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meter Readings'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _selectedPeriod = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'all',
                child: Text('All Time'),
              ),
              const PopupMenuItem(
                value: 'week',
                child: Text('This Week'),
              ),
              const PopupMenuItem(
                value: 'month',
                child: Text('This Month'),
              ),
              const PopupMenuItem(
                value: 'year',
                child: Text('This Year'),
              ),
            ],
            child: const Padding(
              padding: EdgeInsets.all(AppConstants.paddingMedium),
              child: Icon(Icons.filter_list),
            ),
          ),
        ],
      ),
      body: Consumer<ElectricityProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppConstants.errorColor,
                  ),
                  const SizedBox(height: AppConstants.paddingMedium),
                  Text(
                    'Error loading readings',
                    style: AppConstants.subheadingStyle,
                  ),
                  const SizedBox(height: AppConstants.paddingSmall),
                  Text(
                    provider.error!,
                    style: AppConstants.captionStyle,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppConstants.paddingMedium),
                  ElevatedButton(
                    onPressed: () => provider.loadReadings(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final readings = _getFilteredReadings(provider);

          if (readings.isEmpty) {
            return _buildEmptyState();
          }

          return AnimationLimiter(
            child: ListView.builder(
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              itemCount: readings.length,
              itemBuilder: (context, index) {
                return AnimationConfiguration.staggeredList(
                  position: index,
                  duration: AppConstants.animationDuration,
                  child: SlideAnimation(
                    verticalOffset: 50.0,
                    child: FadeInAnimation(
                      child: _buildReadingCard(readings[index], provider),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: Colors.grey.withOpacity(0.5),
          ),
          const SizedBox(height: AppConstants.paddingMedium),
          Text(
            'No readings yet',
            style: AppConstants.subheadingStyle,
          ),
          const SizedBox(height: AppConstants.paddingSmall),
          Text(
            'Add your first meter reading to get started',
            style: AppConstants.captionStyle,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildReadingCard(MeterReading reading, ElectricityProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppConstants.paddingMedium),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: reading.isPhotoReading 
                ? AppConstants.primaryColor.withOpacity(0.1)
                : AppConstants.successColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          ),
          child: Icon(
            reading.isPhotoReading ? Icons.camera_alt : Icons.edit,
            color: reading.isPhotoReading 
                ? AppConstants.primaryColor
                : AppConstants.successColor,
          ),
        ),
        title: Row(
          children: [
            Text(
              '${reading.reading.toStringAsFixed(2)} kW',
              style: AppConstants.bodyStyle.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            if (reading.isPhotoReading) ...[
              const SizedBox(width: AppConstants.paddingSmall),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppConstants.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'OCR',
                  style: AppConstants.captionStyle.copyWith(
                    fontSize: 10,
                    color: AppConstants.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              DateFormat('dd MMM yyyy, HH:mm').format(reading.date),
              style: AppConstants.captionStyle,
            ),
            if (reading.cost != null) ...[
              const SizedBox(height: 4),
              Text(
                'Cost: ${provider.formatCurrency(reading.cost!)}',
                style: AppConstants.captionStyle.copyWith(
                  color: AppConstants.successColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (reading.notes != null && reading.notes!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                reading.notes!,
                style: AppConstants.captionStyle.copyWith(
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleMenuAction(value, reading, provider),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 16),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 16, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
          child: const Icon(Icons.more_vert),
        ),
      ),
    );
  }

  List<MeterReading> _getFilteredReadings(ElectricityProvider provider) {
    final allReadings = provider.readings;
    
    switch (_selectedPeriod) {
      case 'week':
        final weekAgo = DateTime.now().subtract(const Duration(days: 7));
        return allReadings.where((r) => r.date.isAfter(weekAgo)).toList();
      case 'month':
        final monthAgo = DateTime.now().subtract(const Duration(days: 30));
        return allReadings.where((r) => r.date.isAfter(monthAgo)).toList();
      case 'year':
        final yearAgo = DateTime.now().subtract(const Duration(days: 365));
        return allReadings.where((r) => r.date.isAfter(yearAgo)).toList();
      default:
        return allReadings;
    }
  }

  void _handleMenuAction(String action, MeterReading reading, ElectricityProvider provider) {
    switch (action) {
      case 'edit':
        _showEditDialog(reading, provider);
        break;
      case 'delete':
        _showDeleteDialog(reading, provider);
        break;
    }
  }

  void _showEditDialog(MeterReading reading, ElectricityProvider provider) {
    final readingController = TextEditingController(
      text: reading.reading.toString(),
    );
    final notesController = TextEditingController(
      text: reading.notes ?? '',
    );
    DateTime selectedDate = reading.date;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Reading'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: readingController,
              decoration: const InputDecoration(
                labelText: 'Meter Reading (kW)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            ListTile(
              title: const Text('Date'),
              subtitle: Text(DateFormat('dd/MM/yyyy HH:mm').format(selectedDate)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(selectedDate),
                  );
                  if (time != null) {
                    setState(() {
                      selectedDate = DateTime(
                        date.year,
                        date.month,
                        date.day,
                        time.hour,
                        time.minute,
                      );
                    });
                  }
                }
              },
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newReading = double.tryParse(readingController.text);
              if (newReading != null) {
                final updatedReading = reading.copyWith(
                  reading: newReading,
                  date: selectedDate,
                  notes: notesController.text.isEmpty ? null : notesController.text,
                );
                
                final success = await provider.updateReading(updatedReading);
                if (success && mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Reading updated successfully'),
                      backgroundColor: AppConstants.successColor,
                    ),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(MeterReading reading, ElectricityProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Reading'),
        content: Text(
          'Are you sure you want to delete the reading of ${reading.reading.toStringAsFixed(2)} kW from ${DateFormat('dd/MM/yyyy').format(reading.date)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await provider.deleteReading(reading.id!);
              if (success && mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Reading deleted successfully'),
                    backgroundColor: AppConstants.successColor,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.errorColor,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
