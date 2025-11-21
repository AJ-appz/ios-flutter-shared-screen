class AppConstants {
  // App Info
  static const String appName = 'AI Resume Builder';
  static const String appVersion = '1.0.0';

  // API
  static const String openAIBaseUrl = 'https://api.openai.com/v1';
  static const String chatCompletionsEndpoint = '/chat/completions';

  // OpenAI Models
  static const String defaultModel = 'gpt-4o-mini';
  static const String advancedModel = 'gpt-4o';

  // Storage Keys
  static const String resumesStorageKey = 'saved_resumes';
  static const String templatesStorageKey = 'templates';
  static const String colorSchemesStorageKey = 'color_schemes';
  static const String userPreferencesKey = 'user_preferences';

  // Resume Sections
  static const List<String> standardSections = [
    'Personal Information',
    'Summary',
    'Work Experience',
    'Education',
    'Skills',
    'Projects',
    'Certifications',
  ];

  // AI Prompts
  static const String summaryPrompt = '''
You are a professional resume writer. Based on the following information, create a compelling professional summary (2-3 sentences) that highlights key achievements and skills:

{context}

Write only the summary text, nothing else.
''';

  static const String experiencePrompt = '''
You are a professional resume writer. Expand the following work experience into 3-5 compelling bullet points that highlight achievements, responsibilities, and impact. Use action verbs and quantify results when possible.

Job Title: {jobTitle}
Company: {company}
Raw Input: {rawInput}

Write only the bullet points, one per line, starting with "• ". Do not include any other text or explanations.
''';

  static const String educationPrompt = '''
You are a professional resume writer. Expand the following education entry into 2-3 compelling bullet points highlighting academic achievements, relevant coursework, honors, or activities.

Degree: {degree}
Institution: {institution}
Raw Input: {rawInput}

Write only the bullet points, one per line, starting with "• ". Do not include any other text or explanations.
''';

  static const String projectPrompt = '''
You are a professional resume writer. Expand the following project into 2-3 compelling bullet points that highlight the problem solved, technologies used, and impact/results.

Project Title: {title}
Raw Input: {rawInput}

Write only the bullet points, one per line, starting with "• ". Do not include any other text or explanations.
''';

  static const String skillsOptimizationPrompt = '''
You are a professional resume writer. Based on the following work experience and education, suggest 10-15 relevant skills categorized appropriately (Technical Skills, Soft Skills, etc.). Focus on industry-standard terminology and ATS-friendly keywords.

Work Experience:
{experience}

Education:
{education}

Return only a comma-separated list of skills, nothing else.
''';

  static const String resumeReviewPrompt = '''
You are a professional resume reviewer. Review the following resume content and provide specific suggestions for improvement. Focus on:
1. ATS optimization
2. Action verb usage
3. Quantifiable achievements
4. Grammar and clarity
5. Industry-specific keywords

Resume Content:
{resumeContent}

Provide 3-5 specific, actionable suggestions in a bulleted list.
''';

  // PDF Settings
  static const double pdfPageWidth = 595.0; // A4 width in points
  static const double pdfPageHeight = 842.0; // A4 height in points
  static const double pdfMargin = 40.0;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double cardBorderRadius = 12.0;
  static const double buttonBorderRadius = 8.0;

  // Validation
  static const int maxSummaryLength = 500;
  static const int maxResponsibilityLength = 200;
  static const int minResponsibilities = 1;
  static const int maxResponsibilities = 10;
  static const int maxSkills = 20;

  // Error Messages
  static const String networkErrorMessage = 'Network error. Please check your connection and try again.';
  static const String apiErrorMessage = 'AI service error. Please try again later.';
  static const String validationErrorMessage = 'Please fill in all required fields.';
  static const String saveErrorMessage = 'Failed to save resume. Please try again.';
}
