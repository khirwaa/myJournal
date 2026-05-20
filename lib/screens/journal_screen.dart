import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../providers/journal_provider.dart';
import '../widgets/journal_prompt_card.dart';
import 'summary_screen.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final _textController = TextEditingController();
  final _focusNode = FocusNode();
  String _currentPrompt = '';
  bool _showFollowUp = false;
  bool _promptLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<JournalProvider>();
      setState(() => _currentPrompt = provider.getPrompt());
      _loadPromptAsync(provider);
    });
  }

  void _loadPromptAsync(JournalProvider provider) {
    if (!provider.modelReady) return;
    setState(() => _promptLoading = true);
    provider.getOpeningPromptAsync().then((prompt) {
      if (mounted) {
        setState(() {
          _currentPrompt = prompt;
          _promptLoading = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onAreaChanged(JournalProvider provider) {
    final area = provider.currentEntry!.areas[provider.currentAreaIndex];
    _textController.text = area.text;
    _textController.selection =
        TextSelection.collapsed(offset: _textController.text.length);
    setState(() {
      _currentPrompt = provider.getPrompt();
      _showFollowUp = false;
    });
    _loadPromptAsync(provider);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JournalProvider>();
    if (provider.currentEntry == null) return const SizedBox.shrink();

    final areaIndex = provider.currentAreaIndex;
    final config = kLifeAreas[areaIndex];
    final area = provider.currentEntry!.areas[areaIndex];
    final progress = (areaIndex + 1) / kLifeAreas.length;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () {
            provider.cancelJournal();
            Navigator.pop(context);
          },
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${areaIndex + 1} of ${kLifeAreas.length}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              DateFormat('MMMM d, y').format(DateTime.now()),
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: AppTheme.divider,
            valueColor: AlwaysStoppedAnimation(config.color),
          ),
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Area header
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: config.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(config.icon, color: config.color, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(config.name,
                                style:
                                    Theme.of(context).textTheme.headlineMedium),
                            Text(
                              'Rate and reflect',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Score slider
                    _ScoreSlider(
                      value: area.score,
                      color: config.color,
                      onChanged: (v) {
                        provider.updateCurrentArea(score: v);
                      },
                    ),
                    const SizedBox(height: 24),

                    // AI Prompt
                    JournalPromptCard(
                      prompt: _currentPrompt,
                      loading: _promptLoading,
                      onRefresh: () {
                        setState(() => _currentPrompt = provider.getPrompt());
                        _loadPromptAsync(provider);
                      },
                    ),
                    const SizedBox(height: 16),

                    // Follow-up prompt
                    if (_showFollowUp) ...[
                      JournalPromptCard(
                        prompt: provider.getFollowUp(),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Text input
                    TextField(
                      controller: _textController,
                      focusNode: _focusNode,
                      maxLines: null,
                      minLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Write freely...',
                        hintStyle: TextStyle(color: AppTheme.textLight),
                      ),
                      style: Theme.of(context).textTheme.bodyLarge,
                      onChanged: (v) {
                        provider.updateCurrentArea(text: v);
                        if (v.length > 60 && !_showFollowUp) {
                          setState(() => _showFollowUp = true);
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Navigation
            _NavigationBar(
              saving: provider.saving,
              onBack: provider.canGoBack && !provider.saving
                  ? () {
                      provider.prevArea();
                      _onAreaChanged(provider);
                    }
                  : null,
              onNext: provider.canGoNext && !provider.saving
                  ? () {
                      provider.nextArea();
                      _onAreaChanged(provider);
                    }
                  : null,
              onFinish: !provider.canGoNext && !provider.saving
                  ? () => _finish(context, provider)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _finish(BuildContext context, JournalProvider provider) async {
    FocusScope.of(context).unfocus();
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final entry = await provider.finishJournal();
    if (!mounted) return;
    if (entry != null) {
      nav.pushReplacement(
        MaterialPageRoute(builder: (_) => SummaryScreen(entry: entry)),
      );
    } else {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save entry. Please try again.')),
      );
    }
  }
}

class _ScoreSlider extends StatelessWidget {
  final double value;
  final Color color;
  final ValueChanged<double> onChanged;

  const _ScoreSlider({
    required this.value,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Satisfaction', style: Theme.of(context).textTheme.bodyMedium),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  value.toStringAsFixed(1),
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: color,
              inactiveTrackColor: color.withValues(alpha: 0.2),
              thumbColor: color,
              overlayColor: color.withValues(alpha: 0.1),
              trackHeight: 4,
            ),
            child: Slider(
              value: value,
              min: 1,
              max: 10,
              divisions: 18,
              onChanged: onChanged,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Struggling', style: Theme.of(context).textTheme.labelSmall),
              Text('Thriving', style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavigationBar extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final VoidCallback? onFinish;
  final bool saving;

  const _NavigationBar({
    this.onBack,
    this.onNext,
    this.onFinish,
    this.saving = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      decoration: const BoxDecoration(
        color: AppTheme.cardColor,
        border: Border(top: BorderSide(color: AppTheme.divider)),
      ),
      child: Row(
        children: [
          if (onBack != null)
            OutlinedButton.icon(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: const Text('Back'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.textMid,
                side: const BorderSide(color: AppTheme.divider),
              ),
            ),
          const Spacer(),
          if (onNext != null)
            ElevatedButton.icon(
              onPressed: onNext,
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: const Text('Next'),
            ),
          if (onFinish != null || saving)
            ElevatedButton.icon(
              onPressed: onFinish,
              icon: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.check_rounded, size: 18),
              label: Text(saving ? 'Saving...' : 'Finish'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accent,
              ),
            ),
        ],
      ),
    );
  }
}
