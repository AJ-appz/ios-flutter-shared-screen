import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/providers/resume_provider.dart';
import '../../data/models/resume_template.dart';

class TemplateSelectorScreen extends ConsumerStatefulWidget {
  const TemplateSelectorScreen({super.key});

  @override
  ConsumerState<TemplateSelectorScreen> createState() => _TemplateSelectorScreenState();
}

class _TemplateSelectorScreenState extends ConsumerState<TemplateSelectorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customize Your Resume'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Templates'),
            Tab(text: 'Colors'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _TemplatesTab(),
          _ColorsTab(),
        ],
      ),
    );
  }
}

class _TemplatesTab extends ConsumerWidget {
  const _TemplatesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templates = ref.watch(availableTemplatesProvider);
    final selectedTemplate = ref.watch(selectedTemplateProvider);

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: templates.length,
      itemBuilder: (context, index) {
        final template = templates[index];
        final isSelected = selectedTemplate?.id == template.id;

        return GestureDetector(
          onTap: () {
            ref.read(currentResumeProvider.notifier).selectTemplate(template.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${template.name} template selected')),
            );
          },
          child: Card(
            elevation: isSelected ? 8 : 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: isSelected
                  ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 3)
                  : BorderSide.none,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _getTemplateIcon(template.style),
                          size: 64,
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                        ),
                        if (isSelected)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Icon(
                              Icons.check_circle,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        template.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        template.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (template.isATSFriendly)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.green[100],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'ATS',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.green[700],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.blue[100],
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _getLayoutName(template.layout),
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.blue[700],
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
        );
      },
    );
  }

  IconData _getTemplateIcon(TemplateStyle style) {
    switch (style) {
      case TemplateStyle.professional:
        return Icons.business_center;
      case TemplateStyle.modern:
        return Icons.auto_awesome;
      case TemplateStyle.creative:
        return Icons.palette;
      case TemplateStyle.minimalist:
        return Icons.minimize;
      case TemplateStyle.executive:
        return Icons.corporate_fare;
      case TemplateStyle.technical:
        return Icons.code;
    }
  }

  String _getLayoutName(TemplateLayout layout) {
    switch (layout) {
      case TemplateLayout.singleColumn:
        return '1 Col';
      case TemplateLayout.twoColumn:
        return '2 Col';
      case TemplateLayout.timeline:
        return 'Timeline';
      case TemplateLayout.grid:
        return 'Grid';
    }
  }
}

class _ColorsTab extends ConsumerWidget {
  const _ColorsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorSchemes = ref.watch(availableColorSchemesProvider);
    final selectedScheme = ref.watch(selectedColorSchemeProvider);

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: colorSchemes.length,
      itemBuilder: (context, index) {
        final scheme = colorSchemes[index];
        final isSelected = selectedScheme?.id == scheme.id;

        return GestureDetector(
          onTap: () {
            ref.read(currentResumeProvider.notifier).selectColorScheme(scheme.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${scheme.name} color scheme selected')),
            );
          },
          child: Card(
            elevation: isSelected ? 8 : 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: isSelected
                  ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 3)
                  : BorderSide.none,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: _parseColor(scheme.backgroundColor),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            color: _parseColor(scheme.primaryColor),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            color: _parseColor(scheme.secondaryColor),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            color: _parseColor(scheme.accentColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          scheme.name,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (isSelected)
                        Icon(
                          Icons.check_circle,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _parseColor(String hexColor) {
    final hex = hexColor.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }
}
