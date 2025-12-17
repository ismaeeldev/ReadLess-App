import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:file_picker/file_picker.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  final List<Map<String, dynamic>> _messages = [
    {
      'isUser': false,
      'text':
          'Hello! I\'m your PDF assistant. Upload a document and I\'ll help you understand it better 📚✨',
      'timestamp': DateTime.now(),
      'type': 'welcome',
    },
  ];

  bool _pdfUploaded = false;
  String? _pdfName;
  int? _pdfBytes;
  double _uploadProgress = 0.0;
  bool _isUploading = false;
  bool _isAnalyzing = false;
  bool _aiTyping = false;

  // Use your original gradient
  final LinearGradient _brandGradient = const LinearGradient(
    colors: [Color(0xFF0F172A), Color(0xFFF43F5E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    // Removed quick questions auto-show
  }

  Future<void> _pickPdf() async {
    if (_isUploading || _isAnalyzing) return;

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    setState(() {
      _pdfName = file.name;
      _pdfBytes = file.size;
      _isUploading = true;
      _uploadProgress = 0.0;
    });

    const totalTicks = 25;
    int tick = 0;
    Timer.periodic(120.ms, (t) {
      tick++;
      final progress = (tick / totalTicks);
      final curvedProgress = Curves.easeInQuad.transform(progress);
      setState(() => _uploadProgress = curvedProgress.clamp(0.0, 1.0));

      if (tick >= totalTicks) {
        t.cancel();
        setState(() {
          _isUploading = false;
          _isAnalyzing = true;
        });
        _simulateAnalysis();
      }
    });
  }

  Future<void> _simulateAnalysis() async {
    _addSystemMessage(
      '📄 Analyzing "${_pdfName ?? "document"}"...',
      type: 'analysis',
    );
    setState(() => _aiTyping = true);

    final random = Random();
    final analysisTime = 1800 + random.nextInt(2000);
    await Future.delayed(analysisTime.ms);

    setState(() {
      _aiTyping = false;
      _isAnalyzing = false;
      _pdfUploaded = true;
    });

    _addSystemMessage(
      '✅ Ready! I\'ve analyzed your document. You can now ask questions about it.',
      type: 'ready',
    );
  }

  void _addSystemMessage(String text, {String type = 'system'}) {
    setState(() {
      _messages.add({
        'isUser': false,
        'text': text,
        'timestamp': DateTime.now(),
        'type': type,
      });
    });
    _scrollToBottomDelayed();
  }

  void _sendMessage({String? quickQuestion}) {
    final text = quickQuestion ?? _controller.text.trim();
    if (text.isEmpty || !_pdfUploaded || _isUploading || _isAnalyzing) return;

    if (quickQuestion == null) {
      _controller.clear();
    }

    setState(() {
      _messages.add({
        'isUser': true,
        'text': text,
        'timestamp': DateTime.now(),
        'type': 'user',
      });
    });

    _scrollToBottomDelayed();

    setState(() => _aiTyping = true);

    final random = Random();
    final thinkingTime = 800 + random.nextInt(1200);

    Future.delayed(thinkingTime.ms, () {
      setState(() => _aiTyping = false);

      final responses = [
        "Based on the document, here's what I found regarding \"$text\":\n\nThe key points discussed include...",
        "The document addresses \"$text\" in section 3.2. Here are the main takeaways:",
        "Regarding your question about \"$text\", the analysis shows several important findings...",
        "I found relevant information about \"$text\" on pages 15-18. The main conclusions are...",
      ];

      final reply = responses[random.nextInt(responses.length)];

      setState(() {
        _messages.add({
          'isUser': false,
          'text': reply,
          'timestamp': DateTime.now(),
          'type': 'response',
        });
      });
      _scrollToBottomDelayed();
    });
  }

  void _removePdf() {
    if (_isUploading || _isAnalyzing) return;
    setState(() {
      _pdfUploaded = false;
      _pdfName = null;
      _pdfBytes = null;
      _uploadProgress = 0.0;
    });
    _addSystemMessage(
      '📭 PDF removed. Feel free to upload another document to continue our conversation!',
    );
  }

  void _scrollToBottomDelayed() {
    Future.delayed(150.ms, () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: 400.ms,
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  String _prettyBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  Widget _typingIndicator() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A).withOpacity(0.7),
                shape: BoxShape.circle,
              ),
            )
            .animate(
              delay: (120 * i).ms,
              onPlay: (controller) => controller.repeat(),
            )
            .scaleXY(
              duration: 600.ms,
              begin: 1.0,
              end: 0.4,
              curve: Curves.easeInOut,
            )
            .then(delay: 100.ms)
            .scaleXY(begin: 0.4, end: 1.0, curve: Curves.easeInOut);
      }),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0F172A)
          : const Color(0xFFF8FAFC),
      appBar: _buildAppBar(),

      body: Column(
        children: [
          // Upload Card - Reduced size
          _buildUploadCard(theme, colorScheme),

          // Messages List
          Expanded(child: _buildMessagesList(theme, colorScheme)),

          // Input Section
          _buildInputSection(theme, colorScheme),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      elevation: 0,
      centerTitle: true,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: _brandGradient, // Your original gradient
        ),
      ),
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.arrow_back_ios_rounded,
            size: 18,
            color: Colors.white,
          ),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Chat with PDF',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 20,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildUploadCard(ThemeData theme, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: AnimatedContainer(
        duration: 500.ms,
        padding: const EdgeInsets.all(12), // Reduced padding
        decoration: BoxDecoration(
          color: _pdfUploaded ? const Color(0xFFF0FDF4) : colorScheme.surface,
          borderRadius: BorderRadius.circular(16), // Slightly smaller
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8, // Reduced shadow
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: _pdfUploaded
                ? const Color(0xFF22C55E).withOpacity(0.2)
                : colorScheme.outline.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: _buildUploadContent(theme),
      ).animate().scaleXY(begin: 0.95, end: 1.0, curve: Curves.easeOutCubic),
    );
  }

  Widget _buildUploadContent(ThemeData theme) {
    if (!_pdfUploaded && !_isUploading && !_isAnalyzing) {
      return Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10), // Smaller icon
            decoration: BoxDecoration(
              gradient: _brandGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.upload_rounded,
              color: Colors.white,
              size: 20, // Smaller icon
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Upload PDF to Start',
                  style: theme.textTheme.titleSmall?.copyWith(
                    // Smaller text
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2), // Reduced spacing
                Text(
                  'Chat with AI about your document',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                    fontSize: 12, // Smaller text
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              gradient: _brandGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ElevatedButton(
              onPressed: _pickPdf,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(
                  // Smaller button
                  horizontal: 16,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Upload',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  fontSize: 13, // Smaller text
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (_isUploading) {
      return Row(
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(Color(0xFFF43F5E)),
            strokeWidth: 2,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Uploading...',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: _uploadProgress,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation(
                    _brandGradient.colors.first,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (_isAnalyzing) {
      return Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation(_brandGradient.colors.last),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Analyzing document...',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      );
    }

    // Uploaded state
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF22C55E),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _pdfName ?? 'Document',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF166534),
                ),
              ),
              Text(
                _pdfBytes != null
                    ? _prettyBytes(_pdfBytes!)
                    : 'Ready for questions',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF166534).withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: _removePdf,
          icon: Icon(
            Icons.close_rounded,
            color: Colors.grey.shade500,
            size: 20,
          ),
          tooltip: 'Remove PDF',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  Widget _buildMessagesList(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            _brandGradient.colors.first.withOpacity(0.02),
          ],
        ),
      ),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _messages.length + (_aiTyping ? 1 : 0),
        itemBuilder: (context, index) {
          if (_aiTyping && index == _messages.length) {
            return _buildTypingIndicator(theme);
          }

          final msg = _messages[index];
          return _buildMessageBubble(msg, theme, index);
        },
      ),
    );
  }

  Widget _buildTypingIndicator(ThemeData theme) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.7,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _typingIndicator(),
            const SizedBox(width: 8),
            Text(
              'AI is thinking...',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.1),
    );
  }

  Widget _buildMessageBubble(
    Map<String, dynamic> msg,
    ThemeData theme,
    int index,
  ) {
    final isUser = msg['isUser'] as bool;
    final text = msg['text'] as String;
    final type = msg['type'] as String;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child:
          Container(
                margin: const EdgeInsets.symmetric(vertical: 6),
                padding: const EdgeInsets.all(12),
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.8,
                ),
                decoration: BoxDecoration(
                  gradient: isUser
                      ? const LinearGradient(
                          // Light radish shade gradient for user messages
                          colors: [
                            Color(0xFFFFF5F7), // Very light rose
                            Color(0xFFFFE9EC), // Light rose
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : LinearGradient(
                          colors: [Colors.white, Colors.grey.shade50],
                        ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isUser ? 0.03 : 0.02),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  border: isUser
                      ? Border.all(
                          color: const Color(0xFFFFE9EC).withOpacity(0.3),
                        )
                      : null,
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    color: isUser
                        ? const Color(0xFF0F172A)
                        : const Color(0xFF0F172A),
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: isUser ? FontWeight.w500 : FontWeight.w400,
                  ),
                ),
              )
              .animate()
              .fadeIn(duration: 400.ms)
              .slideY(begin: 0.1, curve: Curves.easeOutCubic)
              .then(delay: (index * 50).ms),
    );
  }

  Widget _buildInputSection(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                enabled: _pdfUploaded && !_isUploading && !_isAnalyzing,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
                decoration: InputDecoration(
                  hintText: _pdfUploaded
                      ? 'Ask about your PDF...'
                      : 'Upload a PDF to start chatting',
                  hintStyle: TextStyle(color: Colors.grey.shade500),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: InputBorder.none,
                ),
                maxLines: null,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: (_pdfUploaded && !_isUploading && !_isAnalyzing)
                  ? _brandGradient
                  : LinearGradient(
                      colors: [Colors.grey.shade300, Colors.grey.shade400],
                    ),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: (_pdfUploaded && !_isUploading && !_isAnalyzing)
                  ? _sendMessage
                  : null,
              icon: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 18,
              ),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}
