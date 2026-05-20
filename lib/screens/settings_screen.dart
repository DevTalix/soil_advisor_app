import 'package:flutter/material.dart';
import '../languages/app_localizations.dart';
import 'farm_profile_screen.dart';
import '../services/auth_service.dart';

class SettingsScreen extends StatelessWidget {
  final Locale locale;
  final Function(String) changeLanguage;

  SettingsScreen({required this.locale, required this.changeLanguage});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.get('settings')),
        backgroundColor: Colors.green[700],
        actions: [
          IconButton(
            icon: Icon(Icons.agriculture),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => FarmProfileScreen()));
            },
            tooltip: 'Farm Profiles',
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Logout'),
                  content: Text('Are you sure you want to logout?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: Text('CANCEL')),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: Text('LOGOUT'),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await AuthService.logout();
                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              }
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          // Language Setting
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.language, color: Colors.green[700]),
                      SizedBox(width: 12),
                      Text(loc.get('language'), style: TextStyle(fontSize: 16)),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        'EN',
                        style: TextStyle(
                          fontWeight: locale.languageCode == 'en'
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      Switch(
                        value: locale.languageCode == 'lg',
                        onChanged: (val) {
                          changeLanguage(val ? 'lg' : 'en');
                        },
                        activeColor: Colors.green,
                      ),
                      Text(
                        'LG',
                        style: TextStyle(
                          fontWeight: locale.languageCode == 'lg'
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 12),

          // About Card
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info, color: Colors.green[700]),
                      SizedBox(width: 12),
                      Text('About', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text('AI-Based Soil Fertility & Crop Advisor System'),
                  SizedBox(height: 4),
                  Text('Version 1.0', style: TextStyle(color: Colors.grey)),
                  SizedBox(height: 4),
                  Text('Ndejje University - BIT Final Year Project'),
                  SizedBox(height: 8),
                  Text(
                    'Developed for smallholder farmers in Bamunanika Sub-County, Luwero District.',
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 12),

          // Features Card
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.checklist, color: Colors.green[700]),
                      SizedBox(width: 12),
                      Text('Features', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  SizedBox(height: 12),
                  _featureItem('Soil moisture analysis'),
                  _featureItem('Crop recommendations'),
                  _featureItem('Fertilizer guidance'),
                  _featureItem('Yield estimation'),
                  _featureItem('Soil passport card'),
                  _featureItem('PDF report generation'),
                  _featureItem('Voice output (Text-to-Speech)'),
                  _featureItem('Offline functionality'),
                  _featureItem('Multilingual (English & Luganda)'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _featureItem(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(Icons.check, size: 16, color: Colors.green),
          SizedBox(width: 8),
          Text(text, style: TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}