import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/providers/resume_provider.dart';
import '../../data/models/resume_data.dart';

class PersonalInfoForm extends ConsumerStatefulWidget {
  const PersonalInfoForm({super.key});

  @override
  ConsumerState<PersonalInfoForm> createState() => _PersonalInfoFormState();
}

class _PersonalInfoFormState extends ConsumerState<PersonalInfoForm> {
  late TextEditingController _fullNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _linkedInController;
  late TextEditingController _githubController;
  late TextEditingController _websiteController;

  @override
  void initState() {
    super.initState();
    final personalInfo = ref.read(currentResumeProvider).personalInfo;

    _fullNameController = TextEditingController(text: personalInfo.fullName);
    _emailController = TextEditingController(text: personalInfo.email);
    _phoneController = TextEditingController(text: personalInfo.phone);
    _cityController = TextEditingController(text: personalInfo.city);
    _stateController = TextEditingController(text: personalInfo.state);
    _linkedInController = TextEditingController(text: personalInfo.linkedIn);
    _githubController = TextEditingController(text: personalInfo.github);
    _websiteController = TextEditingController(text: personalInfo.website);
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _linkedInController.dispose();
    _githubController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  void _updatePersonalInfo() {
    ref.read(currentResumeProvider.notifier).updatePersonalInfo(
      PersonalInfo(
        fullName: _fullNameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        city: _cityController.text.isEmpty ? null : _cityController.text,
        state: _stateController.text.isEmpty ? null : _stateController.text,
        linkedIn: _linkedInController.text.isEmpty ? null : _linkedInController.text,
        github: _githubController.text.isEmpty ? null : _githubController.text,
        website: _websiteController.text.isEmpty ? null : _websiteController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  Text(
                    'Basic Information',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _fullNameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name *',
                      prefixIcon: Icon(Icons.person),
                    ),
                    onChanged: (_) => _updatePersonalInfo(),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email *',
                      prefixIcon: Icon(Icons.email),
                    ),
                    onChanged: (_) => _updatePersonalInfo(),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone *',
                      prefixIcon: Icon(Icons.phone),
                    ),
                    onChanged: (_) => _updatePersonalInfo(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Location (Optional)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _cityController,
                          decoration: const InputDecoration(
                            labelText: 'City',
                            prefixIcon: Icon(Icons.location_city),
                          ),
                          onChanged: (_) => _updatePersonalInfo(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _stateController,
                          decoration: const InputDecoration(
                            labelText: 'State',
                          ),
                          onChanged: (_) => _updatePersonalInfo(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Online Presence (Optional)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _linkedInController,
                    decoration: const InputDecoration(
                      labelText: 'LinkedIn',
                      prefixIcon: Icon(Icons.link),
                      hintText: 'linkedin.com/in/yourprofile',
                    ),
                    onChanged: (_) => _updatePersonalInfo(),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _githubController,
                    decoration: const InputDecoration(
                      labelText: 'GitHub',
                      prefixIcon: Icon(Icons.code),
                      hintText: 'github.com/yourusername',
                    ),
                    onChanged: (_) => _updatePersonalInfo(),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _websiteController,
                    decoration: const InputDecoration(
                      labelText: 'Website/Portfolio',
                      prefixIcon: Icon(Icons.web),
                      hintText: 'yourwebsite.com',
                    ),
                    onChanged: (_) => _updatePersonalInfo(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
