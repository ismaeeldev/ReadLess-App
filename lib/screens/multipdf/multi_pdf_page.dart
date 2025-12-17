import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:file_picker/file_picker.dart';
import 'package:readless/screens/summaries/summary_detail_page.dart';

class MultiPdfPage extends StatefulWidget {
  const MultiPdfPage({super.key});

  @override
  State<MultiPdfPage> createState() => _MultiPdfPageState();
}

class _MultiPdfPageState extends State<MultiPdfPage> {
  final List<PlatformFile> _selectedFiles = [];
  bool _isGenerating = false;
  bool _showResult = false;
  String _generatedContent = '';
  String _combinedTitle = '';

  // Color constants matching your theme
  final Color _primaryDark = const Color(0xFF0F172A);
  final Color _rose500 = const Color(0xFFF43F5E);
  final Color _rose600 = const Color(0xFFE11D48);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          if (!_showResult) _buildHeaderSection(),
          if (!_showResult) const SizedBox(height: 20),
          if (!_showResult) _buildFileUploadSection(),
          if (!_showResult) const SizedBox(height: 20),
          if (!_showResult) _buildGenerateButton(),

          if (_showResult) _buildResultSection(),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        '📚 Multi-PDF Summary',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: Colors.white,
          fontSize: 20,
          letterSpacing: 0.5,
        ),
      ),
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFFF43F5E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFFF43F5E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.library_books_rounded,
            size: 48,
            color: Colors.white.withOpacity(0.9),
          ),
          const SizedBox(height: 16),
          const Text(
            'Combine Multiple PDFs',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Upload 2-5 PDFs to get a unified AI summary across all documents',
            style: TextStyle(fontSize: 14, color: Colors.white70, height: 1.4),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.3);
  }

  Widget _buildFileUploadSection() {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Upload Button
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _pickPDFFiles,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300, width: 2),
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.grey.shade50,
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.cloud_upload_rounded,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Tap to Upload PDFs',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Select 2-5 PDF files (Max 10MB each)',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Selected Files List
            if (_selectedFiles.isNotEmpty) ...[
              Text(
                'Selected Files (${_selectedFiles.length}/5)',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: _selectedFiles.length,
                  itemBuilder: (context, index) {
                    return _buildFileItem(_selectedFiles[index], index);
                  },
                ),
              ),
            ],

            // Empty State
            if (_selectedFiles.isEmpty) ...[
              const Spacer(),
              Icon(
                Icons.folder_open_rounded,
                size: 64,
                color: Colors.grey.shade300,
              ),
              const SizedBox(height: 16),
              Text(
                'No files selected yet',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Upload PDFs to combine their insights',
                style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(duration: 600.ms);
  }

  Widget _buildFileItem(PlatformFile file, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _rose500.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.picture_as_pdf_rounded,
              color: _rose600,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0F172A),
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${(file.size / 1024 / 1024).toStringAsFixed(2)} MB',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _removeFile(index),
            icon: Icon(
              Icons.delete_rounded,
              color: Colors.red.shade400,
              size: 20,
            ),
            tooltip: 'Remove file',
          ),
        ],
      ),
    ).animate().fadeIn(delay: (index * 100).ms);
  }

  Widget _buildGenerateButton() {
    final isEnabled = _selectedFiles.length >= 2;

    return Container(
      margin: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: isEnabled ? _generateMultiSummary : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: isEnabled ? _rose600 : Colors.grey.shade400,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
          ),
          child: _isGenerating
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  _selectedFiles.length < 2
                      ? 'Select ${2 - _selectedFiles.length} More PDF${2 - _selectedFiles.length == 1 ? '' : 's'}'
                      : 'Generate Combined Summary',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildResultSection() {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(20),
        child: _buildSummaryCard(),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _navigateToDetail(),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Background Pattern
              Positioned(
                right: 0,
                top: 0,
                child: Opacity(
                  opacity: 0.03,
                  child: Icon(
                    Icons.library_books_rounded,
                    size: 120,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with type
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0F172A), Color(0xFFF43F5E)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.library_books_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'MULTI-PDF',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _getCurrentDate(),
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Title
                    Text(
                      _combinedTitle.isEmpty
                          ? 'Combined PDF Summary'
                          : _combinedTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),

                    // File count badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _rose500.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.picture_as_pdf_rounded,
                            size: 14,
                            color: _rose600,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${_selectedFiles.length} PDFs Combined',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _rose600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Preview Content
                    Expanded(
                      child: SingleChildScrollView(
                        child: Text(
                          _isGenerating ? _generatedContent : _generatedContent,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Actions
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF43F5E).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.auto_awesome_rounded,
                                size: 14,
                                color: Colors.red.shade600,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'AI Combined Summary',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.red.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                          color: Colors.grey.shade400,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 500.ms).scale(begin: const Offset(0.95, 0.95));
  }

  Future<void> _pickPDFFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: true,
      );

      if (result != null) {
        final newFiles = result.files
            .where((file) => file.extension == 'pdf')
            .toList();

        if (_selectedFiles.length + newFiles.length > 5) {
          _showError('Maximum 5 PDFs allowed');
          return;
        }

        setState(() {
          _selectedFiles.addAll(newFiles);
        });
      }
    } catch (e) {
      _showError('Failed to pick files: $e');
    }
  }

  void _removeFile(int index) {
    setState(() {
      _selectedFiles.removeAt(index);
    });
  }

  Future<void> _generateMultiSummary() async {
    if (_selectedFiles.length < 2) {
      _showError('Please select at least 2 PDF files');
      return;
    }

    setState(() {
      _isGenerating = true;
      _showResult = true;
      _generatedContent = '';
      _combinedTitle = _generateCombinedTitle();
    });

    // Simulate API call delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Sample combined summary content
    final sampleContent = _getSampleCombinedContent();

    // Simulate typing animation
    for (int i = 0; i < sampleContent.length; i++) {
      if (!_isGenerating) break;
      await Future.delayed(const Duration(milliseconds: 5));
      setState(() {
        _generatedContent = sampleContent.substring(0, i + 1);
      });
    }

    setState(() {
      _isGenerating = false;
    });
  }

  String _generateCombinedTitle() {
    if (_selectedFiles.isEmpty) return 'Combined PDF Analysis';

    final baseNames = _selectedFiles.take(2).map((file) {
      final name = file.name.replaceAll('.pdf', '');
      return name.length > 15 ? '${name.substring(0, 15)}...' : name;
    }).toList();

    return '${baseNames.join(' & ')}${_selectedFiles.length > 2 ? ' +${_selectedFiles.length - 2} more' : ''}';
  }

  String _getSampleCombinedContent() {
    return '''Based on the analysis of ${_selectedFiles.length} documents, here are the key unified insights:

📊 **Common Themes Identified:**
• Artificial Intelligence adoption trends across industries
• Machine Learning implementation challenges
• Data privacy and security considerations
• Future predictions for AI technology

🔍 **Key Findings Across Documents:**
1. **Technology Integration**: All documents emphasize the importance of seamless AI integration with existing systems
2. **Skill Development**: Consistent focus on the need for specialized AI talent and training programs
3. **Ethical Considerations**: Multiple documents highlight ethical AI development and deployment practices

💡 **Synthesized Recommendations:**
• Implement phased AI adoption rather than complete transformation
• Invest in continuous learning programs for existing workforce
• Establish clear ethical guidelines for AI applications
• Focus on practical, measurable ROI from AI initiatives

🌐 **Industry-Specific Insights:**
The combined analysis reveals varying maturity levels across sectors, with healthcare and finance leading in practical AI applications while manufacturing shows significant growth potential.

This unified summary provides a comprehensive overview of the current AI landscape as presented across all ${_selectedFiles.length} documents.''';
  }

  String _getCurrentDate() {
    final now = DateTime.now();
    return '${now.day}/${now.month}/${now.year}';
  }

  void _navigateToDetail() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            SummaryDetailPage(
              title: _combinedTitle.isEmpty
                  ? 'Multi-PDF Summary'
                  : _combinedTitle,
              content: _generatedContent,
              date: _getCurrentDate(),
              type: 'multi-pdf',
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;
          final tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  void dispose() {
    _isGenerating = false;
    super.dispose();
  }
}
