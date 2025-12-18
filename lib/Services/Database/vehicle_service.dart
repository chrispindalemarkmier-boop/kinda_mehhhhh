import 'package:prototype/Services/Data%20Models/user_model.dart';
import 'package:prototype/Services/Database/database.dart';

class VehicleService {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<bool> registerVehicle(Vehicle vehicle) async {
    try {
      await _dbHelper.insertVehicle(vehicle.toMap());
      return true;
    } catch (e) {
      print('Error registering vehicle: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getAllVehicles() async {
    return await _dbHelper.getAllVehicles();
  }

  Future<void> updateVehicleStatus(String serialNumber, String status) async {
    await _dbHelper.updateVehicleStatus(serialNumber, status);
  }

  Future<void> updateVehicleExpiration(
      String serialNumber, String expirationDate) async {
    await _dbHelper.updateVehicleExpiration(serialNumber, expirationDate);
  }

  Future<void> updateVehicleNotes(String serialNumber, String notes) async {
    await _dbHelper.updateVehicleNotes(serialNumber, notes);
  }

  Future<bool> deleteVehicle(String serialNumber) async {
    try {
      await _dbHelper.deleteVehicle(serialNumber);
      return true;
    } catch (e) {
      print('Error deleting vehicle: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> getVehicle(String serialNumber) async {
    return await _dbHelper.getVehicle(serialNumber);
  }

  // Get vehicles by status
  Future<List<Map<String, dynamic>>> getVehiclesByStatus(String status) async {
    final allVehicles = await getAllVehicles();
    return allVehicles.where((vehicle) => vehicle['status'] == status).toList();
  }

  // Get expired vehicles
  Future<List<Map<String, dynamic>>> getExpiredVehicles() async {
    final allVehicles = await getAllVehicles();
    final now = DateTime.now();

    return allVehicles.where((vehicle) {
      final expirationDate = vehicle['expiration_date'];
      if (expirationDate == null) return false;

      try {
        final expiry = DateTime.parse(expirationDate);
        return now.isAfter(expiry);
      } catch (e) {
        return false;
      }
    }).toList();
  }

  // Search vehicles
  Future<List<Map<String, dynamic>>> searchVehicles(String query) async {
    final allVehicles = await getAllVehicles();
    final queryLower = query.toLowerCase();

    return allVehicles.where((vehicle) {
      return (vehicle['serial_number']?.toLowerCase().contains(queryLower) ??
              false) ||
          (vehicle['first_name']?.toLowerCase().contains(queryLower) ??
              false) ||
          (vehicle['last_name']?.toLowerCase().contains(queryLower) ?? false) ||
          (vehicle['school_id']?.toLowerCase().contains(queryLower) ?? false) ||
          (vehicle['make']?.toLowerCase().contains(queryLower) ?? false) ||
          (vehicle['model']?.toLowerCase().contains(queryLower) ?? false);
    }).toList();
  }
}
