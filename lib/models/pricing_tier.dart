class PricingTier {
  final int id;
  final String name;
  final double minConsumption;
  final double maxConsumption;
  final double pricePer1000kW; // Price in SYP per 1000 kW
  final String color;

  PricingTier({
    required this.id,
    required this.name,
    required this.minConsumption,
    required this.maxConsumption,
    required this.pricePer1000kW,
    required this.color,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'minConsumption': minConsumption,
      'maxConsumption': maxConsumption,
      'pricePer1000kW': pricePer1000kW,
      'color': color,
    };
  }

  factory PricingTier.fromMap(Map<String, dynamic> map) {
    return PricingTier(
      id: map['id'],
      name: map['name'],
      minConsumption: map['minConsumption'],
      maxConsumption: map['maxConsumption'],
      pricePer1000kW: map['pricePer1000kW'],
      color: map['color'],
    );
  }

  double calculateCost(double consumption) {
    if (consumption <= 0) return 0;
    
    double applicableConsumption = consumption;
    if (maxConsumption > 0 && consumption > maxConsumption) {
      applicableConsumption = maxConsumption - minConsumption;
    } else if (consumption > minConsumption) {
      applicableConsumption = consumption - minConsumption;
    } else {
      return 0;
    }
    
    return (applicableConsumption / 1000) * pricePer1000kW;
  }

  bool isInTier(double consumption) {
    return consumption > minConsumption && 
           (maxConsumption <= 0 || consumption <= maxConsumption);
  }

  PricingTier copyWith({
    int? id,
    String? name,
    double? minConsumption,
    double? maxConsumption,
    double? pricePer1000kW,
    String? color,
  }) {
    return PricingTier(
      id: id ?? this.id,
      name: name ?? this.name,
      minConsumption: minConsumption ?? this.minConsumption,
      maxConsumption: maxConsumption ?? this.maxConsumption,
      pricePer1000kW: pricePer1000kW ?? this.pricePer1000kW,
      color: color ?? this.color,
    );
  }
}
