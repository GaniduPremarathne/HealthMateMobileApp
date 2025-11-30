import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/health_record_provider.dart';
import '../../../core/models/health_record.dart';
import '../../../core/theme/app_theme.dart';
import 'edit_record_screen.dart';

class RecordListScreen extends StatelessWidget {
  const RecordListScreen({super.key});

  Future<void> _pickFilterDate(BuildContext context) async {
    final provider = context.read<HealthRecordProvider>();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDate: DateTime.now(),
    );
    if (picked != null) {
      provider.filterByDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HealthRecordProvider>();
    final records = provider.filteredRecords;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Records'),
        actions: [
          IconButton(
            onPressed: () => _pickFilterDate(context),
            icon: const Icon(Icons.search),
            tooltip: 'Filter by date',
          ),
          IconButton(
            onPressed: () {
              provider.clearFilter();
            },
            icon: const Icon(Icons.clear),
            tooltip: 'Clear filter',
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : records.isEmpty
          ? const Center(child: Text('No records found'))
          : ListView.builder(
              itemCount: records.length,
              itemBuilder: (context, index) =>
                  _RecordTile(record: records[index]),
            ),
    );
  }
}

class _RecordTile extends StatelessWidget {
  final HealthRecord record;
  const _RecordTile({required this.record});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.white,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border(
            left: BorderSide(color: _getColorByType(record), width: 4),
          ),
        ),
        child: ListTile(
          leading: Icon(Icons.favorite, color: AppColors.primary),
          title: Text(
            'Date: ${record.date}',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.primaryDark,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                'Steps: ${record.steps}',
                style: const TextStyle(
                  color: AppColors.stepsGreen,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Calories: ${record.calories}',
                style: const TextStyle(
                  color: AppColors.caloriesRed,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Water: ${record.water} ml',
                style: const TextStyle(
                  color: AppColors.waterBlue,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          trailing: PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'edit') {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => EditRecordScreen(record: record),
                  ),
                );
              } else if (value == 'delete') {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete Record'),
                    content: const Text(
                      'Are you sure you want to delete this record?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  if (context.mounted) {
                    await context.read<HealthRecordProvider>().deleteRecord(
                      record.id!,
                    );
                  }
                }
              }
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
              const PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ),
      ),
    );
  }

  Color _getColorByType(HealthRecord record) {
    // Determine border color based on metrics
    if (record.steps > 8000) return AppColors.stepsGreen;
    if (record.calories > 500) return AppColors.caloriesRed;
    return AppColors.waterBlue;
  }
}
