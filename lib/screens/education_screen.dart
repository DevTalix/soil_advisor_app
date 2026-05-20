import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../languages/app_localizations.dart';

class EducationScreen extends StatefulWidget {
  final Locale locale;
  EducationScreen({required this.locale});

  @override
  _EducationScreenState createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  String selectedCategory = 'all';
  List<Map<String, dynamic>> content = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadContent();
  }

  Future<void> _loadContent() async {
    setState(() => isLoading = true);
    final data = selectedCategory == 'all'
        ? await DatabaseHelper.instance.getEducationContent()
        : await DatabaseHelper.instance.getEducationContent(category: selectedCategory);
    setState(() {
      content = data;
      isLoading = false;
    });
  }

  void _changeCategory(String category) {
    setState(() => selectedCategory = category);
    _loadContent();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isLuganda = widget.locale.languageCode == 'lg';

    return Scaffold(
      appBar: AppBar(
        title: Text(isLuganda ? 'Okuyiga ku Bulimi' : 'Education Hub'),
        backgroundColor: Color(0xFF2E7D32),
      ),
      body: Column(
        children: [
          // Category filter
          Container(
            height: 60,
            color: Colors.white,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _categoryChip('all', isLuganda ? 'Byonna' : 'All', Icons.apps),
                _categoryChip('fertilizer', isLuganda ? 'Ebigimusa' : 'Fertilizer', Icons.inventory),
                _categoryChip('crop', isLuganda ? 'Ebirime' : 'Crops', Icons.grass),
                _categoryChip('pest', isLuganda ? 'Ebiwuka' : 'Pest Control', Icons.bug_report),
                _categoryChip('soil', isLuganda ? 'Ettaka' : 'Soil Health', Icons.landscape),
              ],
            ),
          ),
          Divider(height: 1),

          // Content list
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : content.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.school, size: 80, color: Colors.grey[300]),
                            SizedBox(height: 16),
                            Text('No content available', style: TextStyle(fontSize: 16, color: Colors.grey[400])),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.all(16),
                        itemCount: content.length,
                        itemBuilder: (context, index) {
                          final item = content[index];
                          final title = isLuganda ? item['title_lg'] : item['title_en'];
                          final contentText = isLuganda ? item['content_lg'] : item['content_en'];
                          final category = item['category'];

                          return Card(
                            margin: EdgeInsets.only(bottom: 12),
                            child: InkWell(
                              onTap: () => _showContentDetail(item),
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: _getCategoryColor(category).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(_getCategoryIcon(category), size: 14, color: _getCategoryColor(category)),
                                              SizedBox(width: 4),
                                              Text(
                                                category.toUpperCase(),
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: _getCategoryColor(category),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Spacer(),
                                        if (item['media_type'] != null)
                                          Icon(
                                            item['media_type'] == 'video' ? Icons.play_circle : Icons.image,
                                            color: Colors.grey[400],
                                            size: 20,
                                          ),
                                      ],
                                    ),
                                    SizedBox(height: 12),
                                    Text(
                                      title,
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      contentText.split('\n').first,
                                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Text(
                                          isLuganda ? 'Soma Ebisingawo' : 'Read More',
                                          style: TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.bold, fontSize: 12),
                                        ),
                                        Icon(Icons.arrow_forward, size: 14, color: Color(0xFF2E7D32)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _categoryChip(String category, String label, IconData icon) {
    final isSelected = selectedCategory == category;
    return Padding(
      padding: EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isSelected ? Colors.white : Color(0xFF2E7D32)),
            SizedBox(width: 6),
            Text(label),
          ],
        ),
        onSelected: (_) => _changeCategory(category),
        selectedColor: Color(0xFF2E7D32),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Color(0xFF2E7D32),
          fontWeight: FontWeight.bold,
        ),
        backgroundColor: Colors.grey[100],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'fertilizer':
        return Colors.brown;
      case 'crop':
        return Colors.green;
      case 'pest':
        return Colors.red;
      case 'soil':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'fertilizer':
        return Icons.inventory;
      case 'crop':
        return Icons.grass;
      case 'pest':
        return Icons.bug_report;
      case 'soil':
        return Icons.landscape;
      default:
        return Icons.info;
    }
  }

  void _showContentDetail(Map<String, dynamic> item) {
    final isLuganda = widget.locale.languageCode == 'lg';
    final title = isLuganda ? item['title_lg'] : item['title_en'];
    final contentText = isLuganda ? item['content_lg'] : item['content_en'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.all(24),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.close),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(item['category']).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_getCategoryIcon(item['category']), size: 16, color: _getCategoryColor(item['category'])),
                          SizedBox(width: 6),
                          Text(
                            item['category'].toUpperCase(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _getCategoryColor(item['category']),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),

                    // Media placeholder
                    if (item['media_type'] != null)
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                item['media_type'] == 'video' ? Icons.play_circle_outline : Icons.image_outlined,
                                size: 60,
                                color: Colors.grey[400],
                              ),
                              SizedBox(height: 8),
                              Text(
                                item['media_type'] == 'video'
                                    ? (isLuganda ? 'Vidiyo (Ejja Okutekebwawo)' : 'Video (Coming Soon)')
                                    : (isLuganda ? 'Ekifaananyi (Ejja Okutekebwawo)' : 'Image (Coming Soon)'),
                                style: TextStyle(color: Colors.grey[500], fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                    SizedBox(height: 20),

                    // Content
                    Text(
                      contentText,
                      style: TextStyle(fontSize: 15, height: 1.6, color: Colors.grey[800]),
                    ),
                    SizedBox(height: 30),

                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              // TODO: Implement bookmark
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(isLuganda ? 'Eterekeddwa' : 'Bookmarked')),
                              );
                            },
                            icon: Icon(Icons.bookmark_border),
                            label: Text(isLuganda ? 'Tereka' : 'Bookmark'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Color(0xFF2E7D32),
                              side: BorderSide(color: Color(0xFF2E7D32)),
                              padding: EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              // TODO: Implement share
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(isLuganda ? 'Gabana' : 'Share feature coming soon')),
                              );
                            },
                            icon: Icon(Icons.share),
                            label: Text(isLuganda ? 'Gabana' : 'Share'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF2E7D32),
                              padding: EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
