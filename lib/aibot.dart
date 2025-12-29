import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart'
    show MarkdownBody;
import 'package:google_fonts/google_fonts.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:lottie/lottie.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const String _apiKey = 'AIzaSyAlueVa3JQW21zpPaJGJoLnBKirepeLlS8';

  late final GenerativeModel _model;
  late final ChatSession _chatSession;
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _textFieldFocus = FocusNode();

  final List<ChatMessage> _messages = [];

  bool _isLoading = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeGemini();
  }

  void _initializeGemini() {
    try {
      _model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: _apiKey);
      _chatSession = _model.startChat();
    } catch (e) {
      setState(() {
        _hasError = true;
      });
    }
  }

  Future<void> _sendMessage() async {
    final message = _textController.text.trim();
    if (message.isEmpty) return;

    setState(() {
      _messages.add(
        ChatMessage(text: message, isUser: true, timestamp: DateTime.now()),
      );
      _isLoading = true;
    });

    _textController.clear();
    _scrollToBottom();

    try {
      final response = await _chatSession.sendMessage(Content.text(message));
      final text = response.text;

      if (text == null) return;

      if (mounted) {
        setState(() {
          _messages.add(
            ChatMessage(text: text, isUser: false, timestamp: DateTime.now()),
          );
          _isLoading = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// ✅ QUICK PROMPT SENDER
  Future<void> _sendPresetMessage(String text) async {
    _textController.text = text;
    await _sendMessage();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Scaffold(
        body: Center(
          child: Text(
            'Failed to initialize Binary AI',
            style: GoogleFonts.montserrat(),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          "Binary AI",
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w500),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? WelcomeView(onQuickSend: _sendPresetMessage)
                : ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.symmetric(
                      horizontal: MediaQuery.of(context).size.width * 0.04,
                      vertical: MediaQuery.of(context).size.height * 0.025,
                    ),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      return MessageBubble(message: msg);
                    },
                  ),
          ),

          if (_isLoading)
            Padding(
              padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.02),
              child: LinearProgressIndicator(),
            ),

          Container(
            padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      focusNode: _textFieldFocus,
                      decoration: InputDecoration(
                        hintStyle: GoogleFonts.inter(),
                        hintText: 'Ask Binary...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            MediaQuery.of(context).size.width * 0.06,
                          ),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade200,
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  SizedBox(width: MediaQuery.of(context).size.width * 0.02),
                  IconButton.filled(
                    onPressed: _isLoading ? null : _sendMessage,
                    icon: const Icon(Icons.send_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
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
}

// ---------------- MESSAGE BUBBLE ----------------

class MessageBubble extends StatelessWidget {
  final ChatMessage message;

  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.height * 0.02,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.of(context).size.width * 0.04,
          vertical: MediaQuery.of(context).size.height * 0.015,
        ),
        decoration: BoxDecoration(
          color: isUser ? Colors.amber : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(MediaQuery.of(context).size.width * 0.04),
        ),
        child: isUser
            ? Text(message.text, style: GoogleFonts.inter())
            : MarkdownBody(data: message.text),
      ),
    );
  }
}

// ---------------- WELCOME VIEW (UPDATED) ----------------

class WelcomeView extends StatelessWidget {
  final Function(String) onQuickSend;

  const WelcomeView({super.key, required this.onQuickSend});

  @override
  Widget build(BuildContext context) {
    final List<String> quickPrompts = [
      "Explain blockchain immutability",
      "Define market cycles",
      "What is MEV",
      "State efficient market theory",
    ];

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(child: Lottie.asset("assets/lottie/lottie.json", repeat: false)),
        SizedBox(height: MediaQuery.of(context).size.height * 0.012),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.038),
          child: Text(
            "Hi MOHIT",
            style: GoogleFonts.montserrat(
              fontSize: MediaQuery.of(context).size.height * 0.03,
              fontWeight: FontWeight.w300,
            ),
          ),
        ),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.038),
          child: Text(
            "Binary AI is here. See what's new in Crypto for you today.",
            style: GoogleFonts.montserrat(
              fontSize: MediaQuery.of(context).size.height * 0.025,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        SizedBox(height: MediaQuery.of(context).size.height * 0.02),

        /// ✅ RESPONSIVE QUICK BUTTONS
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: quickPrompts.map((text) {
              return ActionChip(
                label: Text(
                  text,
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.w500),
                ),
                backgroundColor: Colors.amber.shade100,
                onPressed: () => onQuickSend(text),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

// ---------------- DATA MODEL ----------------

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}
