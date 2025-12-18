import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:prototype/Services/Data%20Models/photo_background.dart';
import 'package:prototype/Services/Data%20Models/user_model.dart';
import 'package:prototype/Services/Database/auth_service.dart';
import 'package:prototype/Services/Database/vehicle_service.dart';

class RegistrationScreen extends StatefulWidget {
  @override
  _RegistrationScreenState createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  int _currentPage = 0;

  // Personal Information
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _schoolIdController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _licenseController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Vehicle Information
  final TextEditingController _makeController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();

  // File paths
  String? _orPhotoPath;
  String? _crPhotoPath;
  String? _licensePhotoPath;

  final VehicleService _vehicleService = VehicleService();
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Vehicle Registration'),
        backgroundColor: Colors.white.withOpacity(0.9),
      ),
      body: PhotoBackground(
        opacity: 0.1,
        child: PageView(
          controller: _pageController,
          physics: NeverScrollableScrollPhysics(),
          children: [
            _buildPersonalInfoPage(),
            _buildVehicleInfoPage(),
            _buildUploadPhotosPage(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildPersonalInfoPage() {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Container(
          padding: EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.person_outline,
                      color: Colors.blue[900],
                      size: 24,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Personal Information',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[900],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                _buildTextField(
                  'First Name',
                  _firstNameController,
                  Icons.person,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter first name';
                    }
                    return null;
                  },
                ),
                _buildTextField(
                  'Last Name',
                  _lastNameController,
                  Icons.person,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter last name';
                    }
                    return null;
                  },
                ),
                _buildTextField(
                  'School ID',
                  _schoolIdController,
                  Icons.school,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter school ID';
                    }
                    return null;
                  },
                ),
                _buildTextField(
                  'Email',
                  _emailController,
                  Icons.email,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter email';
                    }
                    if (!value.contains('@')) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                _buildTextField(
                  'Username',
                  _usernameController,
                  Icons.person,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter username';
                    }
                    return null;
                  },
                ),
                _buildTextField(
                  'Password',
                  _passwordController,
                  Icons.lock,
                  isPassword: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                _buildTextField(
                  'Address',
                  _addressController,
                  Icons.home,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter address';
                    }
                    return null;
                  },
                ),
                _buildTextField(
                  'Contact Number',
                  _contactController,
                  Icons.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter contact number';
                    }
                    return null;
                  },
                ),
                _buildTextField(
                  'License Number',
                  _licenseController,
                  Icons.badge,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter license number';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVehicleInfoPage() {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Container(
          padding: EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.directions_car, color: Colors.blue[900], size: 24),
                  SizedBox(width: 10),
                  Text(
                    'Vehicle Information',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[900],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              _buildTextField(
                'Make (e.g., Toyota, Honda)',
                _makeController,
                Icons.factory,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter vehicle make';
                  }
                  return null;
                },
              ),
              _buildTextField(
                'Model (e.g., Vios, Civic)',
                _modelController,
                Icons.model_training,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter vehicle model';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUploadPhotosPage() {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Container(
          padding: EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.photo_library, color: Colors.blue[900], size: 24),
                  SizedBox(width: 10),
                  Text(
                    'Upload Photos',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[900],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Text(
                'Note: All photos are required for registration',
                style: TextStyle(
                  color: Colors.orange[700],
                  fontStyle: FontStyle.italic,
                ),
              ),
              SizedBox(height: 15),
              _buildFileUpload(
                'OR (Official Receipt) Photo',
                _orPhotoPath,
                (path) => _orPhotoPath = path,
                Icons.description,
              ),
              _buildFileUpload(
                'CR (Certificate of Registration) Photo',
                _crPhotoPath,
                (path) => _crPhotoPath = path,
                Icons.description,
              ),
              _buildFileUpload(
                'License ID Photo',
                _licensePhotoPath,
                (path) => _licensePhotoPath = path,
                Icons.credit_card,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool isPassword = false,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          prefixIcon: Icon(icon, color: Colors.blue[700]),
          filled: true,
          fillColor: Colors.white,
        ),
        validator: validator ??
            (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter $label';
              }
              return null;
            },
      ),
    );
  }

  Widget _buildFileUpload(
    String label,
    String? filePath,
    Function(String) onFileSelected,
    IconData icon,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20),
      child: Container(
        padding: EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue[700]),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.blue[900],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      filePath?.split('/').last ?? 'No file chosen',
                      style: TextStyle(
                        color: filePath != null
                            ? Colors.green[700]
                            : Colors.grey[600],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final picker = ImagePicker();
                      final pickedFile = await picker.pickImage(
                        source: ImageSource.gallery,
                      );
                      if (pickedFile != null) {
                        setState(() {
                          onFileSelected(pickedFile.path);
                        });
                      }
                    },
                    icon: Icon(Icons.upload_file, size: 20),
                    label: Text('Choose File'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[800],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (filePath != null) ...[
              SizedBox(height: 8),
              Text(
                '✓ File selected successfully',
                style: TextStyle(color: Colors.green[700], fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentPage > 0)
            ElevatedButton.icon(
              onPressed: () {
                _pageController.previousPage(
                  duration: Duration(milliseconds: 300),
                  curve: Curves.ease,
                );
                setState(() => _currentPage--);
              },
              icon: Icon(Icons.arrow_back, size: 20),
              label: Text('Previous'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[700],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          if (_currentPage == 0) SizedBox(width: 100),
          if (_currentPage < 2)
            ElevatedButton.icon(
              onPressed: () {
                if (_currentPage == 0 && _formKey.currentState!.validate()) {
                  _pageController.nextPage(
                    duration: Duration(milliseconds: 300),
                    curve: Curves.ease,
                  );
                  setState(() => _currentPage++);
                } else if (_currentPage == 1) {
                  // Check if all required fields are filled
                  if (_makeController.text.isEmpty ||
                      _modelController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Please fill in all vehicle information'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  } else {
                    _pageController.nextPage(
                      duration: Duration(milliseconds: 300),
                      curve: Curves.ease,
                    );
                    setState(() => _currentPage++);
                  }
                }
              },
              icon: Text('Next'),
              label: Icon(Icons.arrow_forward, size: 20),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[900],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          if (_currentPage == 2)
            ElevatedButton.icon(
              onPressed: () {
                // Check if all photos are uploaded
                if (_orPhotoPath == null ||
                    _crPhotoPath == null ||
                    _licensePhotoPath == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Please upload all required photos'),
                      backgroundColor: Colors.red,
                    ),
                  );
                } else {
                  _submitRegistration();
                }
              },
              icon: Icon(Icons.check, size: 20),
              label: Text('Submit Registration'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _submitRegistration() async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text('Registering...'),
            ],
          ),
        ),
      );

      // First, create/register the client user
      final user = User(
        username: _usernameController.text,
        password: _passwordController.text,
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        schoolId: _schoolIdController.text,
        email: _emailController.text,
        address: _addressController.text,
        contactNumber: _contactController.text,
        licenseNumber: _licenseController.text,
        userType: 'client',
      );

      // Register the user first
      final userRegistered = await _authService.registerClient(user);

      if (!userRegistered) {
        Navigator.pop(context); // Remove loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Failed to register user. Username might already exist.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Now login the user to get their ID
      final loggedIn = await _authService.login(
        _usernameController.text,
        _passwordController.text,
      );

      if (!loggedIn) {
        Navigator.pop(context); // Remove loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to authenticate user'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final userId = await _authService.getCurrentUserId();

      if (userId != null) {
        final serialNumber = _generateSerialNumber();
        final vehicle = Vehicle(
          userId: userId,
          serialNumber: serialNumber,
          make: _makeController.text,
          model: _modelController.text,
          orPhotoPath: _orPhotoPath,
          crPhotoPath: _crPhotoPath,
          licensePhotoPath: _licensePhotoPath,
          status: 'PENDING',
          dateRegistered: DateTime.now().toIso8601String(),
          firstName: _firstNameController.text,
          lastName: _lastNameController.text,
          schoolId: _schoolIdController.text,
        );

        final success = await _vehicleService.registerVehicle(vehicle);

        Navigator.pop(context); // Remove loading dialog

        if (success) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              title: Text(
                'Registration Success!',
                style: TextStyle(color: Colors.green[700]),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 60),
                    SizedBox(height: 20),
                    Text(
                      'Thank you for registering your vehicle.',
                      style: TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Your Serial Number:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 10),
                    Container(
                      padding: EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Text(
                        serialNumber,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: Colors.blue[900],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Important: Save this serial number!',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[700],
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Present this serial number to the Office of Student Affairs and Services to get your physical sticker pass.',
                      style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.popUntil(
                      context,
                      ModalRoute.withName('/client-home'),
                    );
                  },
                  child: Text('OK', style: TextStyle(color: Colors.blue[900])),
                ),
              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to register vehicle. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        Navigator.pop(context); // Remove loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('User authentication failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      Navigator.pop(context); // Remove loading dialog
      print('Registration error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('An error occurred: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _generateSerialNumber() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = (timestamp % 1000000).toString().padLeft(6, '0');
    final alphabet = String.fromCharCode(65 + (timestamp % 26));
    return 'CVRMS-${random.substring(0, 2)}$alphabet${random.substring(2, 6)}';
  }
}
