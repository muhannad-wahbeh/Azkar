import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/extensions/string_extensions.dart';
import '../widgets/empty_state_widget.dart';
import 'search_controller.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _textController;
  AdhkarSearchController get controller => Get.find<AdhkarSearchController>();

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'البحث',
          style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800),
        ),
      ),
      body: Column(
        children: [
          Hero(
            tag: 'adhkar_search',
            child: Material(
              color: Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _textController,
                  autofocus: true,
                  textDirection: TextDirection.rtl,
                  textInputAction: TextInputAction.search,
                  onChanged: controller.updateQuery,
                  onSubmitted: controller.submit,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: IconButton(
                      tooltip: 'مسح',
                      onPressed: () {
                        _textController.clear();
                        controller.updateQuery('');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
                    hintText: 'ابحث في الفئات والأذكار',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.query.value.trim().isEmpty) {
                return _RecentSearches(
                  controller: controller,
                  textController: _textController,
                );
              }
              if (controller.isSearching.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.results.value.isEmpty) {
                return const EmptyStateWidget(
                  icon: Icons.search_off_rounded,
                  title: 'لا توجد نتائج',
                );
              }

              final categories = controller.results.value.categories;
              final adhkar = controller.results.value.adhkar;
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  if (categories.isNotEmpty) ...[
                    const _SectionTitle('الفئات'),
                    for (final category in categories)
                      ListTile(
                        leading: const Icon(Icons.folder_rounded),
                        title: Text(
                          category.category,
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        subtitle: Text(
                          '${category.dhikrCount.toArabicString()} ذكرا',
                        ),
                        onTap: () => controller.openCategory(category),
                      ),
                  ],
                  if (adhkar.isNotEmpty) ...[
                    const _SectionTitle('الأذكار'),
                    for (final dhikr in adhkar)
                      Card(
                        elevation: 0,
                        child: ListTile(
                          title: Text(
                            dhikr.text.preview(130),
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 19,
                              height: 1.65,
                            ),
                          ),
                          subtitle: Text(
                            dhikr.categoryName,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                          ),
                          onTap: () => controller.openDhikr(dhikr),
                        ),
                      ),
                  ],
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _RecentSearches extends StatelessWidget {
  const _RecentSearches({
    required this.controller,
    required this.textController,
  });

  final AdhkarSearchController controller;
  final TextEditingController textController;

  @override
  Widget build(BuildContext context) {
    if (controller.recentSearches.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.search_rounded,
        title: 'ابدأ البحث',
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _SectionTitle('عمليات بحث حديثة'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final query in controller.recentSearches)
              ActionChip(
                label: Text(query),
                avatar: const Icon(Icons.history_rounded),
                onPressed: () {
                  textController.text = query;
                  controller.submit(query);
                },
              ),
          ],
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontWeight: FontWeight.w900,
          fontSize: 18,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
