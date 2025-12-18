class User {
  int? id;
  String username;
  String password;
  String? firstName;
  String? lastName;
  String? schoolId;
  String? email;
  String? address;
  String? contactNumber;
  String? licenseNumber;
  String userType;

  User({
    this.id,
    required this.username,
    required this.password,
    this.firstName,
    this.lastName,
    this.schoolId,
    this.email,
    this.address,
    this.contactNumber,
    this.licenseNumber,
    required this.userType,
  });

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'password': password,
      'first_name': firstName,
      'last_name': lastName,
      'school_id': schoolId,
      'email': email,
      'address': address,
      'contact_number': contactNumber,
      'license_number': licenseNumber,
      'user_type': userType,
    };
  }
}

class Vehicle {
  int? id;
  int userId;
  String serialNumber;
  String make;
  String model;
  String? orPhotoPath;
  String? crPhotoPath;
  String? licensePhotoPath;
  String status;
  String dateRegistered;
  String? expirationDate; // Add this field
  String? notes; // Add this field
  String? firstName;
  String? lastName;
  String? schoolId;

  Vehicle({
    this.id,
    required this.userId,
    required this.serialNumber,
    required this.make,
    required this.model,
    this.orPhotoPath,
    this.crPhotoPath,
    this.licensePhotoPath,
    this.status = 'PENDING',
    required this.dateRegistered,
    this.expirationDate, // Add this
    this.notes, // Add this
    this.firstName,
    this.lastName,
    this.schoolId,
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'serial_number': serialNumber,
      'make': make,
      'model': model,
      'or_photo_path': orPhotoPath,
      'cr_photo_path': crPhotoPath,
      'license_photo_path': licensePhotoPath,
      'status': status,
      'date_registered': dateRegistered,
      'expiration_date': expirationDate, // Add this
      'notes': notes, // Add this
      'first_name': firstName,
      'last_name': lastName,
      'school_id': schoolId,
    };
  }
}
