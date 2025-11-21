# Development Guide

## Project Overview

This AI Resume Builder is a comprehensive Flutter application that demonstrates modern mobile development practices combined with AI integration. The app transforms basic resume information into professionally formatted, ATS-friendly PDF resumes.

## Key Technical Decisions

### 1. PDF Generation Approach

**Decision**: Use the `pdf` package for document generation

**Rationale**:
- Widget-based API similar to Flutter's Widget tree
- Full control over layout and styling
- ATS-friendly output (plain text, no complex graphics)
- Works well with the `printing` package for preview/share

**Alternatives Considered**:
- HTML to PDF conversion: Less control, harder to ensure ATS compatibility
- Image stitching: Not ATS-friendly, larger file sizes
- Pre-made templates: Less flexible, harder to customize

### 2. State Management

**Decision**: Riverpod 3.0 with code generation

**Rationale**:
- Compile-time safety reduces runtime errors
- No BuildContext dependency
- Excellent testing support
- Modern code generation approach
- Better than Provider for larger apps

**Key Providers**:
- `CurrentResume`: Central state for resume data
- `AIExpansionState`: Manages AI generation states
- Template and color scheme providers

### 3. AI Integration

**Decision**: Direct OpenAI API integration with `http` package

**Rationale**:
- Full control over API calls and error handling
- Ability to customize prompts precisely
- Cost-effective with GPT-4o-mini
- Simple implementation without heavy dependencies

**Prompt Engineering**:
- Specific, task-focused prompts
- Consistent output format expectations
- Temperature tuned for professional content (0.7)
- Token limits to control costs

### 4. Data Models

**Decision**: Freezed for immutable data classes

**Rationale**:
- Immutability ensures data integrity
- copyWith for easy updates
- JSON serialization built-in
- Pattern matching capabilities
- Reduced boilerplate

### 5. Architecture Pattern

**Decision**: Clean Architecture with 4 layers

**Rationale**:
- Clear separation of concerns
- Testable business logic
- Easy to modify and extend
- Follows Flutter best practices

## Code Organization

### File Naming Conventions

- Models: `snake_case.dart` (e.g., `resume_data.dart`)
- Screens: `*_screen.dart` (e.g., `home_screen.dart`)
- Widgets: `*_form.dart` or descriptive names
- Services: `*_service.dart`
- Providers: `*_provider.dart`

### Import Organization

1. Dart imports
2. Flutter imports
3. Package imports
4. Relative imports

Example:
```dart
import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/resume_data.dart';
```

## AI Prompt Engineering

### Best Practices

1. **Be Specific**: Clearly define the expected output format
2. **Provide Context**: Include relevant information (job title, company, etc.)
3. **Set Boundaries**: Use token limits and temperature settings
4. **Handle Errors**: Always have fallback behavior

### Example Prompts

#### Work Experience Expansion
```
You are a professional resume writer. Expand the following work experience into 3-5 compelling bullet points that highlight achievements, responsibilities, and impact. Use action verbs and quantify results when possible.

Job Title: {jobTitle}
Company: {company}
Raw Input: {rawInput}

Write only the bullet points, one per line, starting with "• ". Do not include any other text or explanations.
```

**Why this works**:
- Establishes role context
- Provides all necessary information
- Specifies exact output format
- Limits scope to bullet points only

### Parsing AI Responses

The app includes robust parsing logic to extract structured data:

```dart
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
```

## PDF Generation Deep Dive

### Template Rendering

The `PdfService` supports two main layouts:

1. **Single Column**: Traditional resume format
   - Header at top
   - Sections stacked vertically
   - Best for ATS compatibility

2. **Two Column**: Modern format
   - Left column: Skills, Education
   - Right column: Experience, Projects
   - More visual appeal

### Color Implementation

Colors are parsed from hex strings:

```dart
PdfColor _parseColor(String hexColor) {
  final hex = hexColor.replaceAll('#', '');
  final r = int.parse(hex.substring(0, 2), radix: 16);
  final g = int.parse(hex.substring(2, 4), radix: 16);
  final b = int.parse(hex.substring(4, 6), radix: 16);
  return PdfColor.fromInt(0xFF000000 | (r << 16) | (g << 8) | b);
}
```

### ATS Optimization

To ensure ATS compatibility:

1. **Use standard fonts**: No custom or decorative fonts
2. **Simple layouts**: Avoid tables, text boxes, headers/footers
3. **Clear headings**: Standard section names
4. **Plain text**: No images or graphics for content
5. **Single column preferred**: Easier for ATS to parse

## Performance Considerations

### State Updates

- Minimal rebuilds using Riverpod's granular state management
- Form inputs use local state, only updating global state on completion
- PDF generation happens asynchronously

### Memory Management

- PDF data is generated on-demand
- Large lists use ListView.builder for lazy loading
- Images and assets are not included in PDF (ATS optimization)

### Network Efficiency

- Single API call per AI generation
- No unnecessary retries
- Clear loading states to prevent duplicate calls

## Testing Strategy

### Unit Tests
- Data models (Freezed equality)
- Service methods (OpenAI, PDF)
- State management (Riverpod)

### Widget Tests
- Form validation
- User interactions
- Navigation flows

### Integration Tests
- Full resume creation flow
- PDF generation
- AI integration

### Example Test

```dart
test('WorkExperience model creates correctly', () {
  final exp = WorkExperience(
    id: '123',
    jobTitle: 'Developer',
    company: 'Tech Co',
  );

  expect(exp.jobTitle, 'Developer');
  expect(exp.company, 'Tech Co');
});
```

## Error Handling

### AI Service Errors

```dart
try {
  final result = await service.expandWorkExperience(...);
  return result;
} catch (e) {
  if (e is Exception) rethrow;
  throw Exception('Failed to generate AI content: $e');
}
```

### PDF Generation Errors

- Validate all required fields before generation
- Provide clear error messages
- Allow retry without losing data

### Network Errors

- Show user-friendly error messages
- Suggest checking internet connection
- Provide retry option

## Environment Configuration

### Development
- Use `.env` file for API keys
- Never commit API keys
- Use GPT-4o-mini for cost efficiency

### Production
- Implement proper secret management
- Consider rate limiting
- Add usage analytics
- Implement caching for templates

## Common Development Tasks

### Adding a New Template

1. Add template definition to `TemplateService.getAllTemplates()`
2. Implement layout in `PdfService._build*Layout()`
3. Add preview image to assets
4. Update template selector UI if needed

### Adding a New AI Feature

1. Add prompt constant to `AppConstants`
2. Add method to `OpenAIService`
3. Create provider in `AIProvider`
4. Implement UI in appropriate screen/widget

### Modifying Resume Data Model

1. Update model in `resume_data.dart`
2. Run code generation: `dart run build_runner build --delete-conflicting-outputs`
3. Update form widgets
4. Update PDF rendering logic

## Debugging Tips

### Code Generation Issues

```bash
# Clean and regenerate
flutter clean
rm -rf .dart_tool
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### AI Not Working

1. Check `.env` file exists
2. Verify API key is correct
3. Check network connectivity
4. Review console for API errors
5. Verify OpenAI account has credits

### PDF Not Generating

1. Check all required fields are filled
2. Verify template and color scheme are selected
3. Look for console errors
4. Test with minimal data first

## Performance Optimization

### Code Generation

Use `--delete-conflicting-outputs` flag to avoid conflicts:

```bash
dart run build_runner build --delete-conflicting-outputs
```

For development, use watch mode:

```bash
dart run build_runner watch
```

### Build Optimization

For production builds:

```bash
flutter build ios --release --obfuscate --split-debug-info=build/debug-info
```

## Future Technical Improvements

1. **Offline Support**: Local storage with Hive or SQLite
2. **Cloud Sync**: Firebase integration for multi-device access
3. **Advanced Templates**: More layout options
4. **Analytics**: Track usage patterns
5. **Caching**: Cache AI responses to reduce costs
6. **Batch Operations**: Generate multiple resume variants
7. **A/B Testing**: Test different AI prompts
8. **Performance Monitoring**: Add Firebase Performance Monitoring

## Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Riverpod Documentation](https://riverpod.dev/)
- [PDF Package Documentation](https://pub.dev/packages/pdf)
- [OpenAI API Documentation](https://platform.openai.com/docs)
- [Freezed Documentation](https://pub.dev/packages/freezed)

## Contributing Guidelines

1. Follow the existing code structure
2. Run code generation after model changes
3. Write tests for new features
4. Update documentation
5. Use meaningful commit messages
6. Create feature branches
7. Submit pull requests with clear descriptions

## Code Style

- Use `const` constructors where possible
- Prefer `final` over `var`
- Use meaningful variable names
- Add comments for complex logic
- Follow Flutter style guide
- Use trailing commas for better diffs

## Commit Message Format

```
<type>: <subject>

<body>

<footer>
```

Types:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation
- `style`: Code style changes
- `refactor`: Code refactoring
- `test`: Adding tests
- `chore`: Maintenance tasks

Example:
```
feat: Add AI-powered skill suggestions

- Implement skill suggestion API call
- Add UI for displaying suggestions
- Include logic to filter existing skills

Closes #123
```
