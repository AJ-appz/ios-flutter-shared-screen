import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../core/services/openai_service.dart';

part 'ai_provider.g.dart';

/// OpenAI service provider
@riverpod
OpenAIService openAIService(OpenAIServiceRef ref) {
  return OpenAIService();
}

/// AI text expansion state
@riverpod
class AIExpansionState extends _$AIExpansionState {
  @override
  AsyncValue<String> build() {
    return const AsyncValue.data('');
  }

  /// Expand work experience
  Future<List<String>> expandWorkExperience({
    required String jobTitle,
    required String company,
    required String rawInput,
  }) async {
    state = const AsyncValue.loading();

    try {
      final service = ref.read(openAIServiceProvider);
      final result = await service.expandWorkExperience(
        jobTitle: jobTitle,
        company: company,
        rawInput: rawInput,
      );
      state = AsyncValue.data(result.join('\n'));
      return result;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  /// Expand education
  Future<List<String>> expandEducation({
    required String degree,
    required String institution,
    required String rawInput,
  }) async {
    state = const AsyncValue.loading();

    try {
      final service = ref.read(openAIServiceProvider);
      final result = await service.expandEducation(
        degree: degree,
        institution: institution,
        rawInput: rawInput,
      );
      state = AsyncValue.data(result.join('\n'));
      return result;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  /// Expand project
  Future<List<String>> expandProject({
    required String title,
    required String rawInput,
  }) async {
    state = const AsyncValue.loading();

    try {
      final service = ref.read(openAIServiceProvider);
      final result = await service.expandProject(
        title: title,
        rawInput: rawInput,
      );
      state = AsyncValue.data(result.join('\n'));
      return result;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  /// Generate professional summary
  Future<String> generateSummary(String context) async {
    state = const AsyncValue.loading();

    try {
      final service = ref.read(openAIServiceProvider);
      final result = await service.generateSummary(context: context);
      state = AsyncValue.data(result);
      return result;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  /// Suggest skills
  Future<List<String>> suggestSkills({
    required String experience,
    required String education,
  }) async {
    state = const AsyncValue.loading();

    try {
      final service = ref.read(openAIServiceProvider);
      final result = await service.suggestSkills(
        experience: experience,
        education: education,
      );
      state = AsyncValue.data(result.join(', '));
      return result;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  /// Review resume
  Future<List<String>> reviewResume(String resumeContent) async {
    state = const AsyncValue.loading();

    try {
      final service = ref.read(openAIServiceProvider);
      final result = await service.reviewResume(resumeContent: resumeContent);
      state = AsyncValue.data(result.join('\n'));
      return result;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }
}
