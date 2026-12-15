import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/movie.dart';
import '../../widgets/poster_card.dart';
import '../../widgets/press_scale.dart';

class ChatMessage {
  ChatMessage({
    required this.text,
    required this.isUser,
    this.movies = const [],
  });

  final String text;
  final bool isUser;
  final List<Movie> movies;
}

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: isUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.78,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: isUser ? AppColors.brandGradient : null,
              color: isUser ? null : AppColors.navyElevated,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(isUser ? 18 : 4),
                bottomRight: Radius.circular(isUser ? 4 : 18),
              ),
              border: isUser ? null : Border.all(color: AppColors.stroke),
            ),
            child: Text(
              message.text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isUser ? AppColors.ink : null,
                fontWeight: isUser ? FontWeight.w600 : FontWeight.w400,
                height: 1.45,
              ),
            ),
          ),
          if (message.movies.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: SizedBox(
                height: 226,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: message.movies.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) => PosterCard(
                    movie: message.movies[index],
                    width: 100,
                    heroPrefix: 'chat',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class TypingBubble extends StatelessWidget {
  const TypingBubble({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.navyElevated,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.stroke),
        ),
        child: const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.sky,
          ),
        ),
      ),
    );
  }
}

class SuggestionStrip extends StatelessWidget {
  const SuggestionStrip({super.key, required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final suggestions = [
      strings.t('suggestion_action'),
      strings.t('suggestion_scary'),
      strings.t('suggestion_inception'),
      strings.t('suggestion_arabic'),
    ];
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: suggestions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) => PressScale(
          onTap: () => onPick(suggestions[index]),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.sky.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.sky.withValues(alpha: 0.3)),
            ),
            child: Text(
              suggestions[index],
              style: const TextStyle(
                color: AppColors.skySoft,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ChatInputBar extends StatelessWidget {
  const ChatInputBar({
    super.key,
    required this.controller,
    required this.listening,
    required this.onSend,
    required this.onVoice,
  });

  final TextEditingController controller;
  final bool listening;
  final VoidCallback onSend;
  final VoidCallback onVoice;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.navyElevated,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.stroke),
              ),
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                style: Theme.of(context).textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: listening
                      ? strings.t('listening')
                      : strings.t('chat_hint'),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          PressScale(
            onTap: onVoice,
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: listening
                    ? AppColors.sky.withValues(alpha: 0.25)
                    : AppColors.navyElevated,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: listening ? AppColors.sky : AppColors.stroke,
                ),
              ),
              child: Icon(
                listening ? Icons.mic_rounded : Icons.mic_none_rounded,
                size: 20,
                color: listening ? AppColors.sky : null,
              ),
            ),
          ),
          const SizedBox(width: 8),
          PressScale(
            onTap: onSend,
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.arrow_upward_rounded,
                color: AppColors.ink,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
