import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/generated/app_localizations.dart';
import '../providers/settings_provider.dart';
import '../services/chatbot_service.dart';
import '../services/logging_service.dart';
import '../themes/app_colors.dart';
import '../widgets/shell/shell_models.dart';

/// Asisten tanya jawab offline. Semua jawaban dihitung dari data di perangkat
/// ini dan tidak ada data yang dikirim keluar.
class ChatbotScreen extends ConsumerStatefulWidget {
  final ChatbotService? service;

  const ChatbotScreen({super.key, this.service});

  @override
  ConsumerState<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatMessage {
  final String text;
  final bool isUser;

  const _ChatMessage(this.text, {required this.isUser});
}

class _ChatbotScreenState extends ConsumerState<ChatbotScreen> {
  late final ChatbotService _service = widget.service ?? ChatbotService();
  final ScrollController _scrollController = ScrollController();
  final ScrollController _questionsController = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _isThinking = false;
  bool _greeted = false;
  bool _hasMoreQuestions = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_greeted) return;
    _greeted = true;
    _messages.add(
      _ChatMessage(
        AppLocalizations.of(context)!.chatbotGreeting,
        isUser: false,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _questionsController.addListener(_onQuestionsScrolled);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _questionsController.dispose();
    super.dispose();
  }

  /// Chip pertanyaan tidak muat dalam satu baris. Tampilkan petunjuk geser di
  /// sisi kanan selama masih ada chip yang tersembunyi.
  void _onQuestionsScrolled() {
    if (!_questionsController.hasClients) return;
    _setHasMoreQuestions(_questionsController.position.extentAfter > 0.5);
  }

  void _setHasMoreQuestions(bool value) {
    if (!mounted || value == _hasMoreQuestions) return;
    setState(() => _hasMoreQuestions = value);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

  Future<void> _ask(ChatbotTopic topic, String question) async {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.read(settingsProvider);
    setState(() {
      _messages.add(_ChatMessage(question, isUser: true));
      _isThinking = true;
    });
    _scrollToBottom();

    String answer;
    try {
      answer = await _service.answer(topic, l10n: l10n, settings: settings);
    } catch (e) {
      LoggingService.warning('Chatbot failed to answer ${topic.name}: $e');
      answer = l10n.chatbotAnswerError;
    }
    if (!mounted) return;
    setState(() {
      _isThinking = false;
      _messages.add(_ChatMessage(answer, isUser: false));
    });
    _scrollToBottom();
  }

  String _questionLabel(ChatbotTopic topic, AppLocalizations l10n) {
    return switch (topic) {
      ChatbotTopic.salesToday => l10n.chatQuestionSalesToday,
      ChatbotTopic.salesLast7Days => l10n.chatQuestionSalesLast7Days,
      ChatbotTopic.salesThisMonth => l10n.chatQuestionSalesThisMonth,
      ChatbotTopic.topProductsToday => l10n.chatQuestionTopProducts,
      ChatbotTopic.topProductsThisMonth => l10n.chatQuestionTopProductsThisMonth,
      ChatbotTopic.averageSaleToday => l10n.chatQuestionAverageSaleToday,
      ChatbotTopic.discountToday => l10n.chatQuestionDiscountToday,
      ChatbotTopic.paymentsToday => l10n.chatQuestionPayments,
      ChatbotTopic.grossProfitToday => l10n.chatQuestionGrossProfitToday,
      ChatbotTopic.expensesToday => l10n.chatQuestionExpensesToday,
      ChatbotTopic.expensesThisMonth => l10n.chatQuestionExpensesThisMonth,
      ChatbotTopic.wasteThisMonth => l10n.chatQuestionWasteThisMonth,
      ChatbotTopic.recentTransactions => l10n.chatQuestionRecentTransactions,
      ChatbotTopic.shiftSummary => l10n.chatQuestionShiftSummary,
      ChatbotTopic.shiftItems => l10n.chatQuestionShiftItems,
      ChatbotTopic.expectedCash => l10n.chatQuestionExpectedCash,
      ChatbotTopic.lowStock => l10n.chatQuestionLowStock,
      ChatbotTopic.expiringSoon => l10n.chatQuestionExpiringSoon,
      ChatbotTopic.inventoryValue => l10n.chatQuestionInventoryValue,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final itemCount = _messages.length + (_isThinking ? 1 : 0);

    return Scaffold(
      appBar: PageHeader(
        title: l10n.chatbotTitle,
        subtitle: l10n.chatbotSubtitle,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              key: const Key('chatbot-message-list'),
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (index >= _messages.length) {
                  return _buildTyping(context);
                }
                return _buildMessage(context, _messages[index]);
              },
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                top: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.5,
                  ),
                ),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.touch_app_outlined,
                      size: 16,
                      color: context.appColors.accent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.chatbotSuggested,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Stack(
                  children: [
                    NotificationListener<ScrollMetricsNotification>(
                      onNotification: (notification) {
                        _setHasMoreQuestions(
                          notification.metrics.extentAfter > 0.5,
                        );
                        return false;
                      },
                      child: SizedBox(
                        height: 40,
                        child: ListView.separated(
                          key: const Key('chatbot-questions'),
                          controller: _questionsController,
                          scrollDirection: Axis.horizontal,
                          itemCount: ChatbotTopic.values.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final topic = ChatbotTopic.values[index];
                            final label = _questionLabel(topic, l10n);
                            return ActionChip(
                              key: Key('chatbot-question-${topic.name}'),
                              label: Text(label),
                              onPressed: _isThinking
                                  ? null
                                  : () => _ask(topic, label),
                            );
                          },
                        ),
                      ),
                    ),
                    if (_hasMoreQuestions)
                      Positioned(
                        top: 0,
                        right: 0,
                        bottom: 0,
                        width: 28,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            key: const Key('chatbot-questions-fade'),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  theme.colorScheme.surface.withValues(alpha: 0),
                                  theme.colorScheme.surface,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(BuildContext context, _ChatMessage message) {
    final theme = Theme.of(context);
    final isUser = message.isUser;
    final bubbleColor = isUser
        ? theme.colorScheme.primary
        : theme.colorScheme.surfaceContainerHighest;
    final textColor = isUser
        ? theme.colorScheme.onPrimary
        : theme.colorScheme.onSurface;

    final avatar = CircleAvatar(
      radius: 16,
      backgroundColor: isUser
          ? theme.colorScheme.primary
          : context.appColors.accent,
      child: Icon(
        isUser ? Icons.person_outline : Icons.smart_toy_outlined,
        size: 18,
        color: isUser ? theme.colorScheme.onPrimary : Colors.white,
      ),
    );
    final bubble = Container(
      constraints: const BoxConstraints(maxWidth: 560),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bubbleColor,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(14),
          topRight: const Radius.circular(14),
          bottomLeft: Radius.circular(isUser ? 14 : 4),
          bottomRight: Radius.circular(isUser ? 4 : 14),
        ),
      ),
      child: Text(
        message.text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: textColor,
          height: 1.4,
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: isUser
            ? [
                Flexible(child: bubble),
                const SizedBox(width: 8),
                avatar,
              ]
            : [
                avatar,
                const SizedBox(width: 8),
                Flexible(child: bubble),
              ],
      ),
    );
  }

  Widget _buildTyping(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: context.appColors.accent,
            child: const Icon(
              Icons.smart_toy_outlined,
              size: 18,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ],
      ),
    );
  }
}
