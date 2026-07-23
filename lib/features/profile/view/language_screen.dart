import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/service/app_state_service.dart';
import '../../../utils/widgets/parent_bg_widget.dart';

class LanguageModel {
  final String code;
  final String nativeName;
  final String englishName;

  const LanguageModel({
    required this.code,
    required this.nativeName,
    required this.englishName,
  });
}

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedCode = 'en';
  String _searchQuery = '';

  static const List<LanguageModel> _languages = [
    LanguageModel(code: 'en', nativeName: 'English', englishName: 'English'),
    LanguageModel(code: 'hi', nativeName: 'हिन्दी', englishName: 'Hindi'),
    LanguageModel(code: 'ta', nativeName: 'தமிழ்', englishName: 'Tamil'),
    LanguageModel(code: 'te', nativeName: 'తెలుగు', englishName: 'Telugu'),
    LanguageModel(code: 'kn', nativeName: 'ಕನ್ನಡ', englishName: 'Kannada'),
    LanguageModel(code: 'ml', nativeName: 'മലയാളം', englishName: 'Malayalam'),
    LanguageModel(code: 'mr', nativeName: 'मराठी', englishName: 'Marathi'),
    LanguageModel(code: 'bn', nativeName: 'বাংলা', englishName: 'Bengali'),
    LanguageModel(code: 'gu', nativeName: 'ગુજરાતી', englishName: 'Gujarati'),
    LanguageModel(code: 'pa', nativeName: 'ਪੰਜਾਬੀ', englishName: 'Punjabi'),
  ];

  @override
  void initState() {
    super.initState();
    _selectedCode = AppStateService.to().locale?.languageCode ?? 'en';
    _searchCtrl.addListener(() {
      setState(() {
        _searchQuery = _searchCtrl.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onApply() {
    AppStateService.to().changeLocale(_selectedCode);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final filteredLanguages = _languages.where((lang) {
      if (_searchQuery.isEmpty) return true;
      return lang.englishName.toLowerCase().contains(_searchQuery) ||
          lang.nativeName.toLowerCase().contains(_searchQuery);
    }).toList();

    return Scaffold(
      body: ParentBgWidget(
        title: 'Language',
        showBackArrow: true,
        onBackPressed: () => context.pop(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              // Search Input
              Container(
                height: 44,
                margin: const EdgeInsets.only(top: 10, bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                  boxShadow: const [
                    BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                  ],
                ),
                child: TextField(
                  controller: _searchCtrl,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
                  decoration: const InputDecoration(
                    hintText: 'Search language',
                    hintStyle: TextStyle(fontSize: 14, color: Color(0xFF9CA3AF)),
                    prefixIcon: Icon(Icons.search, color: Color(0xFF9CA3AF), size: 20),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),

              // Language List (Scrollable)
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      ...filteredLanguages.asMap().entries.map((entry) {
                        final index = entry.key;
                        final lang = entry.value;
                        final isSelected = lang.code == _selectedCode;

                        return Column(
                          children: [
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedCode = lang.code;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.themePink.withValues(alpha: 0.08)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected ? AppColors.themePink : const Color(0xFFE2E8F0),
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          lang.nativeName,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: isSelected ? AppColors.themePink : Colors.black,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          lang.englishName,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Icon(
                                      isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                                      color: isSelected ? AppColors.themePink : const Color(0xFFCBD5E1),
                                      size: 22,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (index < filteredLanguages.length - 1)
                              const SizedBox(height: 12),
                          ],
                        );
                      }),

                      // Helper Footer Text (scrolls with list, positioned right below Punjabi)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'App menus, buttons and notifications will switch to the selected language. Farmer partner and execution agency updates remain in the language they were originally posted in.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                            fontSize: 12,
                            height: 1.4,
                          ),
                          textAlign: TextAlign.start,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Apply Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _onApply,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.themePink,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Apply',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
