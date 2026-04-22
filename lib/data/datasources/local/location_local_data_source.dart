import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';

import '../../models/location_point_model.dart';

@lazySingleton
class LocationLocalDataSource {
  LocationLocalDataSource();

  static const _dbName = 'tracking.db';
  static const _storeName = 'location_points';

  final _store = intMapStoreFactory.store(_storeName);

  Database? _database;

  Future<Database> _openDatabase() async {
    if (_database != null) {
      return _database!;
    }

    final directory = await getApplicationDocumentsDirectory();
    final dbPath = path.join(directory.path, _dbName);
    _database = await databaseFactoryIo.openDatabase(dbPath);
    return _database!;
  }

  Future<void> insertPoint(LocationPointModel point) async {
    final database = await _openDatabase();
    await _store.add(database, point.toMap());
  }

  Future<List<LocationPointModel>> fetchPoints() async {
    final database = await _openDatabase();
    final snapshots = await _store.find(
      database,
      finder: Finder(sortOrders: [SortOrder('timestamp', false)]),
    );

    return snapshots
        .map((snapshot) => LocationPointModel.fromMap(snapshot.value))
        .toList();
  }

  Future<void> clearPoints() async {
    final database = await _openDatabase();
    await _store.delete(database);
  }
}
