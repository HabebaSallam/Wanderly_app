import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'destination.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) {
      return _db!;
    }

    _db = await initDB();
    return _db!;
  }

  static Future<Database> initDB() async {
    String databasePath = await getDatabasesPath();
    String path = join(databasePath, 'destinations.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE destinations(
            name TEXT PRIMARY KEY,
            capital TEXT,
            region TEXT,
            population INTEGER,
            flagUrl TEXT
          )
        ''');
      },
    );
  }

  static Future<void> cacheDestinations(
      List<Destination> destinations) async {
    final database = await db;

    final batch = database.batch();

    for (var d in destinations) {
      batch.insert(
        'destinations',
        d.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  static Future<List<Destination>> getCachedDestinations() async {
    final database = await db;

    final List<Map<String, dynamic>> maps =
    await database.query('destinations');

    return maps.map((map) => Destination.fromMap(map)).toList();
  }
}