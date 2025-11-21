import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../constants/app_constants.dart';

class OpenAIService {
  final String _apiKey;
  final String _model;
  final http.Client _client;

  OpenAIService({
    String? apiKey,
    String? model,
    http.Client? client,
  })  : _apiKey = apiKey ?? dotenv.env['OPENAI_API_KEY'] ?? '',
        _model = model ?? dotenv.env['OPENAI_MODEL'] ?? AppConstants.defaultModel,
        _client = client ?? http.Client();

  /// Generate text completion using OpenAI API
  Future<String> generateCompletion({
    required String prompt,
    double temperature = 0.7,
    int maxTokens = 500,
  }) async {
    if (_apiKey.isEmpty) {
      throw Exception('OpenAI API key not configured. Please add it to your .env file.');
    }

    try {
      final response = await _client.post(
        Uri.parse('${AppConstants.openAIBaseUrl}${AppConstants.chatCompletionsEndpoint}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': _model,
          'messages': [
            {
              'role': 'system',
              'content': 'You are a professional resume writer with expertise in creating ATS-friendly, compelling resume content.',
            },
            {
              'role': 'user',
              'content': prompt,
            },
          ],
          'temperature': temperature,
          'max_tokens': maxTokens,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'].trim();
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception('OpenAI API Error: ${errorData['error']['message']}');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Failed to generate AI content: $e');
    }
  }

  /// Expand work experience using AI
  Future<List<String>> expandWorkExperience({
    required String jobTitle,
    required String company,
    required String rawInput,
  }) async {
    final prompt = AppConstants.experiencePrompt
        .replaceAll('{jobTitle}', jobTitle)
        .replaceAll('{company}', company)
        .replaceAll('{rawInput}', rawInput);

    final response = await generateCompletion(prompt: prompt);
    return _parseListItems(response);
  }

  /// Expand education using AI
  Future<List<String>> expandEducation({
    required String degree,
    required String institution,
    required String rawInput,
  }) async {
    final prompt = AppConstants.educationPrompt
        .replaceAll('{degree}', degree)
        .replaceAll('{institution}', institution)
        .replaceAll('{rawInput}', rawInput);

    final response = await generateCompletion(prompt: prompt);
    return _parseListItems(response);
  }

  /// Expand project description using AI
  Future<List<String>> expandProject({
    required String title,
    required String rawInput,
  }) async {
    final prompt = AppConstants.projectPrompt
        .replaceAll('{title}', title)
        .replaceAll('{rawInput}', rawInput);

    final response = await generateCompletion(prompt: prompt);
    return _parseListItems(response);
  }

  /// Generate professional summary
  Future<String> generateSummary({
    required String context,
  }) async {
    final prompt = AppConstants.summaryPrompt.replaceAll('{context}', context);
    return await generateCompletion(prompt: prompt, maxTokens: 200);
  }

  /// Suggest skills based on experience and education
  Future<List<String>> suggestSkills({
    required String experience,
    required String education,
  }) async {
    final prompt = AppConstants.skillsOptimizationPrompt
        .replaceAll('{experience}', experience)
        .replaceAll('{education}', education);

    final response = await generateCompletion(prompt: prompt, maxTokens: 200);
    return response
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  /// Review resume and provide suggestions
  Future<List<String>> reviewResume({
    required String resumeContent,
  }) async {
    final prompt = AppConstants.resumeReviewPrompt
        .replaceAll('{resumeContent}', resumeContent);

    final response = await generateCompletion(
      prompt: prompt,
      maxTokens: 500,
      temperature: 0.5,
    );
    return _parseListItems(response);
  }

  /// Parse list items from AI response
  List<String> _parseListItems(String response) {
    return response
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .map((line) {
          // Remove common bullet point markers
          line = line.replaceFirst(RegExp(r'^[•\-*]\s*'), '');
          return line;
        })
        .where((line) => line.isNotEmpty)
        .toList();
  }

  void dispose() {
    _client.close();
  }
}
