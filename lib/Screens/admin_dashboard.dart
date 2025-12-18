import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:prototype/Services/Data%20Models/photo_background.dart'
    show PhotoBackground;
import 'package:prototype/Services/Database/vehicle_service.dart';

class AdminDashboard extends StatefulWidget {
  @override
  _AdminDashboardState createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final VehicleService _vehicleService = VehicleService();
  List<Map<String, dynamic>> _vehicles = [];
  List<Map<String, dynamic>> _filteredVehicles = [];
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _expirationController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String _selectedFilter = 'ALL';

  final List<String> _filterOptions = [
    'ALL',
    'PENDING',
    'APPROVED',
    'REJECTED',
    'EXPIRED'
  ];

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  Future<void> _loadVehicles() async {
    final vehicles = await _vehicleService.getAllVehicles();
    setState(() {
      _vehicles = vehicles;
      _applyFilter();
    });
  }

  void _applyFilter() {
    final now = DateTime.now();

    setState(() {
      if (_selectedFilter == 'ALL') {
        _filteredVehicles = _vehicles;
      } else if (_selectedFilter == 'EXPIRED') {
        _filteredVehicles = _vehicles.where((vehicle) {
          final expirationDate = vehicle['expiration_date'];
          if (expirationDate == null) return false;
          try {
            final expiry = DateTime.parse(expirationDate);
            return now.isAfter(expiry);
          } catch (e) {
            return false;
          }
        }).toList();
      } else {
        _filteredVehicles = _vehicles
            .where((vehicle) => vehicle['status'] == _selectedFilter)
            .toList();
      }

      // Apply search filter if there's a search query
      if (_searchController.text.isNotEmpty) {
        final query = _searchController.text.toLowerCase();
        _filteredVehicles = _filteredVehicles.where((vehicle) {
          return (vehicle['serial_number']?.toLowerCase().contains(query) ??
                  false) ||
              (vehicle['first_name']?.toLowerCase().contains(query) ?? false) ||
              (vehicle['last_name']?.toLowerCase().contains(query) ?? false) ||
              (vehicle['school_id']?.toLowerCase().contains(query) ?? false);
        }).toList();
      }
    });
  }

  void _searchVehicles(String query) {
    setState(() {
      _applyFilter();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Dashboard'),
        backgroundColor: Colors.white.withOpacity(0.9),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadVehicles,
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: Icon(Icons.download),
            onPressed: _exportData,
            tooltip: 'Export Data',
          ),
        ],
      ),
      body: PhotoBackground(
        opacity: 0.15,
        child: Column(
          children: [
            // Search and Filter Bar
            _buildSearchFilterBar(),

            // Statistics
            _buildStatisticsCard(),

            // Vehicle List
            Expanded(
              child: _filteredVehicles.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      itemCount: _filteredVehicles.length,
                      itemBuilder: (context, index) {
                        final vehicle = _filteredVehicles[index];
                        return _buildVehicleCard(vehicle);
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddVehicleDialog,
        icon: Icon(Icons.add),
        label: Text('Add Vehicle'),
        backgroundColor: Colors.blue[900],
      ),
    );
  }

  Widget _buildSearchFilterBar() {
    return Container(
      padding: EdgeInsets.all(12),
      color: Colors.white.withOpacity(0.9),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: _searchVehicles,
              decoration: InputDecoration(
                hintText: 'Search by serial, name, or school ID...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          SizedBox(width: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedFilter,
                items: _filterOptions.map((option) {
                  return DropdownMenuItem<String>(
                    value: option,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          _getFilterIcon(option),
                          SizedBox(width: 8),
                          Text(option),
                        ],
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedFilter = value!;
                    _applyFilter();
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Icon _getFilterIcon(String filter) {
    switch (filter) {
      case 'PENDING':
        return Icon(Icons.pending, color: Colors.orange, size: 20);
      case 'APPROVED':
        return Icon(Icons.check_circle, color: Colors.green, size: 20);
      case 'REJECTED':
        return Icon(Icons.cancel, color: Colors.red, size: 20);
      case 'EXPIRED':
        return Icon(Icons.timer_off, color: Colors.red, size: 20);
      default:
        return Icon(Icons.filter_list, color: Colors.blue, size: 20);
    }
  }

  Widget _buildStatisticsCard() {
    final pendingCount =
        _vehicles.where((v) => v['status'] == 'PENDING').length;
    final approvedCount =
        _vehicles.where((v) => v['status'] == 'APPROVED').length;
    final rejectedCount =
        _vehicles.where((v) => v['status'] == 'REJECTED').length;
    final expiredCount =
        _vehicles.where((v) => _isVehicleExpired(v['expiration_date'])).length;

    return Container(
      margin: EdgeInsets.all(12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.dashboard, color: Colors.blue[900], size: 24),
              SizedBox(width: 10),
              Text(
                'Registration Statistics',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[900],
                ),
              ),
              Spacer(),
              Text(
                'Total: ${_vehicles.length}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
          SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatItem('Pending', pendingCount, Colors.orange),
              _buildStatItem('Approved', approvedCount, Colors.green),
              _buildStatItem('Rejected', rejectedCount, Colors.red),
              _buildStatItem('Expired', expiredCount, Colors.purple),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int count, Color color) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.3), width: 2),
          ),
          child: Text(
            count.toString(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2,
            size: 80,
            color: Colors.grey[400],
          ),
          SizedBox(height: 20),
          Text(
            'No vehicles found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 10),
          Text(
            _selectedFilter == 'ALL'
                ? 'No vehicle registrations yet'
                : 'No ${_selectedFilter.toLowerCase()} vehicles',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _showAddVehicleDialog,
            icon: Icon(Icons.add),
            label: Text('Add First Vehicle'),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleCard(Map<String, dynamic> vehicle) {
    final isExpired = _isVehicleExpired(vehicle['expiration_date']);
    final statusColor = _getStatusColor(vehicle['status']);

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: isExpired ? Colors.red[50] : Colors.white,
      child: ExpansionTile(
        leading: Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.directions_car,
            color: statusColor,
            size: 30,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicle['serial_number'] ?? 'No Serial',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isExpired ? Colors.red : Colors.black,
                    ),
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.person, size: 12, color: Colors.grey[600]),
                      SizedBox(width: 4),
                      Text(
                        '${vehicle['first_name'] ?? 'N/A'} ${vehicle['last_name'] ?? ''}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (isExpired)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'EXPIRED',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.red[800],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.school, size: 12, color: Colors.grey[600]),
                SizedBox(width: 4),
                Text(
                  'ID: ${vehicle['school_id'] ?? 'Not provided'}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
            SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.date_range, size: 12, color: Colors.grey[600]),
                SizedBox(width: 4),
                Text(
                  _formatDate(vehicle['date_registered']),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: statusColor.withOpacity(0.3)),
          ),
          child: Text(
            vehicle['status'] ?? 'UNKNOWN',
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        children: [
          Divider(height: 1),
          Container(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Quick Actions Row
                _buildQuickActions(vehicle),
                SizedBox(height: 20),

                // Vehicle Details
                _buildSectionTitle('Vehicle Details'),
                _buildDetailGrid([
                  {'label': 'Make', 'value': vehicle['make'] ?? 'N/A'},
                  {'label': 'Model', 'value': vehicle['model'] ?? 'N/A'},
                  {'label': 'Status', 'value': vehicle['status'] ?? 'N/A'},
                  {
                    'label': 'Serial',
                    'value': vehicle['serial_number'] ?? 'N/A'
                  },
                ]),

                SizedBox(height: 20),

                // Owner Details
                _buildSectionTitle('Owner Information'),
                _buildDetailGrid([
                  {
                    'label': 'Full Name',
                    'value':
                        '${vehicle['first_name'] ?? ''} ${vehicle['last_name'] ?? ''}'
                  },
                  {
                    'label': 'School ID',
                    'value': vehicle['school_id'] ?? 'Not provided'
                  },
                  {
                    'label': 'Contact',
                    'value': vehicle['contact_number'] ?? 'N/A'
                  },
                  {'label': 'Email', 'value': vehicle['email'] ?? 'N/A'},
                  {
                    'label': 'License #',
                    'value': vehicle['license_number'] ?? 'N/A'
                  },
                  {'label': 'Address', 'value': vehicle['address'] ?? 'N/A'},
                ]),

                SizedBox(height: 20),

                // Registration Details
                _buildSectionTitle('Registration Details'),
                _buildDetailGrid([
                  {
                    'label': 'Registered',
                    'value': _formatDate(vehicle['date_registered'])
                  },
                  {
                    'label': 'Expires',
                    'value': _formatExpiration(vehicle['expiration_date'])
                  },
                  {
                    'label': 'Days Left',
                    'value': _calculateDaysLeft(vehicle['expiration_date'])
                  },
                ]),

                // Notes
                if (vehicle['notes'] != null &&
                    vehicle['notes'].toString().isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 20),
                      _buildSectionTitle('Admin Notes'),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.yellow[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.yellow[200]!),
                        ),
                        child: Text(
                          vehicle['notes'].toString(),
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),

                SizedBox(height: 20),

                // Document Photos
                if (vehicle['or_photo_path'] != null ||
                    vehicle['cr_photo_path'] != null ||
                    vehicle['license_photo_path'] != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('Documents'),
                      SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          if (vehicle['or_photo_path'] != null)
                            _buildDocumentButton(
                                'OR Photo', vehicle['or_photo_path']),
                          if (vehicle['cr_photo_path'] != null)
                            _buildDocumentButton(
                                'CR Photo', vehicle['cr_photo_path']),
                          if (vehicle['license_photo_path'] != null)
                            _buildDocumentButton(
                                'License', vehicle['license_photo_path']),
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(Map<String, dynamic> vehicle) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        if (vehicle['status'] == 'PENDING')
          ElevatedButton.icon(
            icon: Icon(Icons.check, size: 18),
            label: Text('Approve'),
            onPressed: () => _showApproveDialog(vehicle),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
        if (vehicle['status'] == 'PENDING')
          OutlinedButton.icon(
            icon: Icon(Icons.close, size: 18),
            label: Text('Reject'),
            onPressed: () =>
                _updateStatus(vehicle['serial_number'], 'REJECTED'),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.red),
              foregroundColor: Colors.red,
            ),
          ),
        ElevatedButton.icon(
          icon: Icon(Icons.edit, size: 18),
          label: Text('Edit'),
          onPressed: () => _showEditDialog(vehicle),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
          ),
        ),
        OutlinedButton.icon(
          icon: Icon(Icons.delete, size: 18),
          label: Text('Delete'),
          onPressed: () => _showDeleteDialog(vehicle['serial_number']),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: Colors.red),
            foregroundColor: Colors.red,
          ),
        ),
        OutlinedButton.icon(
          icon: Icon(Icons.note_add, size: 18),
          label: Text('Notes'),
          onPressed: () => _showNotesDialog(
              vehicle['serial_number'], vehicle['notes']?.toString()),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: Colors.blue),
            foregroundColor: Colors.blue,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Icon(Icons.fiber_manual_record, size: 8, color: Colors.blue[900]),
        SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.blue[900],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailGrid(List<Map<String, String>> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 3,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Container(
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[200]!),
          ),
          padding: EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item['label']!,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4),
              Text(
                item['value']!,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[800],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDocumentButton(String label, String? filePath) {
    return ElevatedButton.icon(
      icon: Icon(Icons.photo, size: 16),
      label: Text(label),
      onPressed: () => _showDocumentDialog(label, filePath),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue[50],
        foregroundColor: Colors.blue[800],
      ),
    );
  }

  // Helper Methods
  Color _getStatusColor(String? status) {
    switch (status) {
      case 'APPROVED':
        return Colors.green;
      case 'REJECTED':
        return Colors.red;
      case 'PENDING':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }

  String _formatExpiration(String? expirationDate) {
    if (expirationDate == null) {
      final registrationDate = _expirationController.text;
      if (registrationDate.isEmpty) return 'Not set';

      try {
        final date = DateTime.parse(registrationDate);
        final expiry = date.add(Duration(days: 365));
        return _formatDate(expiry.toString());
      } catch (e) {
        return 'Invalid date';
      }
    }

    return _formatDate(expirationDate);
  }

  String _calculateDaysLeft(String? expirationDate) {
    if (expirationDate == null) return 'N/A';
    try {
      final expiry = DateTime.parse(expirationDate);
      final now = DateTime.now();
      final difference = expiry.difference(now).inDays;

      if (difference < 0) return 'Expired ${difference.abs()} days ago';
      if (difference == 0) return 'Expires today';
      return '$difference days';
    } catch (e) {
      return 'N/A';
    }
  }

  bool _isVehicleExpired(String? expirationDate) {
    if (expirationDate == null) return false;
    try {
      final expiry = DateTime.parse(expirationDate);
      return DateTime.now().isAfter(expiry);
    } catch (e) {
      return false;
    }
  }

  // Dialog Methods
  void _showApproveDialog(Map<String, dynamic> vehicle) {
    _expirationController.text = _formatExpiration(vehicle['expiration_date']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Approve Vehicle Registration'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Serial: ${vehicle['serial_number']}'),
              SizedBox(height: 5),
              Text(
                  'Owner: ${vehicle['first_name'] ?? ''} ${vehicle['last_name'] ?? ''}'),
              SizedBox(height: 5),
              Text('School ID: ${vehicle['school_id'] ?? 'Not provided'}'),
              SizedBox(height: 20),
              TextField(
                controller: _expirationController,
                decoration: InputDecoration(
                  labelText: 'Expiration Date (YYYY-MM-DD)',
                  hintText: '2026-12-18',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Enter expiration date or leave empty for 1 year from today',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              String expirationDate = _expirationController.text.trim();

              if (expirationDate.isEmpty) {
                // Default to 1 year from now
                final now = DateTime.now();
                final expiry = now.add(Duration(days: 365));
                expirationDate = expiry.toIso8601String();
              } else {
                // Validate date format
                try {
                  DateTime.parse(expirationDate);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Invalid date format. Use YYYY-MM-DD'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
              }

              await _vehicleService.updateVehicleStatus(
                  vehicle['serial_number'], 'APPROVED');
              await _vehicleService.updateVehicleExpiration(
                  vehicle['serial_number'], expirationDate);

              _loadVehicles();
              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Vehicle approved successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: Text('Approve'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(Map<String, dynamic> vehicle) {
    final makeController = TextEditingController(text: vehicle['make'] ?? '');
    final modelController = TextEditingController(text: vehicle['model'] ?? '');
    final statusController =
        TextEditingController(text: vehicle['status'] ?? 'PENDING');

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text('Edit Vehicle Details'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: makeController,
                    decoration: InputDecoration(
                      labelText: 'Make',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 10),
                  TextField(
                    controller: modelController,
                    decoration: InputDecoration(
                      labelText: 'Model',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: statusController.text,
                    decoration: InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(),
                    ),
                    items: ['PENDING', 'APPROVED', 'REJECTED'].map((status) {
                      return DropdownMenuItem<String>(
                        value: status,
                        child: Text(status),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        statusController.text = value!;
                      });
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  await _vehicleService.updateVehicleStatus(
                      vehicle['serial_number'], statusController.text);
                  // You might want to add update methods for make and model
                  _loadVehicles();
                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Vehicle updated successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                child: Text('Save Changes'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showNotesDialog(String serialNumber, String? existingNotes) {
    _notesController.text = existingNotes ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Admin Notes'),
        content: TextField(
          controller: _notesController,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: 'Enter notes about this vehicle registration...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_notesController.text.isNotEmpty) {
                await _vehicleService.updateVehicleNotes(
                    serialNumber, _notesController.text);
                _loadVehicles();
                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Notes added successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: Text('Save Notes'),
          ),
        ],
      ),
    );
  }

  void _showDocumentDialog(String label, String? filePath) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$label Document'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (filePath != null) ...[
              Container(
                height: 200,
                width: 300,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.photo, size: 60, color: Colors.grey[400]),
                      SizedBox(height: 10),
                      Text(
                        'Document: ${filePath.split('/').last}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Note: In a real app, this would display the actual image',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ]
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(String serialNumber) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Vehicle Registration'),
        content: Text(
            'Are you sure you want to delete registration $serialNumber? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await _vehicleService.deleteVehicle(serialNumber);
              if (success) {
                _loadVehicles();
                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Vehicle deleted successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to delete vehicle'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: Text('Delete'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddVehicleDialog() {
    // This would be similar to your registration screen
    // For now, show a message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Add vehicle functionality would open registration form'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _exportData() async {
    // Export data as CSV
    final csvData = _convertToCSV(_vehicles);

    // In a real app, you would save this to a file
    // For web, you could use dart:html to download

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Exported ${_vehicles.length} records'),
        backgroundColor: Colors.green,
      ),
    );
  }

  String _convertToCSV(List<Map<String, dynamic>> vehicles) {
    if (vehicles.isEmpty) return '';

    final headers = [
      'Serial',
      'Name',
      'School ID',
      'Make',
      'Model',
      'Status',
      'Registered',
      'Expires'
    ];
    final csvRows = [headers.join(',')];

    for (var vehicle in vehicles) {
      final row = [
        vehicle['serial_number'] ?? '',
        '${vehicle['first_name'] ?? ''} ${vehicle['last_name'] ?? ''}',
        vehicle['school_id'] ?? '',
        vehicle['make'] ?? '',
        vehicle['model'] ?? '',
        vehicle['status'] ?? '',
        _formatDate(vehicle['date_registered']),
        _formatExpiration(vehicle['expiration_date']),
      ].map((cell) => '"${cell.replaceAll('"', '""')}"').join(',');

      csvRows.add(row);
    }

    return csvRows.join('\n');
  }

  void _updateStatus(String serialNumber, String status) async {
    await _vehicleService.updateVehicleStatus(serialNumber, status);
    _loadVehicles();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Status updated to $status'),
        backgroundColor: status == 'APPROVED'
            ? Colors.green
            : status == 'REJECTED'
                ? Colors.red
                : Colors.orange,
      ),
    );
  }
}
