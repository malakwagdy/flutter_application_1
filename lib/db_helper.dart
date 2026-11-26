import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'Screens/DestinationsScreen.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> getDB() async {
    _db ??= await initDB();
    return _db!;
  }

  static Future<Database> initDB() async {
    return openDatabase(
      join(await getDatabasesPath(), 'destinations.db'),
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE destinations(name TEXT PRIMARY KEY, capital TEXT, region TEXT, population INTEGER, flagUrl TEXT)',
        );
      },
    );
  }

  static Future<void> cacheDestinations(List<Destination> destinations) async {
    final database = await getDB();
    for (Destination d in destinations) {
      await database.insert(
        'destinations',
        d.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  static Future<List<Destination>> getCachedDestinations() async {
    final database = await getDB();
    final rows = await database.query('destinations');
    return rows.map((row) => Destination.fromMap(row)).toList();
  }
}
