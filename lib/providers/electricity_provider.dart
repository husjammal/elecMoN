import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../models/meter_reading.dart';
import '../models/pricing_tier.dart';
import '../services/database_service.dart';
import '../services/ocr_service.dart';
import '../services/cost_calculation_service.dart';

class ElectricityProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final OCRService _ocrService = OCRService();
  final CostCalculationService _costService = CostCalculationService();

  List<MeterReading> _readings = [];
  List<PricingTier> _pricingTiers = [];
  bool _isLoading = false;
  String? _error;
  DateTime _selectedDate = DateTime.now();
  String _selectedPeriod = 'month'; // 'week', 'month', 'year'

  // Getters
  List<MeterReading> get readings => _readings;
  List<PricingTier> get pricingTiers => _pricingTiers;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime get selectedDate => _selectedDate;
  String get selectedPeriod => _selectedPeriod;

  // Initialize the provider
  Future<void> initialize() async {
    await loadReadings();
    await loadPricingTiers();
  }

  // Load all meter readings
  Future<void> loadReadings() async {
    _setLoading(true);
    try {
      _readings = await _databaseService.getAllMeterReadings();
      _error = null;
    } catch (e) {
      _error = 'Failed to load readings: $e';
    } finally {
      _setLoading(false);
    }
  }

  // Load pricing tiers
  Future<void> loadPricingTiers() async {
    try {
      _pricingTiers = await _databaseService.getAllPricingTiers();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load pricing tiers: $e';
      notifyListeners();
    }
  }

  // Add new meter reading
  Future<bool> addReading(MeterReading reading) async {
    _setLoading(true);
    try {
      // Calculate cost if there's a previous reading
      MeterReading? previousReading =
          _readings.isNotEmpty ? _readings.first : null;
      double cost = await _costService.calculateCostForReading(
        reading,
        previousReading,
      );

      MeterReading readingWithCost = reading.copyWith(cost: cost);
      int id = await _databaseService.insertMeterReading(readingWithCost);

      MeterReading newReading = readingWithCost.copyWith(id: id);
      _readings.insert(0, newReading);

      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to add reading: $e';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update existing reading
  Future<bool> updateReading(MeterReading reading) async {
    _setLoading(true);
    try {
      await _databaseService.updateMeterReading(reading);

      int index = _readings.indexWhere((r) => r.id == reading.id);
      if (index != -1) {
        _readings[index] = reading;
      }

      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update reading: $e';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Delete reading
  Future<bool> deleteReading(int id) async {
    _setLoading(true);
    try {
      await _databaseService.deleteMeterReading(id);
      _readings.removeWhere((r) => r.id == id);

      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete reading: $e';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Process photo and extract reading
  Future<double?> processPhotoReading() async {
    try {
      File? imageFile = await _ocrService.pickImage(fromCamera: true);
      if (imageFile != null) {
        return await _ocrService.processMeterImage(imageFile);
      }
      return null;
    } catch (e) {
      _error = 'Failed to process photo: $e';
      notifyListeners();
      return null;
    }
  }

  // Update pricing tier
  Future<bool> updatePricingTier(PricingTier tier) async {
    try {
      await _databaseService.updatePricingTier(tier);

      int index = _pricingTiers.indexWhere((t) => t.id == tier.id);
      if (index != -1) {
        _pricingTiers[index] = tier;
      }

      // Recalculate costs for all readings
      await _recalculateAllCosts();

      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update pricing tier: $e';
      notifyListeners();
      return false;
    }
  }

  // Recalculate costs for all readings
  Future<void> _recalculateAllCosts() async {
    if (_readings.length < 2) return;

    List<MeterReading> sortedReadings = List.from(_readings);
    sortedReadings.sort((a, b) => a.date.compareTo(b.date));

    for (int i = 1; i < sortedReadings.length; i++) {
      double cost = await _costService.calculateCostForReading(
        sortedReadings[i],
        sortedReadings[i - 1],
      );

      MeterReading updatedReading = sortedReadings[i].copyWith(cost: cost);
      await _databaseService.updateMeterReading(updatedReading);

      int index = _readings.indexWhere((r) => r.id == updatedReading.id);
      if (index != -1) {
        _readings[index] = updatedReading;
      }
    }
  }

  // Get readings for selected period
  List<MeterReading> getReadingsForPeriod() {
    DateTime startDate;
    DateTime endDate = DateTime.now();

    switch (_selectedPeriod) {
      case 'week':
        startDate = endDate.subtract(const Duration(days: 7));
        break;
      case 'month':
        startDate = DateTime(endDate.year, endDate.month - 1, endDate.day);
        break;
      case 'year':
        startDate = DateTime(endDate.year - 1, endDate.month, endDate.day);
        break;
      default:
        startDate = endDate.subtract(const Duration(days: 30));
    }

    return _readings
        .where(
          (reading) =>
              reading.date.isAfter(startDate) &&
              reading.date.isBefore(endDate.add(const Duration(days: 1))),
        )
        .toList();
  }

  // Get total consumption for period
  double getTotalConsumptionForPeriod() {
    List<MeterReading> periodReadings = getReadingsForPeriod();
    if (periodReadings.length < 2) return 0.0;

    periodReadings.sort((a, b) => a.date.compareTo(b.date));
    return periodReadings.last.reading - periodReadings.first.reading;
  }

  // Get total cost for period
  double getTotalCostForPeriod() {
    List<MeterReading> periodReadings = getReadingsForPeriod();
    return periodReadings.fold(
      0.0,
      (sum, reading) => sum + (reading.cost ?? 0.0),
    );
  }

  // Get average daily consumption
  double getAverageDailyConsumption() {
    List<MeterReading> periodReadings = getReadingsForPeriod();
    if (periodReadings.length < 2) return 0.0;

    periodReadings.sort((a, b) => a.date.compareTo(b.date));
    double totalConsumption =
        periodReadings.last.reading - periodReadings.first.reading;
    int days =
        periodReadings.last.date.difference(periodReadings.first.date).inDays;

    return days > 0 ? totalConsumption / days : 0.0;
  }

  // Set selected date
  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  // Set selected period
  void setSelectedPeriod(String period) {
    _selectedPeriod = period;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Get next bill reset date
  DateTime getNextBillResetDate() {
    return _costService.getNextBillResetDate(DateTime.now());
  }

  // Check if today is bill reset date
  bool isTodayBillResetDate() {
    return _costService.isBillResetDate(DateTime.now());
  }

  // Format currency
  String formatCurrency(double amount) {
    return NumberFormat.currency(
      symbol: 'SYP ',
      decimalDigits: 2,
    ).format(amount);
  }

  // Format consumption
  String formatConsumption(double consumption) {
    return '${consumption.toStringAsFixed(2)} kW';
  }

  // Dispose
  @override
  void dispose() {
    _ocrService.dispose();
    super.dispose();
  }
}
