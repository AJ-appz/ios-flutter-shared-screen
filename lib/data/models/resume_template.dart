import 'package:freezed_annotation/freezed_annotation.dart';

part 'resume_template.freezed.dart';
part 'resume_template.g.dart';

enum TemplateStyle {
  professional,
  modern,
  creative,
  minimalist,
  executive,
  technical,
}

enum TemplateLayout {
  singleColumn,
  twoColumn,
  timeline,
  grid,
}

@freezed
class ResumeTemplate with _$ResumeTemplate {
  const factory ResumeTemplate({
    required String id,
    required String name,
    required String description,
    required TemplateStyle style,
    required TemplateLayout layout,
    @Default(true) bool isATSFriendly,
    required String previewImageUrl,
    @Default([]) List<String> supportedSections,
    @Default({}) Map<String, dynamic> layoutConfig,
  }) = _ResumeTemplate;

  factory ResumeTemplate.fromJson(Map<String, dynamic> json) =>
      _$ResumeTemplateFromJson(json);
}

@freezed
class ColorScheme with _$ColorScheme {
  const factory ColorScheme({
    required String id,
    required String name,
    required String primaryColor,
    required String secondaryColor,
    required String accentColor,
    required String textColor,
    required String backgroundColor,
    String? headerTextColor,
    String? linkColor,
  }) = _ColorScheme;

  factory ColorScheme.fromJson(Map<String, dynamic> json) =>
      _$ColorSchemeFromJson(json);
}
