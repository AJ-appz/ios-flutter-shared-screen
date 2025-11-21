import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/providers/resume_provider.dart';
import '../../application/providers/ai_provider.dart';

class SkillsForm extends ConsumerStatefulWidget {
  const SkillsForm({super.key});

  @override
  ConsumerState<SkillsForm> createState() => _SkillsFormState();
}

class _SkillsFormState extends ConsumerState<SkillsForm> {
  final _skillController = TextEditingController();

  @override
  void dispose() {
    _skillController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resume = ref.watch(currentResumeProvider);
    final aiState = ref.watch(aIExpansionStateProvider);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.psychology),
                      const SizedBox(width: 8),
                      Text(
                        'AI Skill Suggestions',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Let AI suggest relevant skills based on your experience',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: aiState.isLoading ? null : _suggestSkills,
                    icon: aiState.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome),
                    label: Text(aiState.isLoading ? 'Generating...' : 'Suggest Skills'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _skillController,
                  decoration: const InputDecoration(
                    labelText: 'Add Skill',
                    hintText: 'e.g., Flutter, Python, Leadership',
                  ),
                  onSubmitted: (_) => _addSkill(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _addSkill,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Your Skills (${resume.skills.length})',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: resume.skills.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lightbulb_outline, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text('No skills added yet', style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                  )
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: resume.skills.map((skill) {
                      return Chip(
                        label: Text(skill),
                        deleteIcon: const Icon(Icons.close, size: 18),
                        onDeleted: () {
                          ref.read(currentResumeProvider.notifier).removeSkill(skill);
                        },
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  void _addSkill() {
    final skill = _skillController.text.trim();
    if (skill.isNotEmpty) {
      ref.read(currentResumeProvider.notifier).addSkill(skill);
      _skillController.clear();
    }
  }

  Future<void> _suggestSkills() async {
    final resume = ref.read(currentResumeProvider);

    final experience = resume.workExperience
        .map((e) => '${e.jobTitle} at ${e.company}: ${e.responsibilities.join(', ')}')
        .join('\n');

    final education = resume.education
        .map((e) => '${e.degree} from ${e.institution}')
        .join('\n');

    if (experience.isEmpty && education.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add work experience or education first')),
      );
      return;
    }

    try {
      final skills = await ref.read(aIExpansionStateProvider.notifier).suggestSkills(
            experience: experience,
            education: education,
          );

      if (mounted) {
        _showSkillSuggestions(skills);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _showSkillSuggestions(List<String> suggestions) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('AI Skill Suggestions'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: suggestions.length,
            itemBuilder: (context, index) {
              final skill = suggestions[index];
              final resume = ref.read(currentResumeProvider);
              final alreadyAdded = resume.skills.contains(skill);

              return ListTile(
                title: Text(skill),
                trailing: alreadyAdded
                    ? const Icon(Icons.check, color: Colors.green)
                    : IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () {
                          ref.read(currentResumeProvider.notifier).addSkill(skill);
                        },
                      ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              for (final skill in suggestions) {
                ref.read(currentResumeProvider.notifier).addSkill(skill);
              }
              Navigator.pop(context);
            },
            child: const Text('Add All'),
          ),
        ],
      ),
    );
  }
}
