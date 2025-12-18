import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:path/path.dart' as path;
import 'package:hive/hive.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  // For web - Hive boxes
  late Box _usersBox;
  late Box _vehiclesBox;

  Future<void> init() async {
    if (kIsWeb) {
      // Initialize Hive for web
      await Hive.initFlutter();

      // Open boxes
      _usersBox = await Hive.openBox('users');
      _vehiclesBox = await Hive.openBox('vehicles');

      // Initialize admin user if not exists
      if (!_usersBox.containsKey('admin')) {
        await _usersBox.put('admin', {
          'id': 1,
          'username': 'admin',
          'password': 'admin123',
          'user_type': 'admin'
        });
      }
    } else {
      await _initSQLiteDatabase();
    }
  }

  // SQLite database for mobile/desktop
  sqflite.Database? _database;

  Future<void> _initSQLiteDatabase() async {
    String dbPath =
        path.join(await sqflite.getDatabasesPath(), 'cbsua_vehicle.db');
    _database = await sqflite.openDatabase(
      dbPath,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(sqflite.Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE,
        password TEXT,
        first_name TEXT,
        last_name TEXT,
        school_id TEXT,
        email TEXT,
        address TEXT,
        contact_number TEXT,
        license_number TEXT,
        user_type TEXT CHECK(user_type IN ('admin', 'client'))
      )
    ''');

    await db.execute('''
      CREATE TABLE vehicles(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        serial_number TEXT UNIQUE,
        make TEXT,
        model TEXT,
        or_photo_path TEXT,
        cr_photo_path TEXT,
        license_photo_path TEXT,
        status TEXT CHECK(status IN ('PENDING', 'APPROVED', 'REJECTED')),
        date_registered TEXT,
        expiration_date TEXT,
        notes TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    await db.execute('''
      INSERT INTO users(username, password, user_type)
      VALUES('admin', 'admin123', 'admin')
    ''');
  }

  // User CRUD operations
  Future<int> insertUser(Map<String, dynamic> user) async {
    if (kIsWeb) {
      final userId = DateTime.now().millisecondsSinceEpoch;
      user['id'] = userId;
      await _usersBox.put(user['username'], user);
      return userId;
    } else {
      return await _database!.insert('users', user);
    }
  }

  Future<Map<dynamic, dynamic>?> getUser(String username) async {
    if (kIsWeb) {
      return _usersBox.get(username);
    } else {
      List<Map> result = await _database!.query(
        'users',
        where: 'username = ?',
        whereArgs: [username],
      );
      return result.isNotEmpty ? result.first : null;
    }
  }

  Future<Map<dynamic, dynamic>?> getUserById(int id) async {
    if (kIsWeb) {
      final allUsers = _usersBox.values.toList();
      return allUsers.firstWhere(
        (user) => user['id'] == id,
        orElse: () => null,
      );
    } else {
      List<Map> result = await _database!.query(
        'users',
        where: 'id = ?',
        whereArgs: [id],
      );
      return result.isNotEmpty ? result.first : null;
    }
  }

  // Vehicle CRUD operations
  Future<int> insertVehicle(Map<String, dynamic> vehicle) async {
    if (kIsWeb) {
      final vehicleId = DateTime.now().millisecondsSinceEpoch;
      vehicle['id'] = vehicleId;
      await _vehiclesBox.put(vehicle['serial_number'], vehicle);
      return vehicleId;
    } else {
      return await _database!.insert('vehicles', vehicle);
    }
  }

  Future<List<Map<String, dynamic>>> getAllVehicles() async {
    if (kIsWeb) {
      final allVehicles = _vehiclesBox.values.toList();
      final List<Map<String, dynamic>> result = [];

      for (var vehicle in allVehicles) {
        final user = await getUserById(vehicle['user_id']);
        result.add({
          ...vehicle,
          'first_name': user?['first_name'],
          'last_name': user?['last_name'],
          'school_id': user?['school_id'],
          'email': user?['email'],
          'address': user?['address'],
          'contact_number': user?['contact_number'],
          'license_number': user?['license_number'],
        });
      }

      return result;
    } else {
      return await _database!.rawQuery('''
        SELECT v.*, u.first_name, u.last_name, u.school_id, u.email, 
               u.address, u.contact_number, u.license_number
        FROM vehicles v
        LEFT JOIN users u ON v.user_id = u.id
        ORDER BY v.date_registered DESC
      ''');
    }
  }

  Future<void> updateVehicleStatus(String serialNumber, String status) async {
    if (kIsWeb) {
      final vehicle = _vehiclesBox.get(serialNumber);
      if (vehicle != null) {
        vehicle['status'] = status;
        await _vehiclesBox.put(serialNumber, vehicle);
      }
    } else {
      await _database!.update(
        'vehicles',
        {'status': status},
        where: 'serial_number = ?',
        whereArgs: [serialNumber],
      );
    }
  }

  Future<void> updateVehicleExpiration(
      String serialNumber, String expirationDate) async {
    if (kIsWeb) {
      final vehicle = _vehiclesBox.get(serialNumber);
      if (vehicle != null) {
        vehicle['expiration_date'] = expirationDate;
        await _vehiclesBox.put(serialNumber, vehicle);
      }
    } else {
      await _database!.update(
        'vehicles',
        {'expiration_date': expirationDate},
        where: 'serial_number = ?',
        whereArgs: [serialNumber],
      );
    }
  }

  Future<void> updateVehicleNotes(String serialNumber, String notes) async {
    if (kIsWeb) {
      final vehicle = _vehiclesBox.get(serialNumber);
      if (vehicle != null) {
        vehicle['notes'] = notes;
        await _vehiclesBox.put(serialNumber, vehicle);
      }
    } else {
      await _database!.update(
        'vehicles',
        {'notes': notes},
        where: 'serial_number = ?',
        whereArgs: [serialNumber],
      );
    }
  }

  Future<void> deleteVehicle(String serialNumber) async {
    if (kIsWeb) {
      await _vehiclesBox.delete(serialNumber);
    } else {
      await _database!.delete(
        'vehicles',
        where: 'serial_number = ?',
        whereArgs: [serialNumber],
      );
    }
  }

  Future<dynamic> getVehicle(String serialNumber) async {
    if (kIsWeb) {
      return _vehiclesBox.get(serialNumber);
    } else {
      List<Map> result = await _database!.query(
        'vehicles',
        where: 'serial_number = ?',
        whereArgs: [serialNumber],
      );
      return result.isNotEmpty ? result.first : null;
    }
  }
}
