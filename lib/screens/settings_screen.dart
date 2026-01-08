import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../providers/university_provider.dart';
import '../providers/auth_provider.dart';
import '../services/export_service.dart';
import 'university_detail_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final universityProvider = context.watch<UniversityProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          // User Info Card
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30.r,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: Icon(
                      authProvider.isCounselor ? Icons.admin_panel_settings : Icons.person,
                      size: 30.sp,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          authProvider.isCounselor ? 'Counselor' : 'Student',
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          authProvider.isCounselor
                              ? 'Full access mode'
                              : 'View-only mode',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 24.h),

          // Favorites Section
          Text(
            'My Wishlist',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: universityProvider.favorites.isEmpty
                ? Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      children: [
                        Icon(
                          Icons.favorite_border,
                          size: 48.sp,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'No favorites yet',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          'Tap the heart icon on universities to save them here',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.grey[500],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: universityProvider.favorites.map((university) {
                      return ListTile(
                        leading: const Icon(Icons.school),
                        title: Text(university.name),
                        subtitle: Text(university.location),
                        trailing: IconButton(
                          icon: const Icon(Icons.favorite, color: Colors.red),
                          onPressed: () {
                            universityProvider.toggleFavorite(university.id);
                          },
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => UniversityDetailScreen(
                                university: university,
                              ),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
          ),

          SizedBox(height: 24.h),

          // Language Section
          Text(
            'Language',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          Consumer<LocaleProvider>(
            builder: (context, localeProvider, child) {
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('English'),
                      trailing: localeProvider.locale.languageCode == 'en'
                          ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                          : const Text('EN'),
                      onTap: () => localeProvider.setLocale(const Locale('en')),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Francais'),
                      trailing: localeProvider.locale.languageCode == 'fr'
                          ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                          : const Text('FR'),
                      onTap: () => localeProvider.setLocale(const Locale('fr')),
                    ),
                  ],
                ),
              );
            },
          ),

          SizedBox(height: 24.h),

          // Export Section (Counselor only)
          if (authProvider.isCounselor) ...[
            Text(
              'Export Data',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: ListTile(
                leading: const Icon(Icons.table_chart),
                title: const Text('Export All to CSV'),
                subtitle: const Text('Download all universities as CSV'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _exportAllToCSV(context),
              ),
            ),
            SizedBox(height: 24.h),
          ],

          // Logout Button
          SizedBox(
            width: double.infinity,
            height: 50.h,
            child: OutlinedButton.icon(
              onPressed: () {
                authProvider.logout();
              },
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ),

          SizedBox(height: 24.h),

          // About Section
          Center(
            child: Column(
              children: [
                Text(
                  'UniCriteria v1.0.0',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey[500],
                  ),
                ),
                Text(
                  'Paul Valery School, Meknes',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportAllToCSV(BuildContext context) async {
    final exportService = ExportService();
    final universities = context.read<UniversityProvider>().universities;

    if (universities.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No universities to export')),
      );
      return;
    }

    try {
      final filePath = await exportService.exportAllToCSV(universities);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Exported to: $filePath'),
            action: SnackBarAction(
              label: 'Share',
              onPressed: () => exportService.shareFile(filePath),
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }
}
