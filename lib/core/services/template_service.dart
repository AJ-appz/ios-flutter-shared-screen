import '../../data/models/resume_template.dart';

class TemplateService {
  /// Get all available templates
  static List<ResumeTemplate> getAllTemplates() {
    return [
      const ResumeTemplate(
        id: 'professional',
        name: 'Professional',
        description: 'Clean, ATS-friendly single-column layout perfect for traditional industries',
        style: TemplateStyle.professional,
        layout: TemplateLayout.singleColumn,
        isATSFriendly: true,
        previewImageUrl: 'assets/images/professional_preview.png',
        supportedSections: [
          'Personal Information',
          'Summary',
          'Work Experience',
          'Education',
          'Skills',
        ],
        layoutConfig: {
          'headerAlignment': 'left',
          'sectionSpacing': 16.0,
          'useIcons': false,
        },
      ),
      const ResumeTemplate(
        id: 'modern',
        name: 'Modern',
        description: 'Contemporary two-column design with subtle color accents',
        style: TemplateStyle.modern,
        layout: TemplateLayout.twoColumn,
        isATSFriendly: true,
        previewImageUrl: 'assets/images/modern_preview.png',
        supportedSections: [
          'Personal Information',
          'Summary',
          'Work Experience',
          'Education',
          'Skills',
          'Projects',
        ],
        layoutConfig: {
          'headerAlignment': 'center',
          'sectionSpacing': 12.0,
          'useIcons': true,
          'leftColumnWidth': 0.35,
        },
      ),
      const ResumeTemplate(
        id: 'minimalist',
        name: 'Minimalist',
        description: 'Simple, elegant design with maximum white space',
        style: TemplateStyle.minimalist,
        layout: TemplateLayout.singleColumn,
        isATSFriendly: true,
        previewImageUrl: 'assets/images/minimalist_preview.png',
        supportedSections: [
          'Personal Information',
          'Summary',
          'Work Experience',
          'Education',
          'Skills',
        ],
        layoutConfig: {
          'headerAlignment': 'left',
          'sectionSpacing': 20.0,
          'useIcons': false,
          'minimalistMode': true,
        },
      ),
      const ResumeTemplate(
        id: 'creative',
        name: 'Creative',
        description: 'Bold design for creative professionals and designers',
        style: TemplateStyle.creative,
        layout: TemplateLayout.twoColumn,
        isATSFriendly: false,
        previewImageUrl: 'assets/images/creative_preview.png',
        supportedSections: [
          'Personal Information',
          'Summary',
          'Work Experience',
          'Education',
          'Skills',
          'Projects',
          'Certifications',
        ],
        layoutConfig: {
          'headerAlignment': 'left',
          'sectionSpacing': 14.0,
          'useIcons': true,
          'leftColumnWidth': 0.3,
          'boldSectionHeaders': true,
        },
      ),
      const ResumeTemplate(
        id: 'executive',
        name: 'Executive',
        description: 'Professional layout for senior-level positions',
        style: TemplateStyle.executive,
        layout: TemplateLayout.singleColumn,
        isATSFriendly: true,
        previewImageUrl: 'assets/images/executive_preview.png',
        supportedSections: [
          'Personal Information',
          'Summary',
          'Work Experience',
          'Education',
          'Certifications',
        ],
        layoutConfig: {
          'headerAlignment': 'center',
          'sectionSpacing': 18.0,
          'useIcons': false,
          'emphasizeSummary': true,
        },
      ),
      const ResumeTemplate(
        id: 'technical',
        name: 'Technical',
        description: 'Optimized for software engineers and technical roles',
        style: TemplateStyle.technical,
        layout: TemplateLayout.singleColumn,
        isATSFriendly: true,
        previewImageUrl: 'assets/images/technical_preview.png',
        supportedSections: [
          'Personal Information',
          'Summary',
          'Skills',
          'Work Experience',
          'Projects',
          'Education',
        ],
        layoutConfig: {
          'headerAlignment': 'left',
          'sectionSpacing': 14.0,
          'useIcons': false,
          'skillsFirst': true,
        },
      ),
    ];
  }

  /// Get all available color schemes
  static List<ColorScheme> getAllColorSchemes() {
    return [
      const ColorScheme(
        id: 'classic_blue',
        name: 'Classic Blue',
        primaryColor: '#1e3a8a',
        secondaryColor: '#3b82f6',
        accentColor: '#60a5fa',
        textColor: '#1f2937',
        backgroundColor: '#ffffff',
        headerTextColor: '#ffffff',
        linkColor: '#2563eb',
      ),
      const ColorScheme(
        id: 'professional_gray',
        name: 'Professional Gray',
        primaryColor: '#374151',
        secondaryColor: '#6b7280',
        accentColor: '#9ca3af',
        textColor: '#111827',
        backgroundColor: '#ffffff',
        headerTextColor: '#ffffff',
        linkColor: '#4b5563',
      ),
      const ColorScheme(
        id: 'modern_purple',
        name: 'Modern Purple',
        primaryColor: '#7c3aed',
        secondaryColor: '#a78bfa',
        accentColor: '#c4b5fd',
        textColor: '#1f2937',
        backgroundColor: '#ffffff',
        headerTextColor: '#ffffff',
        linkColor: '#8b5cf6',
      ),
      const ColorScheme(
        id: 'elegant_green',
        name: 'Elegant Green',
        primaryColor: '#047857',
        secondaryColor: '#10b981',
        accentColor: '#6ee7b7',
        textColor: '#1f2937',
        backgroundColor: '#ffffff',
        headerTextColor: '#ffffff',
        linkColor: '#059669',
      ),
      const ColorScheme(
        id: 'warm_orange',
        name: 'Warm Orange',
        primaryColor: '#ea580c',
        secondaryColor: '#f97316',
        accentColor: '#fb923c',
        textColor: '#1f2937',
        backgroundColor: '#ffffff',
        headerTextColor: '#ffffff',
        linkColor: '#dc2626',
      ),
      const ColorScheme(
        id: 'minimal_black',
        name: 'Minimal Black',
        primaryColor: '#000000',
        secondaryColor: '#404040',
        accentColor: '#737373',
        textColor: '#171717',
        backgroundColor: '#ffffff',
        headerTextColor: '#ffffff',
        linkColor: '#262626',
      ),
      const ColorScheme(
        id: 'navy_gold',
        name: 'Navy & Gold',
        primaryColor: '#1e40af',
        secondaryColor: '#f59e0b',
        accentColor: '#fbbf24',
        textColor: '#1f2937',
        backgroundColor: '#ffffff',
        headerTextColor: '#ffffff',
        linkColor: '#1e3a8a',
      ),
      const ColorScheme(
        id: 'teal_modern',
        name: 'Teal Modern',
        primaryColor: '#0f766e',
        secondaryColor: '#14b8a6',
        accentColor: '#5eead4',
        textColor: '#1f2937',
        backgroundColor: '#ffffff',
        headerTextColor: '#ffffff',
        linkColor: '#0d9488',
      ),
    ];
  }

  /// Get template by ID
  static ResumeTemplate? getTemplateById(String id) {
    try {
      return getAllTemplates().firstWhere((template) => template.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get color scheme by ID
  static ColorScheme? getColorSchemeById(String id) {
    try {
      return getAllColorSchemes().firstWhere((scheme) => scheme.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get default template
  static ResumeTemplate getDefaultTemplate() {
    return getAllTemplates().first;
  }

  /// Get default color scheme
  static ColorScheme getDefaultColorScheme() {
    return getAllColorSchemes().first;
  }
}
