import 'package:flutter/material.dart';
import '../../../models/weight_suggestion.dart';
import '../../../theme/app_theme.dart';
import '../session_formatters.dart';

// ─── Shared leaf widgets for the active-session cards ───────────────────────────

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  const StatusBadge({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = c.readableTint(color);
    return Container(
      margin: const EdgeInsets.only(bottom: 3),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: c.isDark ? 0.18 : 0.14),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: fg, letterSpacing: 0.5)),
    );
  }
}

class ReadOnlyField extends StatelessWidget {
  final String label;
  final String value;
  final bool dim;
  final bool strikethrough;
  final Color? accent;
  const ReadOnlyField({super.key, required this.label, required this.value, this.dim = false, this.strikethrough = false, this.accent});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: dim ? c.subtleFill : c.subtleFillStrong,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(children: [
        Text(label, style: TextStyle(fontSize: 8, color: c.inkSubtle, letterSpacing: 0.3)),
        Text(value, style: TextStyle(
          fontSize: 14, fontWeight: FontWeight.w700,
          color: accent != null ? c.readableTint(accent!) : (dim ? c.inkSubtle : c.inkPrimary),
          decoration: strikethrough ? TextDecoration.lineThrough : null,
        )),
      ]),
    );
  }
}

class ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const ActionTile({super.key, required this.icon, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final tokens = context.colors;
    final fg = color != null ? tokens.readableTint(color!) : tokens.inkPrimary;
    return ListTile(
      leading: Icon(icon, color: fg, size: 20),
      title: Text(label, style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.w600)),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      dense: true,
    );
  }
}

class TimedSetInput extends StatelessWidget {
  final bool running;
  final int elapsed;
  final bool stopped;
  final int target;
  final bool isCircuit;
  final VoidCallback onStart;
  final VoidCallback onStop;

  const TimedSetInput({super.key, 
    required this.running, required this.elapsed, required this.stopped,
    required this.target, this.isCircuit = false,
    required this.onStart, required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(children: [
      if (stopped)
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.check_circle, color: c.successFg, size: 20),
          const SizedBox(width: 8),
          Text(fmtSec(elapsed), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: c.inkPrimary)),
          const SizedBox(width: 4),
          Text('logged', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: c.inkSubtle)),
        ])
      else if (running)
        Column(children: [
          Text(fmtSec(elapsed), style: TextStyle(fontSize: 48, fontWeight: FontWeight.w300, color: c.inkPrimary)),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onStop,
            icon: const Icon(Icons.stop_circle_outlined),
            label: const Text('Stop'),
            style: OutlinedButton.styleFrom(foregroundColor: c.dangerFg, side: BorderSide(color: c.dangerBorder)),
          ),
        ])
      else
        Column(children: [
          Text('Target: ${fmtSec(target)}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: c.inkMuted)),
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, child: OutlinedButton.icon(
            onPressed: onStart,
            icon: const Icon(Icons.play_circle_outlined),
            label: Text(isCircuit ? 'Start Circuit' : 'Start Timer'),
          )),
        ]),
    ]);
  }
}

class SuggestionBadge extends StatelessWidget {
  final WeightSuggestion suggestion;
  const SuggestionBadge({super.key, required this.suggestion});

  @override
  Widget build(BuildContext context) {
    if (suggestion.type == SuggestionType.noHistory) {
      return const SizedBox.shrink();
    }

    final c = context.colors;
    final isTimed = suggestion.suggestedDurationSeconds != null;
    final Color fg;
    final Color bg;
    final Color border;
    final String tagLabel;

    switch (suggestion.type) {
      case SuggestionType.increase:
        fg = c.successFg;
        bg = c.successBg;
        border = c.successBorder;
        tagLabel = isTimed ? '↑ TIME' : '↑ WEIGHT';
      case SuggestionType.increaseReps:
        fg = c.accentInk;
        bg = c.accentBg;
        border = c.accentBorder;
        tagLabel = '↑ REPS';
      case SuggestionType.maintain:
      case SuggestionType.noHistory:
        fg = c.inkSecondary;
        bg = c.subtleFillStrong;
        border = c.subtleBorder;
        tagLabel = 'HOLD';
      case SuggestionType.decrease:
        fg = c.warningFg;
        bg = c.warningBg;
        border = c.warningBorder;
        tagLabel = isTimed ? '↓ TIME' : '↓ WEIGHT';
    }

    final String targetLabel;
    if (isTimed) {
      targetLabel = fmtSec(suggestion.suggestedDurationSeconds!);
    } else if (suggestion.suggestedKg != null &&
        suggestion.suggestedKg! > 0 &&
        suggestion.suggestedReps != null) {
      targetLabel =
          '${fmtW(suggestion.suggestedKg!)} kg × ${suggestion.suggestedReps}';
    } else if (suggestion.suggestedReps != null) {
      targetLabel = '× ${suggestion.suggestedReps}';
    } else if (suggestion.suggestedKg != null) {
      targetLabel = '${fmtW(suggestion.suggestedKg!)} kg';
    } else {
      targetLabel = '';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: fg.withValues(alpha: c.isDark ? 0.22 : 0.14),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              tagLabel,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: fg,
                letterSpacing: 0.4,
              ),
            ),
          ),
          if (targetLabel.isNotEmpty) ...[
            const SizedBox(width: 6),
            Padding(
              padding: const EdgeInsets.only(right: 2),
              child: Text(
                targetLabel,
                style: TextStyle(
                  fontSize: 12,
                  color: c.inkPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
