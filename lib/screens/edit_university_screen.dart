import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../models/university.dart';
import '../models/admission_criteria.dart';
import '../providers/university_provider.dart';

class EditUniversityScreen extends StatefulWidget {
  final University? university;

  const EditUniversityScreen({super.key, this.university});

  @override
  State<EditUniversityScreen> createState() => _EditUniversityScreenState();
}

class _EditUniversityScreenState extends State<EditUniversityScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _locationController;
  late TextEditingController _websiteController;
  List<_CriteriaItem> _criteriaItems = [];

  bool get isEditing => widget.university != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.university?.name ?? '');
    _locationController = TextEditingController(text: widget.university?.location ?? '');
    _websiteController = TextEditingController(text: widget.university?.website ?? '');

    if (isEditing) {
      // Load existing criteria
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final criteria = context
            .read<UniversityProvider>()
            .getCriteriaForUniversity(widget.university!.id);
        setState(() {
          _criteriaItems = criteria.map((c) => _CriteriaItem.fromCriteria(c)).toList();
        });
      });
    } else {
      // Default criteria for new university
      _criteriaItems = _getDefaultCriteria();
    }
  }

  List<_CriteriaItem> _getDefaultCriteria() {
    return [
      _CriteriaItem(name: 'Academic GPA', value: 'High school transcript', weight: 1.0, isRequired: true),
      _CriteriaItem(name: 'SAT/ACT Scores', value: 'Standardized test scores', weight: 0.8, isRequired: false),
      _CriteriaItem(name: 'Personal Essay', value: 'Personal statement', weight: 0.9, isRequired: true),
      _CriteriaItem(name: 'Recommendations', value: 'Teacher and counselor letters', weight: 0.7, isRequired: true),
      _CriteriaItem(name: 'Extracurricular Activities', value: 'Leadership and involvement', weight: 0.8, isRequired: true),
      _CriteriaItem(name: 'Interview', value: 'Alumni or admissions interview', weight: 0.5, isRequired: false),
    ];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit University' : 'Add University'),
        actions: [
          TextButton(
            onPressed: _saveUniversity,
            child: const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Info Section
              Text(
                'Basic Information',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12.h),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'University Name *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Name is required' : null,
              ),
              SizedBox(height: 12.h),

              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Location (City, State) *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Location is required' : null,
              ),
              SizedBox(height: 12.h),

              TextFormField(
                controller: _websiteController,
                decoration: const InputDecoration(
                  labelText: 'Website',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.url,
              ),

              SizedBox(height: 24.h),

              // Criteria Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Admission Criteria',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle),
                    onPressed: _addCriteria,
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Text(
                'Drag to reorder by importance. Top = most important.',
                style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
              ),
              SizedBox(height: 12.h),

              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _criteriaItems.length,
                onReorder: _reorderCriteria,
                itemBuilder: (context, index) {
                  final item = _criteriaItems[index];
                  return _buildCriteriaCard(index, item);
                },
              ),

              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCriteriaCard(int index, _CriteriaItem item) {
    return Card(
      key: ValueKey('criteria_$index'),
      margin: EdgeInsets.only(bottom: 8.h),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 28.w,
                  height: 28.w,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: TextFormField(
                    initialValue: item.name,
                    decoration: const InputDecoration(
                      labelText: 'Criteria Name',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (value) => item.name = value,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _removeCriteria(index),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            TextFormField(
              initialValue: item.value,
              decoration: const InputDecoration(
                labelText: 'Description/Value',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (value) => item.value = value,
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weight: ${(item.weight * 100).toInt()}%',
                        style: TextStyle(fontSize: 12.sp),
                      ),
                      Slider(
                        value: item.weight,
                        min: 0.0,
                        max: 1.0,
                        divisions: 10,
                        onChanged: (value) {
                          setState(() => item.weight = value);
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 16.w),
                Column(
                  children: [
                    Text('Required', style: TextStyle(fontSize: 12.sp)),
                    Switch(
                      value: item.isRequired,
                      onChanged: (value) {
                        setState(() => item.isRequired = value);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _addCriteria() {
    setState(() {
      _criteriaItems.add(_CriteriaItem(
        name: 'New Criteria',
        value: '',
        weight: 0.5,
        isRequired: false,
      ));
    });
  }

  void _removeCriteria(int index) {
    setState(() {
      _criteriaItems.removeAt(index);
    });
  }

  void _reorderCriteria(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final item = _criteriaItems.removeAt(oldIndex);
      _criteriaItems.insert(newIndex, item);
    });
  }

  void _saveUniversity() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<UniversityProvider>();
    final universityId = widget.university?.id ??
        DateTime.now().millisecondsSinceEpoch.toString();

    final university = University(
      id: universityId,
      name: _nameController.text,
      location: _locationController.text,
      website: _websiteController.text.isNotEmpty ? _websiteController.text : null,
      createdAt: widget.university?.createdAt,
      isFavorite: widget.university?.isFavorite ?? false,
    );

    if (isEditing) {
      await provider.updateUniversity(university);

      // Delete old criteria and add new ones
      final oldCriteria = provider.getCriteriaForUniversity(universityId);
      for (final c in oldCriteria) {
        await provider.deleteCriteria(c.id);
      }
    } else {
      await provider.addUniversity(university);
    }

    // Add criteria with weights based on order
    for (int i = 0; i < _criteriaItems.length; i++) {
      final item = _criteriaItems[i];
      // Calculate weight based on position (first item gets highest weight)
      final positionWeight = 1.0 - (i * 0.1);
      final finalWeight = item.weight > 0 ? item.weight : positionWeight.clamp(0.1, 1.0);

      final criteria = AdmissionCriteria(
        id: '${universityId}_${DateTime.now().millisecondsSinceEpoch}_$i',
        universityId: universityId,
        name: item.name,
        value: item.value,
        weight: finalWeight,
        isRequired: item.isRequired,
      );
      await provider.addCriteria(criteria);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }
}

class _CriteriaItem {
  String name;
  String value;
  double weight;
  bool isRequired;
  String? note;

  _CriteriaItem({
    required this.name,
    required this.value,
    required this.weight,
    required this.isRequired,
    this.note,
  });

  factory _CriteriaItem.fromCriteria(AdmissionCriteria c) {
    return _CriteriaItem(
      name: c.name,
      value: c.value,
      weight: c.weight,
      isRequired: c.isRequired,
      note: c.note,
    );
  }
}
