import '../models/meter_reading.dart';
import '../models/pricing_tier.dart';
import '../services/database_service.dart';

class CostCalculationService {
  static final CostCalculationService _instance = CostCalculationService._internal();
  factory CostCalculationService() => _instance;
  CostCalculationService._internal();

  final DatabaseService _databaseService = DatabaseService();

  // Calculate cost for a single reading period
  Future<double> calculateCostForReading(MeterReading currentReading, MeterReading? previousReading) async {
    if (previousReading == null) return 0.0;
    
    double consumption = currentReading.reading - previousReading.reading;
    if (consumption <= 0) return 0.0;
    
    return await calculateCostForConsumption(consumption);
  }

  // Calculate cost for a given consumption amount
  Future<double> calculateCostForConsumption(double consumption) async {
    if (consumption <= 0) return 0.0;
    
    List<PricingTier> tiers = await _databaseService.getAllPricingTiers();
    double totalCost = 0.0;
    double remainingConsumption = consumption;
    
    // Sort tiers by minimum consumption
    tiers.sort((a, b) => a.minConsumption.compareTo(b.minConsumption));
    
    for (PricingTier tier in tiers) {
      if (remainingConsumption <= 0) break;
      
      double tierConsumption;
      if (tier.maxConsumption > 0) {
        // Tier has an upper limit
        double availableInTier = tier.maxConsumption - tier.minConsumption;
        tierConsumption = remainingConsumption > availableInTier 
            ? availableInTier 
            : remainingConsumption;
      } else {
        // Tier has no upper limit (last tier)
        tierConsumption = remainingConsumption;
      }
      
      if (tierConsumption > 0) {
        totalCost += tier.calculateCost(tierConsumption);
        remainingConsumption -= tierConsumption;
      }
    }
    
    return totalCost;
  }

  // Get the billing period start date (1st of even months)
  DateTime getBillingPeriodStart(DateTime date) {
    int month = date.month;
    int year = date.year;
    
    // If current month is odd, go back to previous even month
    if (month % 2 == 1) {
      month--;
      if (month == 0) {
        month = 12;
        year--;
      }
    }
    
    return DateTime(year, month, 1);
  }

  // Get the billing period end date
  DateTime getBillingPeriodEnd(DateTime date) {
    int month = date.month;
    int year = date.year;
    
    // If current month is odd, go to next even month
    if (month % 2 == 1) {
      month++;
      if (month > 12) {
        month = 2;
        year++;
      }
    } else {
      month += 2;
      if (month > 12) {
        month = 2;
        year++;
      }
    }
    
    return DateTime(year, month, 1).subtract(const Duration(days: 1));
  }

  // Calculate total cost for a billing period
  Future<double> calculateBillingPeriodCost(DateTime startDate, DateTime endDate) async {
    List<MeterReading> readings = await _databaseService.getReadingsForPeriod(startDate, endDate);
    
    if (readings.length < 2) return 0.0;
    
    // Sort readings by date
    readings.sort((a, b) => a.date.compareTo(b.date));
    
    double totalConsumption = readings.last.reading - readings.first.reading;
    return await calculateCostForConsumption(totalConsumption);
  }

  // Get consumption breakdown by tier for a given consumption amount
  Future<Map<PricingTier, double>> getConsumptionBreakdown(double consumption) async {
    List<PricingTier> tiers = await _databaseService.getAllPricingTiers();
    Map<PricingTier, double> breakdown = {};
    
    double remainingConsumption = consumption;
    
    // Sort tiers by minimum consumption
    tiers.sort((a, b) => a.minConsumption.compareTo(b.minConsumption));
    
    for (PricingTier tier in tiers) {
      if (remainingConsumption <= 0) break;
      
      double tierConsumption;
      if (tier.maxConsumption > 0) {
        double availableInTier = tier.maxConsumption - tier.minConsumption;
        tierConsumption = remainingConsumption > availableInTier 
            ? availableInTier 
            : remainingConsumption;
      } else {
        tierConsumption = remainingConsumption;
      }
      
      if (tierConsumption > 0) {
        breakdown[tier] = tierConsumption;
        remainingConsumption -= tierConsumption;
      }
    }
    
    return breakdown;
  }

  // Calculate average daily consumption
  double calculateAverageDailyConsumption(double totalConsumption, int days) {
    if (days <= 0) return 0.0;
    return totalConsumption / days;
  }

  // Calculate estimated monthly cost based on current consumption pattern
  Future<double> estimateMonthlyCost(double dailyConsumption) async {
    double monthlyConsumption = dailyConsumption * 30;
    return await calculateCostForConsumption(monthlyConsumption);
  }

  // Check if a date is a bill reset date (1st of even months)
  bool isBillResetDate(DateTime date) {
    return date.day == 1 && date.month % 2 == 0;
  }

  // Get next bill reset date
  DateTime getNextBillResetDate(DateTime fromDate) {
    DateTime current = DateTime(fromDate.year, fromDate.month, 1);
    
    while (current.isBefore(fromDate) || current.month % 2 == 1) {
      current = DateTime(current.year, current.month + 1, 1);
      if (current.month > 12) {
        current = DateTime(current.year + 1, 2, 1);
      }
    }
    
    return current;
  }
}
