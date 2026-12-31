import 'package:flutter/material.dart';

import '../../../app/kaya_theme.dart';
import '../models/match_settings.dart';

class NewMatchDialog extends StatefulWidget {
  const NewMatchDialog({
    required this.settings,
    required this.currentMatchInProgress,
    super.key,
  });

  final MatchSettings settings;
  final bool currentMatchInProgress;

  @override
  State<NewMatchDialog> createState() => _NewMatchDialogState();
}

class _NewMatchDialogState extends State<NewMatchDialog> {
  final _formKey = GlobalKey<FormState>();
  final _opponentNameController = TextEditingController();

  @override
  void dispose() {
    _opponentNameController.dispose();
    super.dispose();
  }

  void _startMatch() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_opponentNameController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    return AlertDialog(
      key: const ValueKey('new-match-dialog'),
      title: const Text('Start a new match'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                key: const ValueKey('new-match-opponent-name'),
                controller: _opponentNameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Opponent team name',
                  hintText: 'Enter the team you are playing',
                  prefixIcon: Icon(Icons.groups_2_outlined),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter the opponent team name.'
                    : null,
                onFieldSubmitted: (_) => _startMatch(),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: KayaColors.blueSoft,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  'Current settings and starting six will be used: best of '
                  '${settings.matchSetCount}, ${settings.regularSetPoints} points '
                  'for regular sets and ${settings.decidingSetPoints} for the '
                  'deciding set, ${settings.maxTimeoutsPerSet} timeouts of '
                  '${settings.timeoutSeconds}s, and ${settings.maxPlayerChanges} '
                  'player changes per set. You can still change settings during the match.',
                  style: const TextStyle(
                    color: KayaColors.ink,
                    fontSize: 10,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (widget.currentMatchInProgress) ...[
                const SizedBox(height: 9),
                const Text(
                  'The current match will remain saved as in progress; it will not be overwritten.',
                  style: TextStyle(
                    color: KayaColors.orange,
                    fontSize: 9,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('CANCEL'),
        ),
        FilledButton.icon(
          key: const ValueKey('confirm-new-match'),
          onPressed: _startMatch,
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('START MATCH'),
        ),
      ],
    );
  }
}
