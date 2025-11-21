import 'package:freezed_annotation/freezed_annotation.dart';

part 'resume_data.freezed.dart';
part 'resume_data.g.dart';

@freezed
class ResumeData with _$ResumeData {
  const factory ResumeData({
    @Default('') String id,
    required PersonalInfo personalInfo,
    @Default([]) List<WorkExperience> workExperience,
    @Default([]) List<Education> education,
    @Default([]) List<String> skills,
    @Default([]) List<Project> projects,
    @Default([]) List<Certification> certifications,
    String? summary,
    String? templateId,
    String? colorSchemeId,
    @Default(false) bool isAIGenerated,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _ResumeData;

  factory ResumeData.fromJson(Map<String, dynamic> json) =>
      _$ResumeDataFromJson(json);
}

@freezed
class PersonalInfo with _$PersonalInfo {
  const factory PersonalInfo({
    @Default('') String fullName,
    @Default('') String email,
    @Default('') String phone,
    String? address,
    String? city,
    String? state,
    String? zipCode,
    String? linkedIn,
    String? github,
    String? website,
    String? portfolio,
  }) = _PersonalInfo;

  factory PersonalInfo.fromJson(Map<String, dynamic> json) =>
      _$PersonalInfoFromJson(json);
}

@freezed
class WorkExperience with _$WorkExperience {
  const factory WorkExperience({
    @Default('') String id,
    @Default('') String jobTitle,
    @Default('') String company,
    String? location,
    String? startDate,
    String? endDate,
    @Default(false) bool isCurrentJob,
    @Default([]) List<String> responsibilities,
    String? rawInput, // Original user input before AI expansion
    @Default(false) bool isAIExpanded,
  }) = _WorkExperience;

  factory WorkExperience.fromJson(Map<String, dynamic> json) =>
      _$WorkExperienceFromJson(json);
}

@freezed
class Education with _$Education {
  const factory Education({
    @Default('') String id,
    @Default('') String degree,
    @Default('') String institution,
    String? location,
    String? startDate,
    String? endDate,
    String? gpa,
    @Default([]) List<String> achievements,
    String? rawInput,
    @Default(false) bool isAIExpanded,
  }) = _Education;

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);
}

@freezed
class Project with _$Project {
  const factory Project({
    @Default('') String id,
    @Default('') String title,
    String? description,
    @Default([]) List<String> technologies,
    String? link,
    String? startDate,
    String? endDate,
    String? rawInput,
    @Default(false) bool isAIExpanded,
  }) = _Project;

  factory Project.fromJson(Map<String, dynamic> json) =>
      _$ProjectFromJson(json);
}

@freezed
class Certification with _$Certification {
  const factory Certification({
    @Default('') String id,
    @Default('') String name,
    @Default('') String issuer,
    String? date,
    String? expiryDate,
    String? credentialId,
    String? credentialUrl,
  }) = _Certification;

  factory Certification.fromJson(Map<String, dynamic> json) =>
      _$CertificationFromJson(json);
}
