import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../data/models/resume_data.dart';
import '../../data/models/resume_template.dart';

class PdfService {
  /// Generate PDF from resume data
  Future<Uint8List> generateResumePdf({
    required ResumeData resumeData,
    required ResumeTemplate template,
    required ColorScheme colorScheme,
  }) async {
    final pdf = pw.Document();

    // Parse colors
    final primaryColor = _parseColor(colorScheme.primaryColor);
    final secondaryColor = _parseColor(colorScheme.secondaryColor);
    final accentColor = _parseColor(colorScheme.accentColor);
    final textColor = _parseColor(colorScheme.textColor);

    // Select layout based on template
    switch (template.layout) {
      case TemplateLayout.singleColumn:
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(40),
            build: (context) => _buildSingleColumnLayout(
              resumeData: resumeData,
              template: template,
              primaryColor: primaryColor,
              secondaryColor: secondaryColor,
              textColor: textColor,
            ),
          ),
        );
        break;
      case TemplateLayout.twoColumn:
        pdf.addPage(
          pw.MultiPage(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(40),
            build: (context) => [
              _buildTwoColumnLayout(
                resumeData: resumeData,
                template: template,
                primaryColor: primaryColor,
                secondaryColor: secondaryColor,
                accentColor: accentColor,
                textColor: textColor,
              ),
            ],
          ),
        );
        break;
      default:
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(40),
            build: (context) => _buildSingleColumnLayout(
              resumeData: resumeData,
              template: template,
              primaryColor: primaryColor,
              secondaryColor: secondaryColor,
              textColor: textColor,
            ),
          ),
        );
    }

    return pdf.save();
  }

  /// Build single column layout
  pw.Widget _buildSingleColumnLayout({
    required ResumeData resumeData,
    required ResumeTemplate template,
    required PdfColor primaryColor,
    required PdfColor secondaryColor,
    required PdfColor textColor,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Header
        _buildHeader(
          personalInfo: resumeData.personalInfo,
          primaryColor: primaryColor,
          alignment: template.layoutConfig['headerAlignment'] == 'center'
              ? pw.CrossAxisAlignment.center
              : pw.CrossAxisAlignment.start,
        ),
        pw.SizedBox(height: 20),

        // Summary
        if (resumeData.summary != null && resumeData.summary!.isNotEmpty) ...[
          _buildSectionTitle('Professional Summary', primaryColor),
          pw.SizedBox(height: 8),
          pw.Text(
            resumeData.summary!,
            style: pw.TextStyle(fontSize: 10, color: textColor, lineSpacing: 1.5),
          ),
          pw.SizedBox(height: 16),
        ],

        // Work Experience
        if (resumeData.workExperience.isNotEmpty) ...[
          _buildSectionTitle('Work Experience', primaryColor),
          pw.SizedBox(height: 8),
          ...resumeData.workExperience.map((exp) => _buildWorkExperience(exp, textColor)),
        ],

        // Education
        if (resumeData.education.isNotEmpty) ...[
          _buildSectionTitle('Education', primaryColor),
          pw.SizedBox(height: 8),
          ...resumeData.education.map((edu) => _buildEducation(edu, textColor)),
        ],

        // Skills
        if (resumeData.skills.isNotEmpty) ...[
          _buildSectionTitle('Skills', primaryColor),
          pw.SizedBox(height: 8),
          _buildSkills(resumeData.skills, textColor, secondaryColor),
        ],

        // Projects
        if (resumeData.projects.isNotEmpty) ...[
          pw.SizedBox(height: 16),
          _buildSectionTitle('Projects', primaryColor),
          pw.SizedBox(height: 8),
          ...resumeData.projects.map((project) => _buildProject(project, textColor)),
        ],

        // Certifications
        if (resumeData.certifications.isNotEmpty) ...[
          pw.SizedBox(height: 16),
          _buildSectionTitle('Certifications', primaryColor),
          pw.SizedBox(height: 8),
          ...resumeData.certifications.map((cert) => _buildCertification(cert, textColor)),
        ],
      ],
    );
  }

  /// Build two column layout
  pw.Widget _buildTwoColumnLayout({
    required ResumeData resumeData,
    required ResumeTemplate template,
    required PdfColor primaryColor,
    required PdfColor secondaryColor,
    required PdfColor accentColor,
    required PdfColor textColor,
  }) {
    final leftColumnWidth = template.layoutConfig['leftColumnWidth'] ?? 0.35;

    return pw.Column(
      children: [
        // Header
        _buildHeader(
          personalInfo: resumeData.personalInfo,
          primaryColor: primaryColor,
          alignment: template.layoutConfig['headerAlignment'] == 'center'
              ? pw.CrossAxisAlignment.center
              : pw.CrossAxisAlignment.start,
        ),
        pw.SizedBox(height: 20),

        // Two columns
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Left column (Skills, Education)
            pw.Expanded(
              flex: (leftColumnWidth * 100).toInt(),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Skills
                  if (resumeData.skills.isNotEmpty) ...[
                    _buildSectionTitle('Skills', primaryColor),
                    pw.SizedBox(height: 8),
                    _buildSkillsList(resumeData.skills, textColor),
                    pw.SizedBox(height: 16),
                  ],

                  // Education
                  if (resumeData.education.isNotEmpty) ...[
                    _buildSectionTitle('Education', primaryColor),
                    pw.SizedBox(height: 8),
                    ...resumeData.education.map((edu) => _buildEducation(edu, textColor)),
                  ],

                  // Certifications
                  if (resumeData.certifications.isNotEmpty) ...[
                    pw.SizedBox(height: 16),
                    _buildSectionTitle('Certifications', primaryColor),
                    pw.SizedBox(height: 8),
                    ...resumeData.certifications.map((cert) => _buildCertification(cert, textColor)),
                  ],
                ],
              ),
            ),

            pw.SizedBox(width: 20),

            // Right column (Summary, Experience, Projects)
            pw.Expanded(
              flex: ((1 - leftColumnWidth) * 100).toInt(),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Summary
                  if (resumeData.summary != null && resumeData.summary!.isNotEmpty) ...[
                    _buildSectionTitle('Summary', primaryColor),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      resumeData.summary!,
                      style: pw.TextStyle(fontSize: 9, color: textColor, lineSpacing: 1.5),
                    ),
                    pw.SizedBox(height: 16),
                  ],

                  // Work Experience
                  if (resumeData.workExperience.isNotEmpty) ...[
                    _buildSectionTitle('Experience', primaryColor),
                    pw.SizedBox(height: 8),
                    ...resumeData.workExperience.map((exp) => _buildWorkExperience(exp, textColor)),
                  ],

                  // Projects
                  if (resumeData.projects.isNotEmpty) ...[
                    pw.SizedBox(height: 16),
                    _buildSectionTitle('Projects', primaryColor),
                    pw.SizedBox(height: 8),
                    ...resumeData.projects.map((project) => _buildProject(project, textColor)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build header section
  pw.Widget _buildHeader({
    required PersonalInfo personalInfo,
    required PdfColor primaryColor,
    required pw.CrossAxisAlignment alignment,
  }) {
    return pw.Column(
      crossAxisAlignment: alignment,
      children: [
        pw.Text(
          personalInfo.fullName,
          style: pw.TextStyle(
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
            color: primaryColor,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          [
            personalInfo.email,
            personalInfo.phone,
            if (personalInfo.city != null && personalInfo.state != null)
              '${personalInfo.city}, ${personalInfo.state}',
          ].where((s) => s.isNotEmpty).join(' | '),
          style: const pw.TextStyle(fontSize: 10),
        ),
        if (personalInfo.linkedIn != null ||
            personalInfo.github != null ||
            personalInfo.website != null)
          pw.Container(
            padding: const pw.EdgeInsets.only(top: 2),
            child: pw.Text(
              [
                if (personalInfo.linkedIn != null) personalInfo.linkedIn,
                if (personalInfo.github != null) personalInfo.github,
                if (personalInfo.website != null) personalInfo.website,
              ].where((s) => s != null && s.isNotEmpty).join(' | '),
              style: const pw.TextStyle(fontSize: 9),
            ),
          ),
      ],
    );
  }

  /// Build section title
  pw.Widget _buildSectionTitle(String title, PdfColor color) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: color, width: 2),
        ),
      ),
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Text(
        title.toUpperCase(),
        style: pw.TextStyle(
          fontSize: 12,
          fontWeight: pw.FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  /// Build work experience entry
  pw.Widget _buildWorkExperience(WorkExperience exp, PdfColor textColor) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                exp.jobTitle,
                style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(
                '${exp.startDate ?? ''} - ${exp.isCurrentJob ? 'Present' : exp.endDate ?? ''}',
                style: const pw.TextStyle(fontSize: 9),
              ),
            ],
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            '${exp.company}${exp.location != null ? ' | ${exp.location}' : ''}',
            style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic),
          ),
          pw.SizedBox(height: 4),
          ...exp.responsibilities.map(
            (resp) => pw.Padding(
              padding: const pw.EdgeInsets.only(left: 12, bottom: 2),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('• ', style: pw.TextStyle(fontSize: 10, color: textColor)),
                  pw.Expanded(
                    child: pw.Text(
                      resp,
                      style: pw.TextStyle(fontSize: 9, color: textColor, lineSpacing: 1.3),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build education entry
  pw.Widget _buildEducation(Education edu, PdfColor textColor) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Text(
                  edu.degree,
                  style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.Text(
                '${edu.startDate ?? ''} - ${edu.endDate ?? ''}',
                style: const pw.TextStyle(fontSize: 9),
              ),
            ],
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            edu.institution,
            style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic),
          ),
          if (edu.gpa != null) ...[
            pw.SizedBox(height: 2),
            pw.Text('GPA: ${edu.gpa}', style: const pw.TextStyle(fontSize: 9)),
          ],
          if (edu.achievements.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            ...edu.achievements.map(
              (achievement) => pw.Padding(
                padding: const pw.EdgeInsets.only(left: 12, bottom: 2),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('• ', style: pw.TextStyle(fontSize: 10, color: textColor)),
                    pw.Expanded(
                      child: pw.Text(
                        achievement,
                        style: pw.TextStyle(fontSize: 9, color: textColor),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Build skills section (wrapped)
  pw.Widget _buildSkills(List<String> skills, PdfColor textColor, PdfColor accentColor) {
    return pw.Wrap(
      spacing: 8,
      runSpacing: 6,
      children: skills.map(
        (skill) => pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: pw.BoxDecoration(
            color: accentColor.flatten(),
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
          ),
          child: pw.Text(
            skill,
            style: pw.TextStyle(fontSize: 9, color: textColor),
          ),
        ),
      ).toList(),
    );
  }

  /// Build skills list (for two-column layout)
  pw.Widget _buildSkillsList(List<String> skills, PdfColor textColor) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: skills.map(
        (skill) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 3),
          child: pw.Text(
            '• $skill',
            style: pw.TextStyle(fontSize: 9, color: textColor),
          ),
        ),
      ).toList(),
    );
  }

  /// Build project entry
  pw.Widget _buildProject(Project project, PdfColor textColor) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            project.title,
            style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
          ),
          if (project.technologies.isNotEmpty) ...[
            pw.SizedBox(height: 2),
            pw.Text(
              'Technologies: ${project.technologies.join(', ')}',
              style: pw.TextStyle(fontSize: 9, fontStyle: pw.FontStyle.italic),
            ),
          ],
          if (project.description != null) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              project.description!,
              style: pw.TextStyle(fontSize: 9, color: textColor, lineSpacing: 1.3),
            ),
          ],
          if (project.link != null) ...[
            pw.SizedBox(height: 2),
            pw.Text(
              project.link!,
              style: const pw.TextStyle(fontSize: 8, decoration: pw.TextDecoration.underline),
            ),
          ],
        ],
      ),
    );
  }

  /// Build certification entry
  pw.Widget _buildCertification(Certification cert, PdfColor textColor) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            cert.name,
            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            '${cert.issuer}${cert.date != null ? ' | ${cert.date}' : ''}',
            style: pw.TextStyle(fontSize: 9, color: textColor),
          ),
        ],
      ),
    );
  }

  /// Parse hex color to PdfColor
  PdfColor _parseColor(String hexColor) {
    final hex = hexColor.replaceAll('#', '');
    final r = int.parse(hex.substring(0, 2), radix: 16);
    final g = int.parse(hex.substring(2, 4), radix: 16);
    final b = int.parse(hex.substring(4, 6), radix: 16);
    return PdfColor.fromInt(0xFF000000 | (r << 16) | (g << 8) | b);
  }
}
