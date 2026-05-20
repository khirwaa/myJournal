import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/journal_provider.dart';
import '../widgets/entry_card.dart';
import '../widgets/wheel_of_life_chart.dart';
import 'journal_screen.dart';
import 'summary_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JournalProvider>();
    final today = provider.todayEntry;
    final greeting = _greeting();

    return Scaffold(
      appBar: AppBar(
        title: Text(greeting),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Text(
              DateFormat('MMM d').format(DateTime.now()),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: 100),
              children: [
                // Today's wheel / CTA
                _TodaySection(todayEntry: today),
                const SizedBox(height: 24),
                // Recent entries
                if (provider.entries.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Recent Entries',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...provider.entries.take(10).map(
                        (e) => EntryCard(
                          entry: e,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SummaryScreen(entry: e),
                            ),
                          ),
                        ),
                      ),
                ] else
                  _EmptyState(
                    onSeedSample: () => provider.seedSampleEntry(),
                    saving: provider.saving,
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _startJournal(context, provider),
        icon: const Icon(Icons.edit_rounded),
        label: Text(today != null ? 'Update Today' : 'Start Journaling'),
      ),
    );
  }

  void _startJournal(BuildContext context, JournalProvider provider) {
    provider.startJournal();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const JournalScreen()),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }
}

class _TodaySection extends StatelessWidget {
  final dynamic todayEntry;

  const _TodaySection({this.todayEntry});

  @override
  Widget build(BuildContext context) {
    if (todayEntry == null) {
      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF2D1F3D), Color(0xFF1A2D3D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How are you today?',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap below to begin reflecting on your day across 6 life areas.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
            ),
            const SizedBox(height: 20),
            const Row(
              children: [
                _AreaDot(color: Color(0xFF66BB6A)),
                _AreaDot(color: Color(0xFF42A5F5)),
                _AreaDot(color: Color(0xFFEC407A)),
                _AreaDot(color: Color(0xFFAB47BC)),
                _AreaDot(color: Color(0xFFFFA726)),
                _AreaDot(color: Color(0xFF26A69A)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Health · Career · Relationships · Growth · Fun · Environment',
                    style: TextStyle(color: Colors.white54, fontSize: 11),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Today's Wheel",
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      'Score: ${todayEntry.averageScore.toStringAsFixed(1)} / 10',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              WheelOfLifeChart(areas: todayEntry.areas, size: 140),
            ],
          ),
        ],
      ),
    );
  }
}

class _AreaDot extends StatelessWidget {
  final Color color;

  const _AreaDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback? onSeedSample;
  final bool saving;

  const _EmptyState({this.onSeedSample, this.saving = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const Icon(Icons.book_outlined, size: 64, color: AppTheme.textLight),
          const SizedBox(height: 16),
          Text(
            'Your journal is empty',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Start your first entry to see your Wheel of Life come alive.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (onSeedSample != null) ...[
            const SizedBox(height: 20),
            TextButton.icon(
              onPressed: saving ? null : onSeedSample,
              icon: saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.science_outlined, size: 16),
              label: Text(saving ? 'Loading...' : 'Load sample entry'),
            ),
          ],
        ],
      ),
    );
  }
}
