import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class ComparePage extends StatefulWidget {
  const ComparePage({super.key});

  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  PlatformFile? _firstFile;
  PlatformFile? _secondFile;
  bool _isComparing = false;
  bool _showResult = false;
  final List<String> _differences = [];

  // Color constants - matching your theme
  final Color _primaryDark = const Color(0xFF0F172A);
  final Color _rose500 = const Color(0xFFF43F5E);
  final Color _rose600 = const Color(0xFFE11D48);
  final Color _rose700 = const Color(0xFFBE123C);
  final Color _rose800 = const Color(0xFF9F1239);
  final Color _rose900 = const Color(0xFF881337);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare PDFs'),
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
            if (!_showResult) _buildHeaderSection(),
            if (!_showResult) const SizedBox(height: 32),
            if (!_showResult) _buildFileUploadSections(),
            if (!_showResult) const SizedBox(height: 32),
            if (!_showResult) _buildCompareButton(),

            if (_showResult) _buildResultSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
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
            Icons.compare_arrows_rounded,
            size: 64,
            color: Colors.white.withOpacity(0.9),
          ),
          const SizedBox(height: 16),
          const Text(
            'Compare PDF Documents',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Upload two PDF files to find differences and similarities',
            style: TextStyle(fontSize: 14, color: Colors.white70),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFileUploadSections() {
    return Column(
      children: [
        // First PDF
        _buildFileUploadCard(
          file: _firstFile,
          title: 'First PDF',
          subtitle: 'Select the original document',
          onTap: () => _pickPDFFile(isFirstFile: true),
          index: 1,
        ),
        const SizedBox(height: 20),

        // Second PDF
        _buildFileUploadCard(
          file: _secondFile,
          title: 'Second PDF',
          subtitle: 'Select the modified document',
          onTap: () => _pickPDFFile(isFirstFile: false),
          index: 2,
        ),

        // File Status
        if (_firstFile != null || _secondFile != null) ...[
          const SizedBox(height: 24),
          _buildFileStatus(),
        ],
      ],
    );
  }

  Widget _buildFileUploadCard({
    required PlatformFile? file,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required int index,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _rose500.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$index',
                  style: TextStyle(
                    color: _rose600,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: _primaryDark,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 120,
            decoration: BoxDecoration(
              border: Border.all(
                color: file != null
                    ? Colors.green.shade200
                    : Colors.grey.shade300,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(12),
              color: file != null ? Colors.green.shade50 : Colors.grey.shade50,
            ),
            child: file == null
                ? _buildEmptyFileState(onTap, index)
                : _buildFileSelectedState(file, onTap, index),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyFileState(VoidCallback onTap, int index) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.upload_file_rounded,
                size: 32,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 8),
              Text(
                'Tap to upload PDF $index',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFileSelectedState(
    PlatformFile file,
    VoidCallback onTap,
    int index,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16),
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
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  file.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _primaryDark,
                    fontSize: 12,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${(file.size / 1024 / 1024).toStringAsFixed(2)} MB',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 10),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onTap,
            icon: Icon(Icons.change_circle_rounded, color: _rose600, size: 20),
            tooltip: 'Change file',
          ),
        ],
      ),
    );
  }

  Widget _buildFileStatus() {
    final bothSelected = _firstFile != null && _secondFile != null;
    final oneSelected = _firstFile != null || _secondFile != null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bothSelected ? Colors.green.shade50 : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: bothSelected ? Colors.green.shade200 : Colors.orange.shade200,
        ),
      ),
      child: Row(
        children: [
          Icon(
            bothSelected ? Icons.check_circle_rounded : Icons.info_rounded,
            color: bothSelected ? Colors.green : Colors.orange,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              bothSelected
                  ? 'Ready to compare! Both PDFs are selected.'
                  : oneSelected
                  ? 'Select both PDF files to start comparison'
                  : 'Select PDF files to compare',
              style: TextStyle(
                color: bothSelected
                    ? Colors.green.shade800
                    : Colors.orange.shade800,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompareButton() {
    final isEnabled = _firstFile != null && _secondFile != null;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isEnabled ? _comparePDFs : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isEnabled ? _rose600 : Colors.grey.shade400,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        child: _isComparing
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Text(
                'Compare PDFs',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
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
                  _differences.clear();
                });
              },
              icon: Icon(Icons.arrow_back, color: _primaryDark),
            ),
            const SizedBox(width: 8),
            Text(
              'Comparison Results',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: _primaryDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Summary Card
        _buildSummaryCard(),
        const SizedBox(height: 24),

        // Differences List
        _buildDifferencesList(),
        const SizedBox(height: 20),

        // Action Buttons
        _buildActionButtons(),
      ],
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_primaryDark, Color(0xFF1E293B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            _differences.isEmpty
                ? Icons.check_circle_rounded
                : Icons.warning_rounded,
            color: Colors.white,
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _differences.isEmpty
                      ? 'No Differences Found'
                      : 'Differences Detected',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _differences.isEmpty
                      ? 'The documents appear to be identical'
                      : 'Found ${_differences.length} significant differences',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDifferencesList() {
    if (_differences.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.shade200),
        ),
        child: Column(
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: Colors.green.shade600,
              size: 48,
            ),
            const SizedBox(height: 16),
            const Text(
              'Documents are Identical',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No differences found between the two PDF documents',
              style: TextStyle(color: Colors.green.shade700, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Found ${_differences.length} Differences:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: _primaryDark,
          ),
        ),
        const SizedBox(height: 16),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _differences.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return _buildDifferenceItem(_differences[index], index + 1);
          },
        ),
      ],
    );
  }

  Widget _buildDifferenceItem(String difference, int number) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '$number',
              style: TextStyle(
                color: Colors.orange.shade800,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              difference,
              style: TextStyle(
                color: Colors.orange.shade800,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _startNewComparison,
            style: OutlinedButton.styleFrom(
              foregroundColor: _rose600,
              side: BorderSide(color: _rose600),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'New Comparison',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _exportResults,
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryDark,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Export Results',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickPDFFile({required bool isFirstFile}) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.extension == 'pdf') {
        setState(() {
          if (isFirstFile) {
            _firstFile = result.files.single;
          } else {
            _secondFile = result.files.single;
          }
        });
      }
    } catch (e) {
      _showError('Failed to pick file: $e');
    }
  }

  Future<void> _comparePDFs() async {
    if (_firstFile == null || _secondFile == null) {
      _showError('Please select both PDF files');
      return;
    }

    setState(() {
      _isComparing = true;
    });

    // Simulate comparison process
    await Future.delayed(const Duration(seconds: 2));

    // Sample differences for demo
    final sampleDifferences = [
      'Page 3: Different heading text found in section 2.1',
      'Page 7: Additional paragraph added in the conclusion',
      'Page 12: Table values modified in financial summary',
      'Page 15: Image resolution differs in figure 4.2',
      'Page 18: Updated contact information in footer',
      'Page 22: Changed formatting in references section',
      'Page 25: Removed outdated statistics from data analysis',
    ];

    setState(() {
      _isComparing = false;
      _showResult = true;
      _differences.clear();
      _differences.addAll(sampleDifferences);
    });
  }

  void _startNewComparison() {
    setState(() {
      _showResult = false;
      _firstFile = null;
      _secondFile = null;
      _differences.clear();
    });
  }

  void _exportResults() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Comparison results exported successfully'),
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
}
