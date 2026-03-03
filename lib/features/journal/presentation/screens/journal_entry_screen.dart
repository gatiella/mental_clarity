import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/journal_entry.dart';
import '../providers/journal_provider.dart';

class JournalEntryScreen extends ConsumerStatefulWidget {
  final String? entryId;
  const JournalEntryScreen({super.key, this.entryId});

  @override
  ConsumerState<JournalEntryScreen> createState() => _JournalEntryScreenState();
}

class _JournalEntryScreenState extends ConsumerState<JournalEntryScreen> {
  late final TextEditingController _bodyController;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _bodyController = TextEditingController();
    // ✅ Load existing entry after first frame if editing
    if (widget.entryId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await ref.read(journalFormProvider.notifier).loadForEdit(widget.entryId!);
        // Sync the text controller with loaded body
        final body = ref.read(journalFormProvider).body;
        _bodyController.text = body;
        setState(() => _loaded = true);
      });
    } else {
      _loaded = true;
    }
  }

  @override
  void dispose() {
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state    = ref.watch(journalFormProvider);
    final notifier = ref.read(journalFormProvider.notifier);
    final isEditing = widget.entryId != null;

    ref.listen<JournalFormState>(journalFormProvider, (_, next) {
      if (next.saved) {
        ref.invalidate(recentJournalEntriesProvider);
        notifier.reset();
        if (context.mounted) context.pop();
      }
    });

    const allTags = ['Work', 'Family', 'Health', 'Social', 'Finance', 'Personal'];

    // Show loading spinner while fetching existing entry
    if (isEditing && !_loaded) {
      return Scaffold(
        appBar: AppBar(title: Text(isEditing ? 'Edit Entry' : 'New Entry')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Entry' : 'New Entry'),
        actions: [
          if (state.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            TextButton(
              onPressed: notifier.save,
              child: const Text('Save'),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Mood ────────────────────────────────────────────────────────
          Text('How are you feeling?',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: MoodEmoji.values.map((mood) {
              final selected = mood == state.mood;
              return GestureDetector(
                onTap: () => notifier.setMood(mood),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppTheme.journalColor.withOpacity(0.15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected
                          ? AppTheme.journalColor
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(mood.emoji,
                          style: TextStyle(fontSize: selected ? 34 : 28)),
                      const SizedBox(height: 4),
                      Text(mood.label,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: selected ? AppTheme.journalColor : null,
                                fontWeight:
                                    selected ? FontWeight.w700 : null,
                              )),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // ── Body text ──────────────────────────────────────────────────
          Text('Write about your day',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          // ✅ Uses controller so pre-loaded text is visible
          TextField(
            controller: _bodyController,
            maxLines: 8,
            minLines: 5,
            decoration: const InputDecoration(
              hintText: 'What happened? How did you feel?',
            ),
            onChanged: notifier.setBody,
          ),
          const SizedBox(height: 24),

          // ── Tags ────────────────────────────────────────────────────────
          Text('Tag this entry',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: allTags.map((tag) {
              final selected = state.tags.contains(tag);
              return FilterChip(
                label: Text(tag),
                selected: selected,
                selectedColor: AppTheme.journalColor.withOpacity(0.15),
                checkmarkColor: AppTheme.journalColor,
                side: BorderSide(
                  color: selected
                      ? AppTheme.journalColor
                      : Theme.of(context).colorScheme.outline,
                ),
                labelStyle: TextStyle(
                    color: selected ? AppTheme.journalColor : null,
                    fontWeight: selected ? FontWeight.w600 : null),
                onSelected: (_) => notifier.toggleTag(tag),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          if (state.failure != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                state.failure!.message,
                style:
                    TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),

          FilledButton(
            onPressed: state.isLoading ? null : notifier.save,
            child: const Text('Save Entry'),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}