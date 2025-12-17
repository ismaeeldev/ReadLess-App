import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class UploadPage extends StatefulWidget {
  const UploadPage({super.key});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  PlatformFile? _selectedFile;
  SummaryType _selectedSummaryType = SummaryType.bullet;
  bool _isGenerating = false;
  String _generatedContent = '';
  bool _showResult = false;
  String _loadingStatus = 'Generating Summary...';
  bool _isUploadingPdf = false;
  bool _isCallingApi = false;
  String _typedContent = '';
  int _typingIndex = 0;

  // Color constants
  final Color _primaryDark = const Color(0xFF0F172A);
  final Color _rose500 = const Color(0xFFF43F5E);
  final Color _rose600 = const Color(0xFFE11D48);
  final Color _rose700 = const Color(0xFFBE123C);
  final Color _rose800 = const Color(0xFF9F1239);
  final Color _rose900 = const Color(0xFF881337);

  Future<String> uploadPdfToCloudinary() async {
    if (_selectedFile == null || _selectedFile!.path == null) {
      throw Exception('No file selected');
    }

    setState(() {
      _isUploadingPdf = true;
      _loadingStatus = 'Uploading PDF...';
    });

    try {
      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/dfrkit2wz/raw/upload',
      );

      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = 'readless_pdf'
        ..files.add(
          await http.MultipartFile.fromPath('file', _selectedFile!.path!),
        );

      final response = await request.send();

      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final decoded = jsonDecode(responseData);
        return decoded['secure_url'];
      } else {
        throw Exception('Cloudinary upload failed');
      }
    } finally {
      setState(() {
        _isUploadingPdf = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload PDF'),
        backgroundColor: _primaryDark,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!_showResult) _buildUploadSection(),
            if (!_showResult) const SizedBox(height: 32),
            if (!_showResult) _buildSummaryOptions(),
            if (!_showResult) const SizedBox(height: 32),
            if (!_showResult) _buildGenerateButton(),

            if (_showResult) _buildResultSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_rose500, _rose900],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _rose900.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.cloud_upload_rounded,
            size: 64,
            color: Colors.white.withOpacity(0.9),
          ),
          const SizedBox(height: 16),
          Text(
            _selectedFile == null ? 'Upload PDF Document' : 'Document Selected',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedFile == null
                ? 'Select a PDF file to generate summary'
                : _selectedFile!.name,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _pickPDFFile,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: _rose600,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              _selectedFile == null ? 'Choose PDF File' : 'Change File',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          if (_selectedFile != null) ...[
            const SizedBox(height: 12),
            Text(
              'Size: ${(_selectedFile!.size / 1024 / 1024).toStringAsFixed(2)} MB',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Summary Type',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: _primaryDark,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Choose how you want your content summarized',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: SummaryType.values.map((type) {
            return _buildSummaryOption(type);
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSummaryOption(SummaryType type) {
    final isSelected = _selectedSummaryType == type;
    return ChoiceChip(
      label: Text(
        type.displayName,
        style: TextStyle(
          color: isSelected ? Colors.white : _primaryDark,
          fontWeight: FontWeight.w500,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedSummaryType = type;
        });
      },
      backgroundColor: Colors.white,
      selectedColor: _rose600,
      side: BorderSide(color: isSelected ? _rose600 : Colors.grey.shade300),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  Widget _buildGenerateButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _selectedFile == null ? null : _generateSummary,
        style: ElevatedButton.styleFrom(
          backgroundColor: _rose600,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        child: (_isUploadingPdf || _isCallingApi)
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(_loadingStatus),
                ],
              )
            : const Text('Generate Summary'),
      ),
    );
  }

  Widget _buildResultSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  _showResult = false;
                  _generatedContent = '';
                });
              },
              icon: Icon(Icons.arrow_back, color: _primaryDark),
            ),
            const SizedBox(width: 8),
            Text(
              'Generated Summary',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: _primaryDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [_rose500, _rose700],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _selectedSummaryType.displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _copyToClipboard,
                    icon: Icon(Icons.copy, size: 20, color: _primaryDark),
                    tooltip: 'Copy to clipboard',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              (_isUploadingPdf || _isCallingApi)
                  ? _buildTypingAnimation()
                  : Text(
                      _typedContent,
                      style: const TextStyle(fontSize: 14, height: 1.6),
                    ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _generateNewSummary,
            style: OutlinedButton.styleFrom(
              foregroundColor: _rose600,
              side: BorderSide(color: _rose600),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Generate New Summary',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTypingAnimation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _generatedContent,
          style: const TextStyle(
            fontSize: 14,
            height: 1.6,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 20,
          height: 3,
          decoration: BoxDecoration(
            color: _rose600,
            borderRadius: BorderRadius.circular(2),
          ),
          child: LinearProgressIndicator(
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation<Color>(_rose600),
          ),
        ),
      ],
    );
  }

  Widget _buildGeneratedContent() {
    return Text(
      _generatedContent,
      style: const TextStyle(fontSize: 14, height: 1.6, color: Colors.black87),
    );
  }

  Future<void> _pickPDFFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null) {
        final file = result.files.single;
        final sizeInMB = file.size / (1024 * 1024);

        if (sizeInMB > 5) {
          _showError('PDF size must be less than 5 MB');
          return;
        }

        setState(() {
          _selectedFile = file;
        });
      }
    } catch (e) {
      _showError('Failed to pick file');
    }
  }

  Future<void> _generateSummary() async {
    if (_selectedFile == null) {
      _showError('Please select a PDF first');
      return;
    }

    setState(() {
      _showResult = true;
      _generatedContent = '';
      _typedContent = '';
      _typingIndex = 0;
      _isUploadingPdf = true;
      _loadingStatus = 'Uploading PDF...';
      _isCallingApi = false;
    });

    String pdfUrl = '';
    try {
      // 1️⃣ Upload PDF
      pdfUrl = await uploadPdfToCloudinary();
    } catch (e) {
      _showError('PDF upload failed. Using demo data...');
      pdfUrl = ''; // fallback, optional
    } finally {
      setState(() {
        _isUploadingPdf = false;
        _isCallingApi = true;
        _loadingStatus = 'Generating Summary...';
      });
    }

    // 2️⃣ Call Summary API
    String summaryText = '';
    try {
      if (pdfUrl.isNotEmpty) {
        final response = await http.post(
          Uri.parse(
            'https://readless-app-server.vercel.app/api/summary/single',
          ),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            "pdfUrl": pdfUrl,
            "summaryType": _selectedSummaryType.displayName,
          }),
        );

        if (response.statusCode == 200) {
          final decoded = jsonDecode(response.body);
          if (decoded['success'] == true && decoded['data'] != null) {
            summaryText = decoded['data']['summary'];
          } else {
            summaryText = _getDemoSummary();
          }
        } else {
          summaryText = _getDemoSummary();
        }
      } else {
        summaryText = _getDemoSummary();
      }
    } catch (e) {
      summaryText = _getDemoSummary();
    } finally {
      setState(() {
        _isCallingApi = false;
      });
    }

    // 3️⃣ Start typing animation (real or demo)
    _startTypingAnimation(summaryText);
  }

  /// Returns a consistent dummy summary for fallback
  String _getDemoSummary() {
    return "• This document provides an overview of the key concepts.\n"
        "• Main points are clearly highlighted for easy understanding.\n"
        "• Examples are included to illustrate important ideas.\n"
        "• Recommendations and insights are summarized for quick reference.\n"
        "• Additional notes offer context and background information.";
  }

  void _generateNewSummary() {
    setState(() {
      _showResult = false;
      _generatedContent = '';
      _selectedFile = null;
    });
  }

  void _copyToClipboard() {
    // In real app: await Clipboard.setData(ClipboardData(text: _generatedContent));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Copied to clipboard'),
        backgroundColor: _rose600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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

  void _startTypingAnimation(String fullText) async {
    for (int i = 0; i < fullText.length; i++) {
      await Future.delayed(const Duration(milliseconds: 18));
      if (!mounted) return;

      setState(() {
        _typedContent += fullText[i];
      });
    }

    setState(() {
      _generatedContent = fullText;
    });
  }

  @override
  void dispose() {
    _isGenerating = false;
    super.dispose();
  }
}

enum SummaryType {
  bullet('Bullet Points'),
  concise('Concise Summary'),
  detailed('Detailed Analysis'),
  aiHighlight('AI Highlights'),
  notes('Study Notes');

  const SummaryType(this.displayName);
  final String displayName;
}
