import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../providers/university_provider.dart';
import '../providers/locale_provider.dart';
import '../models/university.dart';
import 'university_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<String> _suggestions = [];
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UniversityProvider>().loadUniversities();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    final provider = context.read<UniversityProvider>();
    provider.search(query);

    if (query.isNotEmpty) {
      setState(() {
        _suggestions = provider.getSuggestions(query);
        _showSuggestions = _suggestions.isNotEmpty;
      });
    } else {
      setState(() {
        _suggestions = [];
        _showSuggestions = false;
      });
    }
  }

  void _selectSuggestion(String suggestion) {
    _searchController.text = suggestion;
    setState(() => _showSuggestions = false);
    context.read<UniversityProvider>().search(suggestion);

    // Save to recent searches
    context.read<UniversityProvider>().addRecentSearch(suggestion);
  }

  @override
  Widget build(BuildContext context) {
    final localeProvider = context.watch<LocaleProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('UniCriteria'),
        centerTitle: true,
        actions: [
          // Language toggle
          TextButton(
            onPressed: () {
              final newLocale = localeProvider.locale.languageCode == 'en'
                  ? const Locale('fr')
                  : const Locale('en');
              localeProvider.setLocale(newLocale);
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).colorScheme.primary),
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: Text(
                localeProvider.locale.languageCode.toUpperCase(),
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: Column(
        children: [
          // Search bar with autocomplete
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: localeProvider.locale.languageCode == 'en'
                        ? 'Search universities...'
                        : 'Rechercher des universites...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                  onChanged: _onSearchChanged,
                  onTap: () {
                    if (_suggestions.isNotEmpty) {
                      setState(() => _showSuggestions = true);
                    }
                  },
                ),

                // Autocomplete suggestions
                if (_showSuggestions)
                  Container(
                    margin: EdgeInsets.only(top: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: _suggestions.map((suggestion) {
                        return ListTile(
                          dense: true,
                          leading: const Icon(Icons.search, size: 20),
                          title: Text(suggestion),
                          onTap: () => _selectSuggestion(suggestion),
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          ),

          // University list
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _showSuggestions = false),
              child: Consumer<UniversityProvider>(
                builder: (context, provider, child) {
                  final universities = provider.searchResults;

                  if (universities.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.school_outlined,
                            size: 64.sp,
                            color: Colors.grey[400],
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            provider.searchQuery.isNotEmpty
                                ? (localeProvider.locale.languageCode == 'en'
                                    ? 'No universities found'
                                    : 'Aucune universite trouvee')
                                : (localeProvider.locale.languageCode == 'en'
                                    ? 'No universities yet'
                                    : 'Pas encore d\'universites'),
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    itemCount: universities.length,
                    itemBuilder: (context, index) {
                      final university = universities[index];
                      return _buildUniversityCard(university, provider);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUniversityCard(University university, UniversityProvider provider) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(12.w),
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            Icons.school,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Text(
          university.name,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          university.location,
          style: TextStyle(
            fontSize: 14.sp,
            color: Colors.grey[600],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                university.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: university.isFavorite ? Colors.red : Colors.grey,
              ),
              onPressed: () {
                provider.toggleFavorite(university.id);
              },
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  UniversityDetailScreen(university: university),
            ),
          );
        },
      ),
    );
  }
}
