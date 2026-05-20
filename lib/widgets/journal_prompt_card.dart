import 'package:flutter/material.dart';
import '../core/theme.dart';

class JournalPromptCard extends StatefulWidget {
  final String prompt;
  final VoidCallback? onRefresh;
  final bool loading;

  const JournalPromptCard({
    super.key,
    required this.prompt,
    this.onRefresh,
    this.loading = false,
  });

  @override
  State<JournalPromptCard> createState() => _JournalPromptCardState();
}

class _JournalPromptCardState extends State<JournalPromptCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;
  String _displayed = '';

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _slide = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _displayed = widget.prompt;
    _ctrl.forward();
  }

  @override
  void didUpdateWidget(JournalPromptCard old) {
    super.didUpdateWidget(old);
    if (old.prompt != widget.prompt) {
      _ctrl.reset();
      setState(() => _displayed = widget.prompt);
      _ctrl.forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slide,
      child: FadeTransition(
        opacity: _fade,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.divider),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  size: 16,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Prompt',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                          ),
                    ),
                    const SizedBox(height: 4),
                    if (widget.loading)
                      Row(
                        children: [
                          const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.5,
                              color: AppTheme.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Thinking…',
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppTheme.textLight,
                                      fontStyle: FontStyle.italic,
                                    ),
                          ),
                        ],
                      )
                    else
                      Text(
                        _displayed,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textDark,
                              height: 1.5,
                            ),
                      ),
                  ],
                ),
              ),
              if (widget.onRefresh != null)
                GestureDetector(
                  onTap: widget.onRefresh,
                  child: const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(
                      Icons.refresh_rounded,
                      size: 18,
                      color: AppTheme.textLight,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
