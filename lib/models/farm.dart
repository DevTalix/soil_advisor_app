class Farm {
  final int? id;
  final int farmerId;
  final String farmName;
  final String location;
  final String? village;
  final String? subCounty;
  final double farmSize;
  final String? soilType;
  final String? primaryCrops;
  final String createdAt;
  final bool isActive;

  Farm({
    this.id,
    required this.farmerId,
    required this.farmName,
    required this.location,
    this.village,
    this.subCounty,
    required this.farmSize,
    this.soilType,
    this.primaryCrops,
    required this.createdAt,
    this.isActive = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'farmer_id': farmerId,
      'farm_name': farmName,
      'location': location,
      'village': village,
      'sub_county': subCounty,
      'farm_size': farmSize,
      'soil_type': soilType,
      'primary_crops': primaryCrops,
      'created_at': createdAt,
      'is_active': isActive ? 1 : 0,
    };
  }

  factory Farm.fromMap(Map<String, dynamic> map) {
    return Farm(
      id: map['id'],
      farmerId: map['farmer_id'],
      farmName: map['farm_name'],
      location: map['location'],
      village: map['village'],
      subCounty: map['sub_county'],
      farmSize: map['farm_size'],
      soilType: map['soil_type'],
      primaryCrops: map['primary_crops'],
      createdAt: map['created_at'],
      isActive: map['is_active'] == 1,
    );
  }
}
