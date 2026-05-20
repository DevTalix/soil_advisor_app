import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../languages/app_localizations.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _pinController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isLogin = true;
  bool _isLoading = false;
  String _errorMessage = '';

  Future<void> _handleSubmit() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final username = _usernameController.text.trim();
    final pin = _pinController.text.trim();

    print('LoginScreen: Attempting ${_isLogin ? "login" : "registration"} for username: $username');

    if (username.isEmpty || pin.isEmpty) {
      setState(() {
        _errorMessage = 'Please fill all required fields';
        _isLoading = false;
      });
      return;
    }

    if (pin.length < 4) {
      setState(() {
        _errorMessage = 'PIN must be at least 4 digits';
        _isLoading = false;
      });
      return;
    }

    bool success;
    if (_isLogin) {
      print('LoginScreen: Calling AuthService.login');
      success = await AuthService.login(username, pin);
      print('LoginScreen: Login result: $success');
      
      if (!success) {
        setState(() {
          _errorMessage = 'Invalid username or PIN';
          _isLoading = false;
        });
        return;
      }
    } else {
      final phone = _phoneController.text.trim();
      print('LoginScreen: Calling AuthService.register');
      success = await AuthService.register(username, pin, phone: phone.isEmpty ? null : phone);
      print('LoginScreen: Registration result: $success');
      
      if (!success) {
        setState(() {
          _errorMessage = 'Username already exists';
          _isLoading = false;
        });
        return;
      }
    }

    setState(() => _isLoading = false);
    
    if (success) {
      print('LoginScreen: Success! Navigating to /home');
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF388E3C)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Column(
              children: [
                SizedBox(height: 40),
                // Logo
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(0, 8))],
                  ),
                  child: Icon(Icons.agriculture, size: 50, color: Color(0xFF2E7D32)),
                ),
                SizedBox(height: 20),
                Text(
                  'SOIL FERTILITY ADVISOR',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                Text(
                  'AI-Based System for Farmers',
                  style: TextStyle(color: Colors.lightGreen[200], fontSize: 14),
                ),
                SizedBox(height: 50),

                // Login/Register Card
                Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, 10))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Toggle buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => setState(() => _isLogin = true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _isLogin ? Color(0xFF2E7D32) : Colors.grey[300],
                                foregroundColor: _isLogin ? Colors.white : Colors.grey[700],
                                padding: EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              child: Text('LOGIN', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => setState(() => _isLogin = false),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: !_isLogin ? Color(0xFF2E7D32) : Colors.grey[300],
                                foregroundColor: !_isLogin ? Colors.white : Colors.grey[700],
                                padding: EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              child: Text('REGISTER', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 24),

                      // Username field
                      TextField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          labelText: 'Username',
                          prefixIcon: Icon(Icons.person, color: Color(0xFF2E7D32)),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Color(0xFF2E7D32), width: 2),
                          ),
                        ),
                      ),
                      SizedBox(height: 16),

                      // Phone field (only for registration)
                      if (!_isLogin) ...[
                        TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: 'Phone Number (Optional)',
                            prefixIcon: Icon(Icons.phone, color: Color(0xFF2E7D32)),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Color(0xFF2E7D32), width: 2),
                            ),
                          ),
                        ),
                        SizedBox(height: 16),
                      ],

                      // PIN field
                      TextField(
                        controller: _pinController,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: InputDecoration(
                          labelText: _isLogin ? 'PIN' : 'Create PIN (4-6 digits)',
                          prefixIcon: Icon(Icons.lock, color: Color(0xFF2E7D32)),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Color(0xFF2E7D32), width: 2),
                          ),
                          counterText: '',
                        ),
                      ),
                      SizedBox(height: 8),

                      // Error message
                      if (_errorMessage.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: Text(
                            _errorMessage,
                            style: TextStyle(color: Colors.red, fontSize: 13),
                            textAlign: TextAlign.center,
                          ),
                        ),

                      SizedBox(height: 16),

                      // Submit button
                      ElevatedButton(
                        onPressed: _isLoading ? null : _handleSubmit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: _isLoading
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Text(
                                _isLogin ? 'LOGIN' : 'CREATE ACCOUNT',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 30),
                Text(
                  'Offline-First System\nWorks without internet',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _pinController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}
