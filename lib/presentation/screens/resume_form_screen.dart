import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../application/providers/resume_provider.dart';
import '../../application/providers/ai_provider.dart';
import '../../data/models/resume_data.dart';
import '../widgets/personal_info_form.dart';
import '../widgets/work_experience_form.dart';
import '../widgets/education_form.dart';
import '../widgets/skills_form.dart';
import '../widgets/projects_form.dart';

class ResumeFormScreen extends ConsumerStatefulWidget {
  const ResumeFormScreen({super.key});

  @override
  ConsumerState<ResumeFormScreen> createState() => _ResumeFormScreenState();
}

class _ResumeFormScreenState extends ConsumerState<ResumeFormScreen> {
  int _currentStep = 0;

  final List<String> _stepTitles = [
    'Personal Info',
    'Work Experience',
    'Education',
    'Skills',
    'Projects',
    'Summary',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Build Your Resume'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _showResetDialog();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress Indicator
          _buildProgressIndicator(),

          // Step Content
          Expanded(
            child: _buildStepContent(),
          ),

          // Navigation Buttons
          _buildNavigationButtons(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        border: Border(
          bottom: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (int i = 0; i < _stepTitles.length; i++) ...[
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= _currentStep
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                if (i < _stepTitles.length - 1) const SizedBox(width: 4),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Step ${_currentStep + 1} of ${_stepTitles.length}: ${_stepTitles[_currentStep]}',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return const PersonalInfoForm();
      case 1:
        return const WorkExperienceForm();
      case 2:
        return const EducationForm();
      case 3:
        return const SkillsForm();
      case 4:
        return const ProjectsForm();
      case 5:
        return _buildSummaryStep();
      default:
        return const SizedBox();
    }
  }

  Widget _buildSummaryStep() {
    final resume = ref.watch(currentResumeProvider);
    final aiState = ref.watch(aIExpansionStateProvider);

    return SingleChildScrollView(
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
                      Icon(
                        Icons.psychology,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'AI-Generated Summary',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Let AI create a compelling professional summary based on your experience and skills.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: aiState.isLoading ? null : _generateSummary,
                    icon: aiState.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome),
                    label: Text(aiState.isLoading ? 'Generating...' : 'Generate Summary'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: TextEditingController(text: resume.summary ?? ''),
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Professional Summary',
              hintText: 'A brief summary of your professional background and key achievements...',
              alignLabelWithHint: true,
            ),
            onChanged: (value) {
              ref.read(currentResumeProvider.notifier).updateSummary(value);
            },
          ),
          const SizedBox(height: 16),
          Text(
            'Review Your Resume',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildReviewCard(
            'Personal Information',
            resume.personalInfo.fullName.isEmpty
                ? 'Not completed'
                : '${resume.personalInfo.fullName}\n${resume.personalInfo.email}',
            resume.personalInfo.fullName.isNotEmpty,
          ),
          _buildReviewCard(
            'Work Experience',
            '${resume.workExperience.length} entries',
            resume.workExperience.isNotEmpty,
          ),
          _buildReviewCard(
            'Education',
            '${resume.education.length} entries',
            resume.education.isNotEmpty,
          ),
          _buildReviewCard(
            'Skills',
            '${resume.skills.length} skills',
            resume.skills.isNotEmpty,
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(String title, String content, bool isComplete) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          isComplete ? Icons.check_circle : Icons.radio_button_unchecked,
          color: isComplete ? Colors.green : Colors.grey,
        ),
        title: Text(title),
        subtitle: Text(content),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    _currentStep--;
                  });
                },
                child: const Text('Previous'),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                if (_currentStep < _stepTitles.length - 1) {
                  setState(() {
                    _currentStep++;
                  });
                } else {
                  _completeForm();
                }
              },
              child: Text(_currentStep < _stepTitles.length - 1 ? 'Next' : 'Complete'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generateSummary() async {
    final resume = ref.read(currentResumeProvider);

    // Build context from experience and education
    final context = StringBuffer();

    if (resume.workExperience.isNotEmpty) {
      context.writeln('Work Experience:');
      for (final exp in resume.workExperience) {
        context.writeln('${exp.jobTitle} at ${exp.company}');
        if (exp.responsibilities.isNotEmpty) {
          context.writeln(exp.responsibilities.join('. '));
        }
      }
    }

    if (resume.education.isNotEmpty) {
      context.writeln('\nEducation:');
      for (final edu in resume.education) {
        context.writeln('${edu.degree} from ${edu.institution}');
      }
    }

    if (resume.skills.isNotEmpty) {
      context.writeln('\nSkills: ${resume.skills.join(', ')}');
    }

    try {
      final summary = await ref
          .read(aIExpansionStateProvider.notifier)
          .generateSummary(context.toString());

      if (mounted) {
        ref.read(currentResumeProvider.notifier).updateSummary(summary);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Summary generated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating summary: $e')),
        );
      }
    }
  }

  void _completeForm() {
    final resume = ref.read(currentResumeProvider);

    if (resume.personalInfo.fullName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add your personal information')),
      );
      setState(() {
        _currentStep = 0;
      });
      return;
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Resume information saved! Now choose a template or preview.'),
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Resume'),
        content: const Text('Are you sure you want to clear all resume data?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(currentResumeProvider.notifier).reset();
              Navigator.pop(context);
              setState(() {
                _currentStep = 0;
              });
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
