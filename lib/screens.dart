import 'package:flutter/material.dart';
import 'data.dart';
import 'painters.dart';
import 'theme.dart';

class PillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool iconAfter;
  final Color bg;
  final Color fg;
  final Color? border;
  final bool busy;
  final double height;

  const PillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.iconAfter = false,
    this.bg = C.orange,
    this.fg = Colors.white,
    this.border,
    this.busy = false,
    this.height = 60,
  });

  @override
  Widget build(BuildContext context) {
    final iconW = busy
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
          )
        : (icon == null ? null : Icon(icon, color: fg, size: 24));
    final text = Text(label, style: ts(20, w: 700, color: fg));
    final children = <Widget>[
      if (iconW != null && !iconAfter) ...[iconW, const SizedBox(width: 12)],
      text,
      if (iconW != null && iconAfter) ...[const SizedBox(width: 12), iconW],
    ];
    final shape = StadiumBorder(
      side: border != null ? BorderSide(color: border!, width: 1.6) : BorderSide.none,
    );
    return Material(
      color: bg,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: busy ? null : onTap,
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Center(child: Row(mainAxisSize: MainAxisSize.min, children: children)),
        ),
      ),
    );
  }
}

// ───────────────────────── Screen 1: intro ─────────────────────────

class IntroScreen extends StatelessWidget {
  final VoidCallback onStart;
  const IntroScreen({super.key, required this.onStart});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: C.bg,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: w * 0.52,
                    child: CustomPaint(painter: HeaderPainter()),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ההוויות שלי להיום', style: ts(38, w: 800)),
                        const SizedBox(height: 10),
                        Text('בכל בוקר בוחרים את ההוויות שילוו אתכם במהלך היום.',
                            style: ts(20, height: 1.6)),
                        const SizedBox(height: 26),
                        const _StepsCard(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: PillButton(
                label: 'מתחילים',
                icon: Icons.arrow_back,
                iconAfter: true,
                onTap: onStart,
                height: 64,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepsCard extends StatelessWidget {
  const _StepsCard();

  static const steps = [
    ('בוחרים', 'עד 5 הוויות שחשוב לכם להיות היום, או כאלה שאתם רוצים לפתח. אפשר גם פחות.'),
    ('מקבלים', 'תמונה מעוצבת עם ההוויות שבחרתם.'),
    ('שומרים', 'כרקע לנייד, או משתפים עם מי שרוצים.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [BoxShadow(color: Color(0x18000000), blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: C.peach, shape: BoxShape.circle),
                    child: Text('${i + 1}', style: ts(22, w: 700, color: C.orangeDark)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(steps[i].$1, style: ts(21, w: 700)),
                        const SizedBox(height: 2),
                        Text(steps[i].$2, style: ts(17, height: 1.6)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (i < steps.length - 1)
              const Divider(height: 1, thickness: 1, indent: 18, endIndent: 18, color: C.divider),
          ],
        ],
      ),
    );
  }
}

// ───────────────────── Screens 2–4: choose beings ─────────────────────

class SelectScreen extends StatelessWidget {
  final bool female;
  final Set<int> selected;
  final List<String> customs; // free-text beings entered by the user
  final ValueChanged<bool> onGender;
  final ValueChanged<int> onToggle;
  final VoidCallback onAddCustom;
  final ValueChanged<int> onEditCustom;
  final VoidCallback onConfirm;

  const SelectScreen({
    super.key,
    required this.female,
    required this.selected,
    required this.customs,
    required this.onGender,
    required this.onToggle,
    required this.onAddCustom,
    required this.onEditCustom,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final count = selected.length + customs.length;
    final full = count >= maxBeings;
    return Scaffold(
      backgroundColor: C.bg,
      body: Column(
        children: [
          Expanded(
            child: SafeArea(
              bottom: false,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 26, 20, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('אילו הוויות חשוב לכם להיות היום?', style: ts(27, w: 800, height: 1.25)),
                          const SizedBox(height: 8),
                          Text('עד 5, אפשר גם פחות', style: ts(17)),
                          const SizedBox(height: 22),
                          _GenderToggle(female: female, onChanged: onGender),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 11,
                        crossAxisSpacing: 11,
                        childAspectRatio: 1.85,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, i) {
                          if (i >= beings.length + customs.length) {
                            // The free-text "other" chip is always last.
                            return _BeingChip(
                              text: 'אחר: ____',
                              selected: false,
                              dim: full,
                              onTap: onAddCustom,
                            );
                          }
                          if (i >= beings.length) {
                            final j = i - beings.length;
                            return _BeingChip(
                              text: customs[j],
                              selected: true,
                              dim: false,
                              onTap: () => onEditCustom(j),
                            );
                          }
                          final b = beings[i];
                          final sel = selected.contains(b.id);
                          return _BeingChip(
                            text: b.text(female),
                            selected: sel,
                            dim: full && !sel,
                            onTap: () => onToggle(b.id),
                          );
                        },
                        childCount: beings.length + customs.length + 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              color: C.bg,
              border: Border(top: BorderSide(color: C.divider)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                child: Row(
                  children: [
                    RichText(
                      text: TextSpan(
                        style: ts(16),
                        children: [
                          const TextSpan(text: 'נבחרו '),
                          TextSpan(
                              text: '$count', style: ts(18, w: 700, color: C.orangeDark)),
                          const TextSpan(text: ' מתוך 5'),
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: PillButton(
                        label: 'אלו ההוויות שלי',
                        bg: count == 0 ? C.disabled : C.orange,
                        onTap: count == 0 ? null : onConfirm,
                        height: 62,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GenderToggle extends StatelessWidget {
  final bool female;
  final ValueChanged<bool> onChanged;
  const _GenderToggle({required this.female, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget seg(String label, bool isFemale) {
      final on = female == isFemale;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(isFemale),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 92,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? C.chipSelected : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(label, style: ts(19, w: 600, color: on ? Colors.white : C.ink)),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 14, offset: Offset(0, 5))],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [seg('זכר', false), seg('נקבה', true)]),
    );
  }
}

class _BeingChip extends StatelessWidget {
  final String text;
  final bool selected;
  final bool dim;
  final VoidCallback onTap;
  const _BeingChip(
      {required this.text, required this.selected, required this.dim, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: dim ? 0.5 : 1,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: dim ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? C.chipSelected : Colors.white,
            borderRadius: BorderRadius.circular(40),
            boxShadow: selected
                ? const []
                : const [BoxShadow(color: Color(0x14000000), blurRadius: 14, offset: Offset(0, 5))],
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(text, style: ts(18, w: 500, color: selected ? Colors.white : C.ink)),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Screen 5: result ─────────────────────────

class ResultScreen extends StatelessWidget {
  final List<String> words;
  final VoidCallback onEdit;
  final VoidCallback onWallpaper;
  final VoidCallback onShare;
  final VoidCallback onStreak;
  final int streak;
  final bool busy;

  const ResultScreen({
    super.key,
    required this.words,
    required this.onEdit,
    required this.onWallpaper,
    required this.onShare,
    required this.onStreak,
    required this.streak,
    required this.busy,
  });

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final cardW = (w * 0.6).clamp(200.0, 320.0);
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            children: [
              if (streak > 0)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: GestureDetector(
                    onTap: onStreak,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 18),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: const [
                          BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 4))
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.local_fire_department_rounded,
                              color: C.orange, size: 22),
                          const SizedBox(width: 6),
                          Text(streak == 1 ? 'יום רצוף' : '$streak ימים רצופים',
                              style: ts(15, w: 600)),
                        ],
                      ),
                    ),
                  ),
                ),
              Text('אלו ההוויות שלכם להיום',
                  textAlign: TextAlign.center, style: ts(31, w: 800, height: 1.25)),
              const SizedBox(height: 12),
              Text('שמרו את התמונה כרקע לנייד, כדי שילוו אתכם לאורך היום.',
                  textAlign: TextAlign.center, style: ts(19, height: 1.6)),
              const SizedBox(height: 24),
              Container(
                width: cardW,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFEBDDD3), width: 1.5),
                  boxShadow: const [
                    BoxShadow(color: Color(0x1A000000), blurRadius: 24, offset: Offset(0, 8))
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: AspectRatio(
                    aspectRatio: 9 / 16,
                    child: CustomPaint(painter: BeingsPainter(words, card: true)),
                  ),
                ),
              ),
              const SizedBox(height: 26),
              PillButton(
                label: 'ערוך הוויות',
                icon: Icons.edit_outlined,
                bg: C.peach,
                fg: C.orangeDark,
                onTap: onEdit,
              ),
              const SizedBox(height: 14),
              PillButton(
                label: 'שמירה כרקע לנייד',
                icon: Icons.file_download_outlined,
                busy: busy,
                onTap: onWallpaper,
                height: 64,
              ),
              const SizedBox(height: 14),
              PillButton(
                label: 'שיתוף',
                icon: Icons.ios_share,
                bg: Colors.transparent,
                fg: C.ink,
                border: C.ink,
                onTap: busy ? null : onShare,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
