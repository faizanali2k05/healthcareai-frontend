import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/message_model.dart';
import '../services/api_service.dart';
import '../services/supabase_service.dart';
import '../theme/app_colors.dart';

class ChatScreen extends StatefulWidget {
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _supabaseService = SupabaseService();
  final List<Message> _messages = [];
  bool _isLoading = false;
  bool _isTyping = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _messages.add(Message(
      text: "Hello! I am your Healthcare Agent..How can i assist you today...",
      isUser: false,
    ));
    _loadChatHistory();
  }

  Future<void> _loadChatHistory() async {
    final userId = _supabaseService.userId;
    if (userId == null) return;

    setState(() => _isLoading = true);
    try {
      final response = await _supabaseService.supabase
          .from('chat_history')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: true);

      final List<Message> history = [];
      for (var row in response) {
        history.add(Message(text: row['user_message'], isUser: true));
        history.add(Message(text: row['bot_reply'], isUser: false));
      }

      setState(() {
        _messages.clear();
        _messages.add(Message(
          text: "Hello! I am your Healthcare Agent..How can i assist you today...",
          isUser: false,
        ));
        _messages.addAll(history);
      });
      
      // Ensure we scroll to the bottom after history loads.
      // We use a small delay to allow the ListView to render completely.
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          _scrollToBottom(isAnimated: false);
        }
      });
    } catch (e) {
      print('Load History Error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _scrollToBottom({bool isAnimated = true}) {
    if (_scrollController.hasClients) {
      final bottomOffset = _scrollController.position.maxScrollExtent;
      if (isAnimated) {
        _scrollController.animateTo(
          bottomOffset,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      } else {
        _scrollController.jumpTo(bottomOffset);
      }
    }
  }

  void _sendMessage() async {
    final messageText = _messageController.text;
    if (messageText.trim().isEmpty) return;

    final userId = _supabaseService.userId;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: User not logged in.')),
      );
      return;
    }

    setState(() {
      _messages.add(Message(text: messageText, isUser: true));
      _isTyping = true;
    });
    _messageController.clear();
    
    // Scroll immediately after sending
    Future.delayed(const Duration(milliseconds: 100), () => _scrollToBottom());

    try {
      final reply = await ApiService.sendMessage(messageText);
      
      if (mounted) {
        setState(() {
          _messages.add(Message(text: reply, isUser: false));
          _isTyping = false;
        });
        _scrollToBottom();

        await _supabaseService.supabase.from('chat_history').insert({
          'user_id': userId,
          'user_message': messageText,
          'bot_reply': reply,
        });
      }
    } catch (e) {
      print('Chat Error: $e');
      if (mounted) {
        setState(() => _isTyping = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Chat Connection Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Column(
          children: [
            const Text('AI Health Assistant'),
            Text('Online', style: TextStyle(fontSize: 12, color: Colors.green[400])),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(32),
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Opacity(
                opacity: 0.15,
                child: FractionallySizedBox(
                  widthFactor: 0.8,
                  heightFactor: 0.8,
                  child: Image.asset(
                    'lib/assets/logo.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                child: Container(color: Colors.transparent),
              ),
            ),
            Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(20),
                    itemCount: _messages.length + (_isTyping ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _messages.length && _isTyping) {
                        return _buildTypingIndicator();
                      }
                      final message = _messages[index];
                      return _buildMessageBubble(message);
                    },
                  ),
                ),
                _buildInputArea(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          color: Color(0xFFF1F5F9),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("🤖", style: TextStyle(fontSize: 22))
                .animate(onPlay: (controller) => controller.repeat())
                .shimmer(duration: 1200.ms, color: Colors.blue.withOpacity(0.3))
                .scale(duration: 600.ms, begin: const Offset(1, 1), end: const Offset(1.1, 1.1), curve: Curves.easeInOut)
                .then()
                .scale(duration: 600.ms, begin: const Offset(1.1, 1.1), end: const Offset(1, 1), curve: Curves.easeInOut),
            const SizedBox(width: 10),
            const Text("Thinking...", style: TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w500)),
          ],
        ),
      ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.1, end: 0),
    );
  }

  Widget _buildMessageBubble(Message message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: message.isUser ? AppColors.primaryBlue : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(message.isUser ? 16 : 4),
            bottomRight: Radius.circular(message.isUser ? 4 : 16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: message.isUser ? Colors.white : AppColors.deepNavy,
            fontSize: 15,
          ),
        ),
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, -2),
            blurRadius: 10,
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _messageController,
                  decoration: const InputDecoration(
                    hintText: 'Describe your symptoms...',
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  maxLines: null,
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (!_isTyping)
              Container(
                decoration: const BoxDecoration(
                  color: AppColors.primaryBlue,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.send, color: Colors.white),
                  onPressed: _sendMessage,
                ),
              ).animate().scale()
            else
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
