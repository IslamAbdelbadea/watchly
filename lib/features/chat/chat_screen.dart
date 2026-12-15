import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../chatbot/chatbot_service.dart';
import '../../core/l10n/app_strings.dart';
import '../../data/models/movie.dart';
import '../../models/movie_model.dart' as rec;
import '../../services/chat_firebase_service.dart';
import '../../widgets/gradient_background.dart';
import 'chat_widgets.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatBotService _bot = ChatBotService();
  final ChatFirebaseService _store = ChatFirebaseService();
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final SpeechToText _speech = SpeechToText();

  final List<ChatMessage> _messages = [];
  String? _conversationId;
  bool _thinking = false;
  bool _listening = false;
  bool _botReady = false;
  Future<void>? _boot;

  @override
  void initState() {
    super.initState();
    _boot = _init();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_messages.isEmpty) {
      // The greeting shows at once; the recommender index loads behind it.
      _messages.add(
        ChatMessage(text: context.t('chat_greeting'), isUser: false),
      );
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    await _bot.loadData();
    _botReady = true;
    String? id;
    try {
      id = await _store.getLastConversation();
      id ??= await _store.createConversation();
    } catch (_) {
      id = null;
    }
    _conversationId = id;

    final restored = <ChatMessage>[];
    if (id != null) {
      try {
        final history = await _store.getConversationMessages(id);
        for (final item in history) {
          final text = (item['message'] as String?) ?? '';
          if (text.isEmpty) continue;
          restored.add(ChatMessage(text: text, isUser: item['isUser'] == true));
        }
      } catch (_) {
        // Chat history is a convenience; the screen works without it.
      }
    }
    if (!mounted || restored.isEmpty) return;
    setState(() {
      _messages
        ..clear()
        ..addAll(restored);
    });
  }

  void _save(String text, bool isUser) {
    final id = _conversationId;
    if (id == null) return;
    _store.saveMessage(message: text, isUser: isUser, conversationId: id);
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty || _thinking) return;
    if (!_botReady) {
      await _boot;
      if (!mounted) return;
    }
    _input.clear();
    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _thinking = true;
    });
    _save(text, true);
    _scrollToEnd();

    var reply = '';
    var movies = <Movie>[];
    try {
      reply = await _bot.reply(text);
      movies = _bot.lastRecommendations.map(_toMovie).toList();
    } catch (_) {
      reply = mounted ? context.t('error_generic') : '';
    }
    if (!mounted) return;
    setState(() {
      _messages.add(ChatMessage(text: reply, isUser: false, movies: movies));
      _thinking = false;
    });
    _save(reply, false);
    _scrollToEnd();
  }

  Movie _toMovie(rec.Movie source) {
    return Movie(
      id: source.id,
      title: source.title,
      posterPath: source.posterUrl,
      voteAverage: source.rating,
      releaseDate: source.year > 0 ? '${source.year}' : '',
    );
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent + 140,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _toggleVoice() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (mounted) setState(() => _listening = false);
        }
      },
      onError: (_) {
        if (mounted) setState(() => _listening = false);
      },
    );
    if (!available || !mounted) return;
    setState(() => _listening = true);
    await _speech.listen(
      onResult: (result) {
        if (!mounted) return;
        setState(() => _input.text = result.recognizedWords);
        if (result.finalResult) {
          setState(() => _listening = false);
          _send(result.recognizedWords);
        }
      },
      listenOptions: SpeechListenOptions(
        localeId: context.isArabic ? 'ar_EG' : 'en_US',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.t('chat_title'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              strings.t('chat_subtitle'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: GradientBackground(
        glow: false,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  itemCount: _messages.length + (_thinking ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= _messages.length) return const TypingBubble();
                    return MessageBubble(message: _messages[index]);
                  },
                ),
              ),
              if (_messages.length <= 1) SuggestionStrip(onPick: _send),
              ChatInputBar(
                controller: _input,
                listening: _listening,
                onSend: () => _send(),
                onVoice: _toggleVoice,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
