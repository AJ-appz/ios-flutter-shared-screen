import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../application/providers/resume_provider.dart';
import '../../application/providers/ai_provider.dart';
import '../../data/models/resume_data.dart';

class WorkExperienceForm extends ConsumerWidget {
  const WorkExperienceForm({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resume = ref.watch(currentResumeProvider);

    return Column(
      children: [
        Expanded(
          child: resume.workExperience.isEmpty
              ? _buildEmptyState(context)
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: resume.workExperience.length,
                  itemBuilder: (context, index) {
                    return _WorkExperienceCard(
                      experience: resume.workExperience[index],
                      index: index,
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: () => _showAddDialog(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('Add Work Experience'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.work_outline,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No work experience added yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your work history and let AI enhance it',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        builder: (context, scrollController) => _WorkExperienceDialog(
          scrollController: scrollController,
        ),
      ),
    );
  }
}

class _WorkExperienceCard extends ConsumerWidget {
  final WorkExperience experience;
  final int index;

  const _WorkExperienceCard({
    required this.experience,
    required this.index,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Icon(
          Icons.work,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(
          experience.jobTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(experience.company),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () {
            ref.read(currentResumeProvider.notifier).removeWorkExperience(index);
          },
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (experience.location != null)
                  _buildInfoRow(Icons.location_on, experience.location!),
                _buildInfoRow(
                  Icons.calendar_today,
                  '${experience.startDate ?? 'N/A'} - ${experience.isCurrentJob ? 'Present' : experience.endDate ?? 'N/A'}',
                ),
                if (experience.isAIExpanded)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          size: 16,
                          color: Colors.purple[400],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'AI Enhanced',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.purple[400],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                const Text(
                  'Responsibilities:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...experience.responsibilities.map(
                  (resp) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• '),
                        Expanded(child: Text(resp)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _WorkExperienceDialog extends ConsumerStatefulWidget {
  final ScrollController scrollController;

  const _WorkExperienceDialog({required this.scrollController});

  @override
  ConsumerState<_WorkExperienceDialog> createState() => _WorkExperienceDialogState();
}

class _WorkExperienceDialogState extends ConsumerState<_WorkExperienceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _jobTitleController = TextEditingController();
  final _companyController = TextEditingController();
  final _locationController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  final _rawInputController = TextEditingController();

  bool _isCurrentJob = false;
  bool _useAI = true;
  final List<String> _responsibilities = [];

  @override
  void dispose() {
    _jobTitleController.dispose();
    _companyController.dispose();
    _locationController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _rawInputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aiState = ref.watch(aIExpansionStateProvider);

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        controller: widget.scrollController,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Add Work Experience',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _jobTitleController,
                  decoration: const InputDecoration(
                    labelText: 'Job Title *',
                    hintText: 'e.g., Senior Software Engineer',
                  ),
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _companyController,
                  decoration: const InputDecoration(
                    labelText: 'Company *',
                    hintText: 'e.g., Google',
                  ),
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    hintText: 'e.g., San Francisco, CA',
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _startDateController,
                        decoration: const InputDecoration(
                          labelText: 'Start Date',
                          hintText: 'Jan 2020',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _endDateController,
                        decoration: const InputDecoration(
                          labelText: 'End Date',
                          hintText: 'Dec 2023',
                        ),
                        enabled: !_isCurrentJob,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  value: _isCurrentJob,
                  onChanged: (value) {
                    setState(() {
                      _isCurrentJob = value ?? false;
                      if (_isCurrentJob) {
                        _endDateController.clear();
                      }
                    });
                  },
                  title: const Text('I currently work here'),
                  contentPadding: EdgeInsets.zero,
                ),
                const Divider(),
                const SizedBox(height: 8),
                SwitchListTile(
                  value: _useAI,
                  onChanged: (value) {
                    setState(() {
                      _useAI = value;
                    });
                  },
                  title: const Text('Use AI to enhance'),
                  subtitle: const Text(
                    'Let AI expand your brief description into professional bullet points',
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 16),
                if (_useAI) ...[
                  TextFormField(
                    controller: _rawInputController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Brief Description *',
                      hintText:
                          'e.g., Led team of 5 engineers, built microservices, improved performance by 40%',
                      alignLabelWithHint: true,
                    ),
                    validator: (value) =>
                        value?.isEmpty ?? true ? 'Required for AI enhancement' : null,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: aiState.isLoading ? null : _expandWithAI,
                    icon: aiState.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome),
                    label: Text(aiState.isLoading ? 'Generating...' : 'Generate with AI'),
                  ),
                  if (_responsibilities.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'AI-Generated Responsibilities:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ..._responsibilities.map(
                      (resp) => Card(
                        child: ListTile(
                          leading: const Icon(Icons.check_circle, color: Colors.green),
                          title: Text(resp),
                          dense: true,
                        ),
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _responsibilities.isNotEmpty || !_useAI
                            ? _save
                            : null,
                        child: const Text('Save'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _expandWithAI() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final responsibilities = await ref
          .read(aIExpansionStateProvider.notifier)
          .expandWorkExperience(
            jobTitle: _jobTitleController.text,
            company: _companyController.text,
            rawInput: _rawInputController.text,
          );

      setState(() {
        _responsibilities.clear();
        _responsibilities.addAll(responsibilities);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('AI content generated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final experience = WorkExperience(
      id: const Uuid().v4(),
      jobTitle: _jobTitleController.text,
      company: _companyController.text,
      location: _locationController.text.isEmpty ? null : _locationController.text,
      startDate: _startDateController.text.isEmpty ? null : _startDateController.text,
      endDate: _endDateController.text.isEmpty ? null : _endDateController.text,
      isCurrentJob: _isCurrentJob,
      responsibilities: _useAI ? _responsibilities : [],
      rawInput: _useAI ? _rawInputController.text : null,
      isAIExpanded: _useAI && _responsibilities.isNotEmpty,
    );

    ref.read(currentResumeProvider.notifier).addWorkExperience(experience);
    Navigator.pop(context);
  }
}
