# AI Resume Builder

A powerful iOS Flutter application that creates professional resumes using AI technology. Built with OpenAI GPT integration, this app transforms brief user inputs into polished, ATS-friendly resume content.

## Features

### 🤖 AI-Powered Content Generation
- **Smart Text Expansion**: Convert brief bullet points into professional, detailed descriptions
- **Professional Summary Generator**: AI creates compelling summaries based on your experience
- **Skill Suggestions**: Get relevant skill recommendations from your work history
- **Resume Review**: AI-powered feedback and optimization suggestions

### 📄 Multiple Resume Templates
- **Professional**: Clean, ATS-friendly single-column layout
- **Modern**: Contemporary two-column design with color accents
- **Minimalist**: Simple, elegant design with maximum white space
- **Creative**: Bold design for creative professionals
- **Executive**: Professional layout for senior-level positions
- **Technical**: Optimized for software engineers and technical roles

### 🎨 Customization
- **8 Color Schemes**: Choose from professionally designed color palettes
- **Template Switching**: Easily switch between different layouts
- **Real-time Preview**: See changes instantly before exporting

### 📱 User Experience
- **Multi-Step Form**: Intuitive step-by-step resume building process
- **Smart Field Mapping**: Intelligent form fields that understand context
- **Edit After Generation**: Modify AI-generated content as needed
- **Edge Case Handling**: Robust validation and error handling

### 📤 Export & Share
- **PDF Generation**: High-quality PDF output
- **Print Support**: Direct printing from the app
- **Share Functionality**: Easy sharing to other apps
- **ATS Optimization**: Resumes formatted to pass Applicant Tracking Systems

## Architecture

This app follows **Clean Architecture** principles with four distinct layers:

```
lib/
├── core/               # Core utilities and services
│   ├── constants/     # App-wide constants and prompts
│   ├── services/      # OpenAI, PDF, and template services
│   └── utils/         # Helper functions
├── data/              # Data layer
│   ├── models/        # Data models (Freezed)
│   └── repositories/  # Data repositories
├── domain/            # Domain layer
│   ├── entities/      # Business entities
│   └── usecases/      # Business logic
├── application/       # Application layer
│   ├── providers/     # Riverpod providers
│   └── state/         # State management
└── presentation/      # Presentation layer
    ├── screens/       # App screens
    └── widgets/       # Reusable widgets
```

## Tech Stack

- **Flutter**: Cross-platform mobile framework
- **Riverpod 3.0**: State management with code generation
- **OpenAI API**: GPT-4o-mini for text generation
- **PDF Package**: Document generation using Flutter-like widgets
- **Printing Package**: PDF preview and sharing
- **Freezed**: Immutable data classes
- **flutter_dotenv**: Environment variable management

## Prerequisites

- Flutter SDK (>=3.0.0)
- iOS development environment
- OpenAI API key

## Setup Instructions

### 1. Clone the Repository

```bash
git clone <repository-url>
cd ios-flutter-shared-screen
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure OpenAI API Key

Create a `.env` file in the project root:

```bash
cp .env.example .env
```

Edit `.env` and add your OpenAI API key:

```
OPENAI_API_KEY=sk-your-api-key-here
OPENAI_MODEL=gpt-4o-mini
```

⚠️ **Important**: Never commit your `.env` file to version control. It's already in `.gitignore`.

### 4. Generate Code

Run the code generators for Riverpod and Freezed:

```bash
dart run build_runner build --delete-conflicting-outputs
```

This will generate:
- `*.g.dart` files (Riverpod providers and JSON serialization)
- `*.freezed.dart` files (Immutable data classes)

### 5. Run the App

```bash
flutter run
```

For iOS specifically:

```bash
flutter run -d ios
```

## Project Structure Highlights

### Data Models

All data models use **Freezed** for immutability and **json_serializable** for JSON handling:

- `ResumeData`: Main resume data structure
- `PersonalInfo`: Contact and personal details
- `WorkExperience`: Job history with AI-enhanced descriptions
- `Education`: Educational background
- `Project`: Portfolio projects
- `ResumeTemplate`: Template definitions
- `ColorScheme`: Color palette configurations

### State Management

Using **Riverpod 3.0** with code generation:

- `CurrentResume`: Manages the current resume being edited
- `AIExpansionState`: Handles AI text generation states
- Auto-generated providers for templates and color schemes

### AI Integration

The `OpenAIService` provides methods for:

- Expanding work experience descriptions
- Expanding education achievements
- Expanding project descriptions
- Generating professional summaries
- Suggesting relevant skills
- Reviewing and optimizing resumes

### PDF Generation

The `PdfService` supports:

- Multiple layout types (single-column, two-column)
- Template-based rendering
- Color scheme application
- ATS-friendly formatting
- High-quality PDF output

## Usage Guide

### 1. Building Your Resume

1. **Personal Information**: Enter your basic contact details
2. **Work Experience**: Add jobs and let AI expand your descriptions
3. **Education**: Add your educational background
4. **Skills**: Add skills manually or get AI suggestions
5. **Projects**: Optionally add portfolio projects
6. **Summary**: Generate an AI-powered professional summary

### 2. AI Enhancement

When adding work experience:

1. Toggle "Use AI to enhance"
2. Enter a brief description (e.g., "Led team of 5, built microservices, improved performance")
3. Click "Generate with AI"
4. Review and save the AI-generated bullet points

### 3. Customization

1. Go to "Choose Template"
2. Browse and select from 6 professional templates
3. Switch to "Colors" tab
4. Choose from 8 color schemes

### 4. Export

1. Go to "Preview Resume"
2. Review the generated PDF
3. Use "Print/Save" to export
4. Or use "Share" to send to other apps

## Configuration

### AI Prompts

All AI prompts are defined in `lib/core/constants/app_constants.dart` and can be customized:

- `experiencePrompt`: Template for expanding work experience
- `educationPrompt`: Template for expanding education
- `projectPrompt`: Template for expanding projects
- `summaryPrompt`: Template for generating summaries
- `skillsOptimizationPrompt`: Template for suggesting skills

### Templates

Templates are defined in `lib/core/services/template_service.dart`. Each template includes:

- Layout type (single-column, two-column)
- Style configuration
- ATS compatibility flag
- Supported sections

### Color Schemes

Color schemes can be customized in `template_service.dart` with:

- Primary, secondary, and accent colors
- Text and background colors
- Header and link colors

## Development

### Running Code Generation

When you modify models or providers:

```bash
dart run build_runner watch
```

This watches for changes and regenerates code automatically.

### Testing

```bash
flutter test
```

### Building for iOS

```bash
flutter build ios
```

## API Costs

The app uses OpenAI's GPT-4o-mini model, which is cost-effective:

- Approximate cost: $0.15 per 1M input tokens, $0.60 per 1M output tokens
- Each resume generation typically uses ~500-1000 tokens
- Cost per resume: ~$0.001 - $0.002

You can switch to GPT-4o for better quality by changing `OPENAI_MODEL` in `.env`.

## Troubleshooting

### API Key Issues

If you see "OpenAI API key not configured":

1. Check that `.env` file exists in project root
2. Verify the API key is correct
3. Restart the app after adding the key

### Code Generation Issues

If you see errors about missing `.g.dart` or `.freezed.dart` files:

```bash
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### PDF Generation Issues

If PDFs aren't generating correctly:

1. Check that all required resume fields are filled
2. Verify template and color scheme are selected
3. Check console for specific error messages

## Future Enhancements

Potential features for future versions:

- [ ] Multiple resume storage and management
- [ ] Resume templates marketplace
- [ ] LinkedIn import integration
- [ ] Cover letter generation
- [ ] Resume analytics and scoring
- [ ] Collaboration features
- [ ] Cloud sync
- [ ] Multi-language support

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests and code generation
5. Submit a pull request

## License

This project is provided as-is for educational and personal use.

## Acknowledgments

- **OpenAI** for GPT API
- **Flutter** team for the framework
- **Riverpod** for state management
- **pdf** and **printing** packages for PDF generation

## Support

For issues, questions, or suggestions:

1. Check existing issues
2. Create a new issue with detailed information
3. Include Flutter doctor output for technical issues

---

Built with ❤️ using Flutter and AI