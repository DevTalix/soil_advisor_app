import 'package:shared_preferences/shared_preferences.dart';
import '../database_helper.dart';
import '../models/farmer.dart';

class AuthService {
  static const String _keyLoggedIn = 'logged_in';
  static const String _keyFarmerId = 'farmer_id';
  static const String _keyUsername = 'username';

  static Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_keyLoggedIn) ?? false;
    } catch (e) {
      print('AuthService.isLoggedIn error: $e');
      return false;
    }
  }

  static Future<int?> getCurrentFarmerId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_keyFarmerId);
    } catch (e) {
      print('AuthService.getCurrentFarmerId error: $e');
      return null;
    }
  }

  static Future<String?> getCurrentUsername() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyUsername);
    } catch (e) {
      print('AuthService.getCurrentUsername error: $e');
      return null;
    }
  }

  static Future<bool> login(String username, String pin) async {
    try {
      print('AuthService.login: Attempting login for username: $username');
      
      final farmer = await DatabaseHelper.instance.getFarmerByUsername(username);
      print('AuthService.login: Farmer found: ${farmer != null}');
      
      if (farmer != null) {
        print('AuthService.login: Stored PIN: ${farmer['pin']}, Provided PIN: $pin');
        
        if (farmer['pin'] == pin) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool(_keyLoggedIn, true);
          await prefs.setInt(_keyFarmerId, farmer['id']);
          await prefs.setString(_keyUsername, farmer['username']);
          
          print('AuthService.login: Login successful for farmer ID: ${farmer['id']}');
          return true;
        } else {
          print('AuthService.login: PIN mismatch');
        }
      } else {
        print('AuthService.login: Farmer not found');
      }
      
      return false;
    } catch (e) {
      print('AuthService.login error: $e');
      return false;
    }
  }

  static Future<bool> register(String username, String pin, {String? phone}) async {
    try {
      print('AuthService.register: Attempting registration for username: $username');
      
      final existing = await DatabaseHelper.instance.getFarmerByUsername(username);
      if (existing != null) {
        print('AuthService.register: Username already exists');
        return false;
      }

      final farmer = Farmer(
        username: username,
        phone: phone,
        pin: pin,
        createdAt: DateTime.now().toIso8601String(),
      );

      print('AuthService.register: Creating farmer with data: ${farmer.toMap()}');
      final farmerId = await DatabaseHelper.instance.createFarmer(farmer.toMap());
      print('AuthService.register: Farmer created with ID: $farmerId');
      
      // Create default farm for new user
      print('AuthService.register: Creating default farm for new user');
      final defaultFarm = {
        'farmer_id': farmerId,
        'farm_name': 'My Farm',
        'location': 'Bamunanika Sub-County, Luwero District',
        'village': null,
        'sub_county': 'Bamunanika',
        'farm_size': 1.0,
        'soil_type': 'Loamy',
        'primary_crops': null,
        'created_at': DateTime.now().toIso8601String(),
        'is_active': 1,
      };
      final farmId = await DatabaseHelper.instance.createFarm(defaultFarm);
      print('AuthService.register: Default farm created with ID: $farmId');
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyLoggedIn, true);
      await prefs.setInt(_keyFarmerId, farmerId);
      await prefs.setString(_keyUsername, username);
      
      print('AuthService.register: Registration successful, auto-logged in');
      return true;
    } catch (e) {
      print('AuthService.register error: $e');
      return false;
    }
  }

  static Future<void> logout() async {
    try {
      print('AuthService.logout: Logging out');
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      print('AuthService.logout: Logout successful');
    } catch (e) {
      print('AuthService.logout error: $e');
    }
  }
}
