import 'package:flutter/material.dart';

import '../../../app/kaya_theme.dart';

class InsightsSheet extends StatelessWidget {
  const InsightsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).height < 500;
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        compact ? 14 : 22,
        20,
        compact ? 12 : 18,
      ),
      decoration: const BoxDecoration(
        color: KayaColors.canvas,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: KayaColors.blueSoft,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: KayaColors.blue,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Match opportunities',
                      style: TextStyle(
                        color: KayaColors.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Evidence to interpret together with the match context',
                      style: TextStyle(color: KayaColors.muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const _SampleDataTag(),
              const SizedBox(width: 12),
              IconButton(
                tooltip: 'Close insights',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, color: KayaColors.ink),
                style: IconButton.styleFrom(
                  backgroundColor: KayaColors.surface,
                  minimumSize: const Size(42, 42),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 12 : 18),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontal = constraints.maxWidth > 700;
                final cards = const [
                  _Opportunity(
                    category: 'SIDE-OUT',
                    title: 'Reception is turning into points',
                    summary: 'Kaya won 4 of the last 6 rallies after receiving serve.',
                    evidence: '4 / 6 rallies',
                    confidence: 'EARLY SIGNAL',
                    accent: KayaColors.blue,
                    icon: Icons.trending_up_rounded,
                  ),
                  _Opportunity(
                    category: 'SERVE PRESSURE',
                    title: 'Valeria is creating pressure',
                    summary: '#4 recorded 2 aces and 1 opponent error across 7 serves.',
                    evidence: '3 point events · 7 serves',
                    confidence: 'DEMO THRESHOLD MET',
                    accent: KayaColors.orange,
                    icon: Icons.sports_volleyball_rounded,
                  ),
                  _Opportunity(
                    category: 'ROTATION WATCH',
                    title: 'Keep an eye on rotation 5',
                    summary: 'Kaya conceded 3 of the last 4 rallies in this rotation.',
                    evidence: '3 / 4 rallies conceded',
                    confidence: 'SMALL SAMPLE',
                    accent: KayaColors.olive,
                    icon: Icons.sync_alt_rounded,
                  ),
                ];

                if (horizontal) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var index = 0; index < cards.length; index++) ...[
                        if (index > 0) const SizedBox(width: 12),
                        Expanded(child: cards[index]),
                      ],
                    ],
                  );
                }

                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: cards.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 12),
                  itemBuilder: (context, index) => SizedBox(
                    width: constraints.maxWidth * 0.82,
                    child: cards[index],
                  ),
                );
              },
            ),
          ),
          SizedBox(height: compact ? 9 : 14),
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 15,
                color: KayaColors.muted,
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'Suggestions are prompts, not instructions. The coach makes the call.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: KayaColors.muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.sports_handball_rounded, size: 16),
                label: const Text('BACK TO MATCH'),
                style: TextButton.styleFrom(
                  foregroundColor: KayaColors.blue,
                  textStyle: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Opportunity extends StatefulWidget {
  const _Opportunity({
    required this.category,
    required this.title,
    required this.summary,
    required this.evidence,
    required this.confidence,
    required this.accent,
    required this.icon,
  });

  final String category;
  final String title;
  final String summary;
  final String evidence;
  final String confidence;
  final Color accent;
  final IconData icon;

  @override
  State<_Opportunity> createState() => _OpportunityState();
}

class _OpportunityState extends State<_Opportunity> {
  bool? _useful;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KayaColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: KayaColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: widget.accent.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(widget.icon, size: 18, color: widget.accent),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: KayaColors.canvas,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.category,
                  style: TextStyle(
                    color: widget.accent,
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.55,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            widget.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: KayaColors.ink,
              fontSize: 14,
              height: 1.15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Text(
              widget.summary,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: KayaColors.muted,
                fontSize: 11,
                height: 1.35,
              ),
            ),
          ),
          Row(
            children: [
              const Icon(
                Icons.fact_check_outlined,
                size: 14,
                color: KayaColors.muted,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  widget.evidence,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: KayaColors.ink,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                widget.confidence,
                style: const TextStyle(
                  color: KayaColors.muted,
                  fontSize: 7,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.35,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _FeedbackButton(
                  label: 'Useful',
                  icon: Icons.thumb_up_alt_outlined,
                  selected: _useful == true,
                  selectedColor: KayaColors.green,
                  onTap: () =>
                      setState(() => _useful = _useful == true ? null : true),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _FeedbackButton(
                  label: 'Not useful',
                  icon: Icons.thumb_down_alt_outlined,
                  selected: _useful == false,
                  selectedColor: KayaColors.red,
                  onTap: () =>
                      setState(() => _useful = _useful == false ? null : false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeedbackButton extends StatelessWidget {
  const _FeedbackButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 170),
      decoration: BoxDecoration(
        color: selected
            ? selectedColor.withValues(alpha: 0.10)
            : KayaColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selected
              ? selectedColor.withValues(alpha: 0.45)
              : KayaColors.line,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 13,
                color: selected ? selectedColor : KayaColors.muted,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? selectedColor : KayaColors.muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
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

class _SampleDataTag extends StatelessWidget {
  const _SampleDataTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0E9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'SAMPLE DATA',
        style: TextStyle(
          color: KayaColors.orange,
          fontSize: 8,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
