import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/meter_reading.dart';
import '../models/pricing_tier.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'elecmon.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create meter readings table
    await db.execute('''
      CREATE TABLE meter_readings(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date INTEGER NOT NULL,
        reading REAL NOT NULL,
        cost REAL,
        notes TEXT,
        isPhotoReading INTEGER DEFAULT 0
      )
    ''');

    // Create pricing tiers table
    await db.execute('''
      CREATE TABLE pricing_tiers(
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        minConsumption REAL NOT NULL,
        maxConsumption REAL NOT NULL,
        pricePer1000kW REAL NOT NULL,
        color TEXT NOT NULL
      )
    ''');

    // Insert default pricing tiers
    await _insertDefaultPricingTiers(db);
  }

  Future<void> _insertDefaultPricingTiers(Database db) async {
    final defaultTiers = [
      PricingTier(
        id: 1,
        name: 'Tier 1',
        minConsumption: 0,
        maxConsumption: 200,
        pricePer1000kW: 25.0,
        color: '#4CAF50',
      ),
      PricingTier(
        id: 2,
        name: 'Tier 2',
        minConsumption: 200,
        maxConsumption: 400,
        pricePer1000kW: 50.0,
        color: '#FF9800',
      ),
      PricingTier(
        id: 3,
        name: 'Tier 3',
        minConsumption: 400,
        maxConsumption: 600,
        pricePer1000kW: 75.0,
        color: '#FF5722',
      ),
      PricingTier(
        id: 4,
        name: 'Tier 4',
        minConsumption: 600,
        maxConsumption: 800,
        pricePer1000kW: 100.0,
        color: '#9C27B0',
      ),
      PricingTier(
        id: 5,
        name: 'Tier 5',
        minConsumption: 800,
        maxConsumption: 0, // No upper limit
        pricePer1000kW: 150.0,
        color: '#F44336',
      ),
    ];

    for (var tier in defaultTiers) {
      await db.insert('pricing_tiers', tier.toMap());
    }
  }

  // Meter Readings CRUD operations
  Future<int> insertMeterReading(MeterReading reading) async {
    final db = await database;
    return await db.insert('meter_readings', reading.toMap());
  }

  Future<List<MeterReading>> getAllMeterReadings() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'meter_readings',
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => MeterReading.fromMap(maps[i]));
  }

  Future<MeterReading?> getMeterReading(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'meter_readings',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return MeterReading.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateMeterReading(MeterReading reading) async {
    final db = await database;
    return await db.update(
      'meter_readings',
      reading.toMap(),
      where: 'id = ?',
      whereArgs: [reading.id],
    );
  }

  Future<int> deleteMeterReading(int id) async {
    final db = await database;
    return await db.delete(
      'meter_readings',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Pricing Tiers CRUD operations
  Future<List<PricingTier>> getAllPricingTiers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pricing_tiers',
      orderBy: 'minConsumption ASC',
    );
    return List.generate(maps.length, (i) => PricingTier.fromMap(maps[i]));
  }

  Future<int> updatePricingTier(PricingTier tier) async {
    final db = await database;
    return await db.update(
      'pricing_tiers',
      tier.toMap(),
      where: 'id = ?',
      whereArgs: [tier.id],
    );
  }

  // Utility methods
  Future<List<MeterReading>> getReadingsForPeriod(DateTime start, DateTime end) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'meter_readings',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'date ASC',
    );
    return List.generate(maps.length, (i) => MeterReading.fromMap(maps[i]));
  }

  Future<MeterReading?> getLatestReading() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'meter_readings',
      orderBy: 'date DESC',
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return MeterReading.fromMap(maps.first);
    }
    return null;
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
