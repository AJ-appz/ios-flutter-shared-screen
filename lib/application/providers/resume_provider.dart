import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/resume_data.dart';
import '../../data/models/resume_template.dart';
import '../../core/services/template_service.dart';

part 'resume_provider.g.dart';

/// Current resume data provider
@riverpod
class CurrentResume extends _$CurrentResume {
  @override
  ResumeData build() {
    return ResumeData(
      id: const Uuid().v4(),
      personalInfo: const PersonalInfo(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      templateId: TemplateService.getDefaultTemplate().id,
      colorSchemeId: TemplateService.getDefaultColorScheme().id,
    );
  }

  void updatePersonalInfo(PersonalInfo info) {
    state = state.copyWith(
      personalInfo: info,
      updatedAt: DateTime.now(),
    );
  }

  void addWorkExperience(WorkExperience experience) {
    state = state.copyWith(
      workExperience: [...state.workExperience, experience],
      updatedAt: DateTime.now(),
    );
  }

  void updateWorkExperience(int index, WorkExperience experience) {
    final updated = List<WorkExperience>.from(state.workExperience);
    updated[index] = experience;
    state = state.copyWith(
      workExperience: updated,
      updatedAt: DateTime.now(),
    );
  }

  void removeWorkExperience(int index) {
    final updated = List<WorkExperience>.from(state.workExperience);
    updated.removeAt(index);
    state = state.copyWith(
      workExperience: updated,
      updatedAt: DateTime.now(),
    );
  }

  void addEducation(Education education) {
    state = state.copyWith(
      education: [...state.education, education],
      updatedAt: DateTime.now(),
    );
  }

  void updateEducation(int index, Education education) {
    final updated = List<Education>.from(state.education);
    updated[index] = education;
    state = state.copyWith(
      education: updated,
      updatedAt: DateTime.now(),
    );
  }

  void removeEducation(int index) {
    final updated = List<Education>.from(state.education);
    updated.removeAt(index);
    state = state.copyWith(
      education: updated,
      updatedAt: DateTime.now(),
    );
  }

  void addProject(Project project) {
    state = state.copyWith(
      projects: [...state.projects, project],
      updatedAt: DateTime.now(),
    );
  }

  void updateProject(int index, Project project) {
    final updated = List<Project>.from(state.projects);
    updated[index] = project;
    state = state.copyWith(
      projects: updated,
      updatedAt: DateTime.now(),
    );
  }

  void removeProject(int index) {
    final updated = List<Project>.from(state.projects);
    updated.removeAt(index);
    state = state.copyWith(
      projects: updated,
      updatedAt: DateTime.now(),
    );
  }

  void updateSkills(List<String> skills) {
    state = state.copyWith(
      skills: skills,
      updatedAt: DateTime.now(),
    );
  }

  void addSkill(String skill) {
    if (!state.skills.contains(skill)) {
      state = state.copyWith(
        skills: [...state.skills, skill],
        updatedAt: DateTime.now(),
      );
    }
  }

  void removeSkill(String skill) {
    state = state.copyWith(
      skills: state.skills.where((s) => s != skill).toList(),
      updatedAt: DateTime.now(),
    );
  }

  void addCertification(Certification certification) {
    state = state.copyWith(
      certifications: [...state.certifications, certification],
      updatedAt: DateTime.now(),
    );
  }

  void updateCertification(int index, Certification certification) {
    final updated = List<Certification>.from(state.certifications);
    updated[index] = certification;
    state = state.copyWith(
      certifications: updated,
      updatedAt: DateTime.now(),
    );
  }

  void removeCertification(int index) {
    final updated = List<Certification>.from(state.certifications);
    updated.removeAt(index);
    state = state.copyWith(
      certifications: updated,
      updatedAt: DateTime.now(),
    );
  }

  void updateSummary(String summary) {
    state = state.copyWith(
      summary: summary,
      updatedAt: DateTime.now(),
    );
  }

  void selectTemplate(String templateId) {
    state = state.copyWith(
      templateId: templateId,
      updatedAt: DateTime.now(),
    );
  }

  void selectColorScheme(String colorSchemeId) {
    state = state.copyWith(
      colorSchemeId: colorSchemeId,
      updatedAt: DateTime.now(),
    );
  }

  void markAsAIGenerated() {
    state = state.copyWith(
      isAIGenerated: true,
      updatedAt: DateTime.now(),
    );
  }

  void reset() {
    state = ResumeData(
      id: const Uuid().v4(),
      personalInfo: const PersonalInfo(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      templateId: TemplateService.getDefaultTemplate().id,
      colorSchemeId: TemplateService.getDefaultColorScheme().id,
    );
  }
}

/// Selected template provider
@riverpod
ResumeTemplate? selectedTemplate(SelectedTemplateRef ref) {
  final resume = ref.watch(currentResumeProvider);
  return TemplateService.getTemplateById(resume.templateId ?? '');
}

/// Selected color scheme provider
@riverpod
ColorScheme? selectedColorScheme(SelectedColorSchemeRef ref) {
  final resume = ref.watch(currentResumeProvider);
  return TemplateService.getColorSchemeById(resume.colorSchemeId ?? '');
}

/// Available templates provider
@riverpod
List<ResumeTemplate> availableTemplates(AvailableTemplatesRef ref) {
  return TemplateService.getAllTemplates();
}

/// Available color schemes provider
@riverpod
List<ColorScheme> availableColorSchemes(AvailableColorSchemesRef ref) {
  return TemplateService.getAllColorSchemes();
}
