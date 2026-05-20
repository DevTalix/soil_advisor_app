import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../services/auth_service.dart';
import '../models/farm.dart';
import '../languages/app_localizations.dart';

class FarmProfileScreen extends StatefulWidget {
  @override
  _FarmProfileScreenState createState() => _FarmProfileScreenState();
}

class _FarmProfileScreenState extends State<FarmProfileScreen> {
  List<Map<String, dynamic>> farms = [];
  int? currentFarmerId;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFarms();
  }

  Future<void> _loadFarms() async {
    setState(() => isLoading = true);
    currentFarmerId = await AuthService.getCurrentFarmerId();
    if (currentFarmerId != null) {
      final farmsList = await DatabaseHelper.instance.getFarmsByFarmer(currentFarmerId!);
      setState(() {
        farms = farmsList;
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  Future<void> _showAddFarmDialog({Map<String, dynamic>? existingFarm}) async {
    final isEdit = existingFarm != null;
    final nameController = TextEditingController(text: existingFarm?['farm_name'] ?? '');
    final locationController = TextEditingController(text: existingFarm?['location'] ?? '');
    final villageController = TextEditingController(text: existingFarm?['village'] ?? '');
    final subCountyController = TextEditingController(text: existingFarm?['sub_county'] ?? 'Bamunanika');
    final sizeController = TextEditingController(text: existingFarm?['farm_size']?.toString() ?? '');
    String selectedSoilType = existingFarm?['soil_type'] ?? 'Loamy';
    final cropsController = TextEditingController(text: existingFarm?['primary_crops'] ?? '');

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEdit ? 'Edit Farm' : 'Add New Farm'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Farm Name *',
                    hintText: 'e.g., Kisoga Farm',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: locationController,
                  decoration: InputDecoration(
                    labelText: 'Location *',
                    hintText: 'e.g., Luwero District',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: villageController,
                  decoration: InputDecoration(
                    labelText: 'Village',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: subCountyController,
                  decoration: InputDecoration(
                    labelText: 'Sub-County',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: sizeController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Farm Size (acres) *',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedSoilType,
                  decoration: InputDecoration(
                    labelText: 'Soil Type',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Loamy', 'Sandy', 'Clay', 'Sandy Loam']
                      .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                      .toList(),
                  onChanged: (value) => setDialogState(() => selectedSoilType = value!),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: cropsController,
                  decoration: InputDecoration(
                    labelText: 'Primary Crops',
                    hintText: 'e.g., Maize, Beans, Cassava',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('CANCEL'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final location = locationController.text.trim();
                final sizeText = sizeController.text.trim();

                if (name.isEmpty || location.isEmpty || sizeText.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Please fill all required fields')),
                  );
                  return;
                }

                final size = double.tryParse(sizeText);
                if (size == null || size <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Invalid farm size')),
                  );
                  return;
                }

                final farm = Farm(
                  id: existingFarm?['id'],
                  farmerId: currentFarmerId!,
                  farmName: name,
                  location: location,
                  village: villageController.text.trim().isEmpty ? null : villageController.text.trim(),
                  subCounty: subCountyController.text.trim().isEmpty ? null : subCountyController.text.trim(),
                  farmSize: size,
                  soilType: selectedSoilType,
                  primaryCrops: cropsController.text.trim().isEmpty ? null : cropsController.text.trim(),
                  createdAt: existingFarm?['created_at'] ?? DateTime.now().toIso8601String(),
                  isActive: existingFarm?['is_active'] == 1,
                );

                if (isEdit) {
                  await DatabaseHelper.instance.updateFarm(farm.id!, farm.toMap());
                } else {
                  final farmId = await DatabaseHelper.instance.createFarm(farm.toMap());
                  // Set as active if it's the first farm
                  if (farms.isEmpty) {
                    await DatabaseHelper.instance.setActiveFarm(currentFarmerId!, farmId);
                  }
                }

                Navigator.pop(context);
                _loadFarms();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF2E7D32)),
              child: Text(isEdit ? 'UPDATE' : 'ADD FARM'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setActiveFarm(int farmId) async {
    await DatabaseHelper.instance.setActiveFarm(currentFarmerId!, farmId);
    _loadFarms();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Active farm changed'), backgroundColor: Color(0xFF2E7D32)),
    );
  }

  Future<void> _deleteFarm(int farmId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Farm'),
        content: Text('Are you sure you want to delete this farm? All soil test records will be deleted.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('CANCEL')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('DELETE'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseHelper.instance.deleteFarm(farmId);
      _loadFarms();
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Farm Profiles'),
        backgroundColor: Color(0xFF2E7D32),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : farms.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.agriculture, size: 80, color: Colors.grey[300]),
                      SizedBox(height: 16),
                      Text('No farms added yet', style: TextStyle(fontSize: 18, color: Colors.grey[400])),
                      SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => _showAddFarmDialog(),
                        icon: Icon(Icons.add),
                        label: Text('ADD YOUR FIRST FARM'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF2E7D32),
                          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: farms.length,
                  itemBuilder: (context, index) {
                    final farm = farms[index];
                    final isActive = farm['is_active'] == 1;

                    return Card(
                      margin: EdgeInsets.only(bottom: 12),
                      elevation: isActive ? 8 : 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: isActive
                            ? BorderSide(color: Color(0xFF2E7D32), width: 2)
                            : BorderSide.none,
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.all(16),
                        leading: CircleAvatar(
                          backgroundColor: isActive ? Color(0xFF2E7D32) : Colors.grey[300],
                          child: Icon(
                            isActive ? Icons.check_circle : Icons.agriculture,
                            color: isActive ? Colors.white : Colors.grey[600],
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                farm['farm_name'],
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ),
                            if (isActive)
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Color(0xFF2E7D32),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'ACTIVE',
                                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 4),
                            Text('📍 ${farm['location']}'),
                            if (farm['village'] != null) Text('   ${farm['village']}'),
                            SizedBox(height: 4),
                            Text('📏 ${farm['farm_size']} acres  •  🌱 ${farm['soil_type'] ?? 'N/A'}'),
                            if (farm['primary_crops'] != null)
                              Text('🌾 ${farm['primary_crops']}', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                        trailing: PopupMenuButton(
                          itemBuilder: (context) => [
                            if (!isActive)
                              PopupMenuItem(
                                value: 'activate',
                                child: Row(
                                  children: [
                                    Icon(Icons.check_circle, color: Colors.green, size: 20),
                                    SizedBox(width: 8),
                                    Text('Set as Active'),
                                  ],
                                ),
                              ),
                            PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit, color: Colors.blue, size: 20),
                                  SizedBox(width: 8),
                                  Text('Edit'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete, color: Colors.red, size: 20),
                                  SizedBox(width: 8),
                                  Text('Delete'),
                                ],
                              ),
                            ),
                          ],
                          onSelected: (value) {
                            if (value == 'activate') {
                              _setActiveFarm(farm['id']);
                            } else if (value == 'edit') {
                              _showAddFarmDialog(existingFarm: farm);
                            } else if (value == 'delete') {
                              _deleteFarm(farm['id']);
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: farms.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => _showAddFarmDialog(),
              icon: Icon(Icons.add),
              label: Text('ADD FARM'),
              backgroundColor: Color(0xFF2E7D32),
            )
          : null,
    );
  }
}
