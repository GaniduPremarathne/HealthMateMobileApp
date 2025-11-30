import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../db/database_helper.dart';
import '../models/health_record.dart';

class HealthRecordProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  List<HealthRecord> _records = [];
  List<HealthRecord> get records => _records;

  List<HealthRecord> _filteredRecords = [];
  String? _selectedDateFilter;

  List<HealthRecord> get filteredRecords {
    if (_selectedDateFilter == null) return _records;
    return _filteredRecords;
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? get selectedDateFilter => _selectedDateFilter;

  HealthRecordProvider() {
    loadRecords();
  }

  Future<void> loadRecords() async {
    _isLoading = true;
    notifyListeners();

    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'health_records',
      orderBy: 'date DESC',
    );

    _records = maps.map((m) => HealthRecord.fromMap(m)).toList();
    _filteredRecords = [];
    _selectedDateFilter = null;

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addRecord(HealthRecord record) async {
    final db = await _dbHelper.database;
    await db.insert('health_records', record.toMap());
    await loadRecords();
  }

  Future<void> updateRecord(HealthRecord record) async {
    final db = await _dbHelper.database;
    await db.update(
      'health_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
    await loadRecords();
  }

  Future<void> deleteRecord(int id) async {
    final db = await _dbHelper.database;
    await db.delete('health_records', where: 'id = ?', whereArgs: [id]);
    await loadRecords();
  }

  // Filter by date (yyyy-MM-dd)
  void filterByDate(DateTime date) {
    final formatter = DateFormat('yyyy-MM-dd');
    final selectedDateString = formatter.format(date);

    _selectedDateFilter = selectedDateString;
    _filteredRecords = _records
        .where((r) => r.date == selectedDateString)
        .toList();
    notifyListeners();
  }

  void clearFilter() {
    _selectedDateFilter = null;
    _filteredRecords = [];
    notifyListeners();
  }

  // Simple dashboard summary (today totals)
  Map<String, int> todaySummary() {
    final formatter = DateFormat('yyyy-MM-dd');
    final today = formatter.format(DateTime.now());

    final todayRecords = _records.where((r) => r.date == today).toList();

    final totalSteps = todayRecords.fold<int>(0, (sum, r) => sum + r.steps);
    final totalCalories = todayRecords.fold<int>(
      0,
      (sum, r) => sum + r.calories,
    );
    final totalWater = todayRecords.fold<int>(0, (sum, r) => sum + r.water);

    return {
      'steps': totalSteps,
      'calories': totalCalories,
      'water': totalWater,
    };
  }
}
