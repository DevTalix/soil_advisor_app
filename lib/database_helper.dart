import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  static bool _isInitialized = false;

  DatabaseHelper._init();

  Future<void> init() async {
    if (_isInitialized) {
      print('DatabaseHelper.init: Already initialized');
      return;
    }
    print('DatabaseHelper.init: Starting database initialization...');

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('soil_advisor.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    String path;
    
    if (kIsWeb) {
      // For web, use a simple database name
      path = filePath;
      print('DatabaseHelper._initDB: Web path: $path');
    } else {
      // For mobile/desktop, use standard path
      final dbPath = await getDatabasesPath();
      path = join(dbPath, filePath);
      print('DatabaseHelper._initDB: Native path: $path');
    }

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    print('DatabaseHelper: Creating database tables...');
    
    // Farmers table
    await db.execute('''
      CREATE TABLE farmers(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        phone TEXT,
        pin TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    print('DatabaseHelper: farmers table created');

    // Farms table
    await db.execute('''
      CREATE TABLE farms(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        farmer_id INTEGER NOT NULL,
        farm_name TEXT NOT NULL,
        location TEXT NOT NULL,
        village TEXT,
        sub_county TEXT,
        farm_size REAL NOT NULL,
        soil_type TEXT,
        primary_crops TEXT,
        created_at TEXT NOT NULL,
        is_active INTEGER DEFAULT 1,
        FOREIGN KEY (farmer_id) REFERENCES farmers (id) ON DELETE CASCADE
      )
    ''');
    print('DatabaseHelper: farms table created');

    // Soil tests table (enhanced)
    await db.execute('''
      CREATE TABLE soil_tests(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        farm_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        moisture REAL NOT NULL,
        ph REAL NOT NULL,
        nitrogen REAL,
        phosphorus REAL,
        potassium REAL,
        soil_type TEXT NOT NULL,
        farm_size REAL NOT NULL,
        crop TEXT NOT NULL,
        fertilizer TEXT NOT NULL,
        yield_estimate TEXT NOT NULL,
        status TEXT NOT NULL,
        input_method TEXT DEFAULT 'manual',
        FOREIGN KEY (farm_id) REFERENCES farms (id) ON DELETE CASCADE
      )
    ''');
    print('DatabaseHelper: soil_tests table created');

    // Education content table
    await db.execute('''
      CREATE TABLE education_content(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL,
        title_en TEXT NOT NULL,
        title_lg TEXT NOT NULL,
        content_en TEXT NOT NULL,
        content_lg TEXT NOT NULL,
        media_type TEXT,
        media_path TEXT,
        created_at TEXT NOT NULL
      )
    ''');
    print('DatabaseHelper: education_content table created');

    // Seed initial education content
    await _seedEducationContent(db);
    print('DatabaseHelper: Database initialization complete');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    print('DatabaseHelper: Upgrading database from version $oldVersion to $newVersion');
    
    if (oldVersion < 2) {
      // Migration logic for existing databases
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS farmers(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT NOT NULL UNIQUE,
            phone TEXT,
            pin TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
        print('DatabaseHelper: farmers table created/verified');
      } catch (e) {
        print('DatabaseHelper: Error creating farmers table: $e');
      }

      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS farms(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            farmer_id INTEGER NOT NULL,
            farm_name TEXT NOT NULL,
            location TEXT NOT NULL,
            village TEXT,
            sub_county TEXT,
            farm_size REAL NOT NULL,
            soil_type TEXT,
            primary_crops TEXT,
            created_at TEXT NOT NULL,
            is_active INTEGER DEFAULT 1,
            FOREIGN KEY (farmer_id) REFERENCES farmers (id) ON DELETE CASCADE
          )
        ''');
        print('DatabaseHelper: farms table created/verified');
      } catch (e) {
        print('DatabaseHelper: Error creating farms table: $e');
      }

      // Add farm_id to existing soil_tests if not exists
      try {
        await db.execute('ALTER TABLE soil_tests ADD COLUMN farm_id INTEGER DEFAULT 1');
        print('DatabaseHelper: Added farm_id column to soil_tests');
      } catch (e) {
        print('DatabaseHelper: farm_id column already exists or error: $e');
      }
      
      try {
        await db.execute('ALTER TABLE soil_tests ADD COLUMN nitrogen REAL');
        await db.execute('ALTER TABLE soil_tests ADD COLUMN phosphorus REAL');
        await db.execute('ALTER TABLE soil_tests ADD COLUMN potassium REAL');
        await db.execute('ALTER TABLE soil_tests ADD COLUMN input_method TEXT DEFAULT "manual"');
        print('DatabaseHelper: Added NPK columns to soil_tests');
      } catch (e) {
        print('DatabaseHelper: NPK columns already exist or error: $e');
      }

      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS education_content(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category TEXT NOT NULL,
            title_en TEXT NOT NULL,
            title_lg TEXT NOT NULL,
            content_en TEXT NOT NULL,
            content_lg TEXT NOT NULL,
            media_type TEXT,
            media_path TEXT,
            created_at TEXT NOT NULL
          )
        ''');
        print('DatabaseHelper: education_content table created/verified');
      } catch (e) {
        print('DatabaseHelper: Error creating education_content table: $e');
      }

      await _seedEducationContent(db);
      print('DatabaseHelper: Database upgrade complete');
    }
  }

  Future<void> _seedEducationContent(Database db) async {
    final now = DateTime.now().toIso8601String();
    
    await db.insert('education_content', {
      'category': 'fertilizer',
      'title_en': 'How to Apply NPK Fertilizer',
      'title_lg': 'Engeri y\'Okukozesa Ebigimusa bya NPK',
      'content_en': '''1. Measure the correct amount based on farm size
2. Apply 2 weeks after planting
3. Mix with soil around plant base
4. Water immediately after application
5. Keep away from plant stem to avoid burning''',
      'content_lg': '''1. Pima obungi obukwanye okusinziira ku bunene bw\'ennimiro
2. Teeka wiiki 2 oluvannyuma lw\'okusimba
3. Tabaganya n\'ettaka okwetooloola omuti
4. Fuka amazzi mangu oluvannyuma lw\'okuteeka
5. Bwera ku muti obutakwokya''',
      'media_type': 'image',
      'media_path': 'assets/guides/npk_application.png',
      'created_at': now,
    });

    await db.insert('education_content', {
      'category': 'fertilizer',
      'title_en': 'Organic Fertilizer Guide',
      'title_lg': 'Ebyokuyiga ku Bigimusa eby\'Obulonde',
      'content_en': '''Organic fertilizers improve soil health naturally:
- Compost: 500kg per acre
- Animal manure: 2-3 tons per acre
- Green manure: Plant legumes and plow back
- Apply 3-4 weeks before planting''',
      'content_lg': '''Ebigimusa eby\'obulonde birungi eri ettaka:
- Compost: 500kg buli eka
- Obusa bw\'ebisolo: tooni 2-3 buli eka
- Ebigimusa eby\'akasimu: Simba ebijanjaalo ozirimenga
- Teeka wiiki 3-4 nga tonnasimba''',
      'media_type': 'image',
      'media_path': 'assets/guides/organic_fertilizer.png',
      'created_at': now,
    });

    await db.insert('education_content', {
      'category': 'crop',
      'title_en': 'Maize Planting Guide',
      'title_lg': 'Enkola y\'Okusimba Kasooli',
      'content_en': '''Best practices for maize:
- Spacing: 75cm x 25cm
- Depth: 5cm
- Seeds per hole: 2-3
- Thin to 1 plant after germination
- First fertilizer: 2 weeks after planting
- Second fertilizer: 6 weeks after planting''',
      'content_lg': '''Enkola ennungi ey\'okusimba kasooli:
- Bbanga: 75cm x 25cm
- Obuziba: 5cm
- Ensigo mu kinnya: 2-3
- Sazaamu oleka emu oluvannyuma lw\'okumera
- Ebigimusa ebisookerwayo: wiiki 2 oluvannyuma lw\'okusimba
- Ebigimusa ebyokubiri: wiiki 6 oluvannyuma lw\'okusimba''',
      'media_type': 'image',
      'media_path': 'assets/guides/maize_planting.png',
      'created_at': now,
    });

    await db.insert('education_content', {
      'category': 'pest',
      'title_en': 'Common Pest Control',
      'title_lg': 'Okwewala Ebiwuka',
      'content_en': '''Natural pest control methods:
- Neem oil spray for aphids
- Wood ash for cutworms
- Crop rotation to break pest cycles
- Remove infected plants immediately
- Plant marigolds as companion plants''',
      'content_lg': '''Engeri z\'okwewala ebiwuka:
- Amafuta ga neem ku biwuka
- Evvu ly\'enku ku biwuka ebisala
- Kyusakyusa ebirime okutangira ebiwuka
- Gyawo ebimera ebirwadde mangu
- Simba marigolds okuyamba''',
      'media_type': 'image',
      'media_path': 'assets/guides/pest_control.png',
      'created_at': now,
    });

    await db.insert('education_content', {
      'category': 'soil',
      'title_en': 'Improving Soil Health',
      'title_lg': 'Okulongoosa Obulamu bw\'Ettaka',
      'content_en': '''Steps to improve your soil:
- Add organic matter regularly
- Practice crop rotation
- Use cover crops
- Avoid over-tilling
- Maintain proper drainage
- Test soil every season''',
      'content_lg': '''Enkola z\'okulongoosa ettaka:
- Yongera ebigimusa eby\'obulonde buli kiseera
- Kyusakyusa ebirime
- Kozesa ebirime eby\'okubikka ettaka
- Weewale okulima ennyo
- Kuuma emigga emirungi
- Kebera ettaka buli kiseera''',
      'media_type': 'image',
      'media_path': 'assets/guides/soil_improvement.png',
      'created_at': now,
    });
  }

  // Farmer operations
  Future<int> createFarmer(Map<String, dynamic> farmer) async {
    try {
      print('DatabaseHelper.createFarmer: Inserting farmer: $farmer');
      final db = await database;
      final id = await db.insert('farmers', farmer);
      print('DatabaseHelper.createFarmer: Farmer inserted with ID: $id');
      return id;
    } catch (e) {
      print('DatabaseHelper.createFarmer error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getFarmerByUsername(String username) async {
    try {
      print('DatabaseHelper.getFarmerByUsername: Querying for username: $username');
      final db = await database;
      final results = await db.query('farmers', where: 'username = ?', whereArgs: [username]);
      print('DatabaseHelper.getFarmerByUsername: Found ${results.length} results');
      return results.isNotEmpty ? results.first : null;
    } catch (e) {
      print('DatabaseHelper.getFarmerByUsername error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> getFarmerById(int id) async {
    try {
      print('DatabaseHelper.getFarmerById: Querying for ID: $id');
      final db = await database;
      final results = await db.query('farmers', where: 'id = ?', whereArgs: [id]);
      print('DatabaseHelper.getFarmerById: Found ${results.length} results');
      return results.isNotEmpty ? results.first : null;
    } catch (e) {
      print('DatabaseHelper.getFarmerById error: $e');
      return null;
    }
  }

  // Farm operations
  Future<int> createFarm(Map<String, dynamic> farm) async {
    final db = await database;
    return await db.insert('farms', farm);
  }

  Future<List<Map<String, dynamic>>> getFarmsByFarmer(int farmerId) async {
    final db = await database;
    return await db.query('farms', where: 'farmer_id = ?', whereArgs: [farmerId], orderBy: 'is_active DESC, id DESC');
  }

  Future<Map<String, dynamic>?> getActiveFarm(int farmerId) async {
    final db = await database;
    final results = await db.query('farms', where: 'farmer_id = ? AND is_active = 1', whereArgs: [farmerId]);
    return results.isNotEmpty ? results.first : null;
  }

  Future<int> setActiveFarm(int farmerId, int farmId) async {
    final db = await database;
    await db.update('farms', {'is_active': 0}, where: 'farmer_id = ?', whereArgs: [farmerId]);
    return await db.update('farms', {'is_active': 1}, where: 'id = ?', whereArgs: [farmId]);
  }

  Future<int> updateFarm(int id, Map<String, dynamic> farm) async {
    final db = await database;
    return await db.update('farms', farm, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteFarm(int id) async {
    final db = await database;
    return await db.delete('farms', where: 'id = ?', whereArgs: [id]);
  }

  // Soil test operations
  Future<int> saveTest(Map<String, dynamic> test) async {
    final db = await database;
    return await db.insert('soil_tests', test);
  }

  Future<List<Map<String, dynamic>>> getAllTests() async {
    final db = await database;
    return await db.query('soil_tests', orderBy: 'id DESC');
  }

  Future<List<Map<String, dynamic>>> getTestsByFarm(int farmId) async {
    final db = await database;
    return await db.query('soil_tests', where: 'farm_id = ?', whereArgs: [farmId], orderBy: 'id DESC');
  }

  Future<int> deleteTest(int id) async {
    final db = await database;
    return await db.delete('soil_tests', where: 'id = ?', whereArgs: [id]);
  }

  // Education content operations
  Future<List<Map<String, dynamic>>> getEducationContent({String? category}) async {
    final db = await database;
    if (category != null) {
      return await db.query('education_content', where: 'category = ?', whereArgs: [category]);
    }
    return await db.query('education_content');
  }

  Future<Map<String, dynamic>?> getEducationContentById(int id) async {
    final db = await database;
    final results = await db.query('education_content', where: 'id = ?', whereArgs: [id]);
    return results.isNotEmpty ? results.first : null;
  }
}