import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'scene.dart';

class C {
  static const ink = Color(0xFF14110F);
  static const ink2 = Color(0xFF2A1E14);
  static const cream = Color(0xFFF7F1E6);
  static const amber = Color(0xFFE8A33D);
  static const brown = Color(0xFF7A4A1E);
  static const muted = Color(0xFF6B5E52);
  static const line = Color(0xFFE6DACA);
  static const green = Color(0xFF3F8F5B);
  static const red = Color(0xFFC0483A);
}

TextStyle sans(double s, {FontWeight w = FontWeight.w300, Color c = C.ink, double h = 1.5}) =>
    TextStyle(fontFamily: 'ThmanyahSans', fontSize: s, fontWeight: w, color: c, height: h);
TextStyle disp(double s, {FontWeight w = FontWeight.w700, Color c = C.ink, double h = 1.25}) =>
    TextStyle(fontFamily: 'ThmanyahSerifDisplay', fontSize: s, fontWeight: w, color: c, height: h);
TextStyle body(double s, {Color c = C.ink}) =>
    TextStyle(fontFamily: 'ThmanyahSerifText', fontSize: s, fontWeight: FontWeight.w400, color: c, height: 1.9);

bool narrow(BuildContext c) => MediaQuery.sizeOf(c).width < 860;

// ───────── البيانات (عدّل المحتوى من هنا) ─────────
class Q {
  final String q;
  final List<String> o;
  final int a; // رقم الإجابة الصحيحة
  const Q(this.q, this.o, this.a);
}

class Lesson {
  final String title, unit, videoId, summary;
  final List<Q> quiz;
  const Lesson(this.title, this.unit, this.videoId, this.summary, this.quiz);
}

class Result {
  final String title;
  final int score, total;
  const Result(this.title, this.score, this.total);

  Map<String, dynamic> toJson() => {'title': title, 'score': score, 'total': total};

  factory Result.fromJson(Map<String, dynamic> json) => Result(
        (json['title'] ?? '').toString(),
        (json['score'] as num?)?.toInt() ?? 0,
        (json['total'] as num?)?.toInt() ?? 0,
      );
}

const grades = [
  'الأول الإعدادي',
  'الثاني الإعدادي',
  'الثالث الإعدادي',
  'الأول الثانوي (بكالوريا)',
  'الثاني الثانوي (بكالوريا)',
  'الثالث الثانوي (بكالوريا)',
  'الثانوية العامة (نظام قديم)',
];

const governorates = [
  'القاهرة',
  'الجيزة',
  'الإسكندرية',
  'الدقهلية',
  'البحر الأحمر',
  'البحيرة',
  'الفيوم',
  'الغربية',
  'الإسماعيلية',
  'المنوفية',
  'المنيا',
  'القليوبية',
  'الوادي الجديد',
  'السويس',
  'أسوان',
  'أسيوط',
  'بني سويف',
  'بورسعيد',
  'دمياط',
  'الشرقية',
  'جنوب سيناء',
  'كفر الشيخ',
  'مطروح',
  'الأقصر',
  'قنا',
  'شمال سيناء',
  'سوهاج',
];

const lessons = [
  Lesson('مقدمة الوحدة', 'النحو', '', 'تمهيد للوحدة وأهدافها. أضف ملخص الدرس هنا.', []),
  Lesson(
    'الفاعل',
    'النحو',
    '', // ضع هنا معرّف فيديو اليوتيوب
    'الفاعل اسم مرفوع يأتي بعد فعل مبني للمعلوم، ويدل على من قام بالفعل أو اتصف به، مثل: حضرَ الطالبُ. '
        'وعلامات رفعه: الضمة في المفرد وجمع التكسير وجمع المؤنث السالم، والألف في المثنى، والواو في جمع المذكر السالم.',
    [
      Q('ما إعراب كلمة (محمدٌ) في جملة: حضرَ محمدٌ؟', ['فاعل مرفوع', 'مفعول به منصوب', 'مبتدأ مرفوع', 'نائب فاعل'], 0),
      Q('الفاعل اسم مرفوع يأتي بعد فعل …', ['مبني للمعلوم', 'مبني للمجهول', 'حرف جر', 'حرف عطف'], 0),
      Q('أي الجمل التالية تحتوي على فاعل؟', ['نجحَ الطالبُ', 'الطالبُ مجتهدٌ', 'إنَّ العلمَ نورٌ', 'في الدار رجلٌ'], 0),
      Q('ما علامة رفع الفاعل في: جاءَ المعلمونَ؟', ['الواو لأنه جمع مذكر سالم', 'الضمة الظاهرة', 'الألف لأنه مثنى', 'الياء لأنه جمع'], 0),
      Q('ما الفاعل في جملة: كتبَ الطالبُ الدرسَ؟', ['الطالبُ', 'الدرسَ', 'كتبَ', 'لا يوجد فاعل'], 0),
    ],
  ),
  Lesson('نائب الفاعل', 'النحو', '', 'سيُضاف ملخص الدرس هنا.', []),
  Lesson('المبتدأ والخبر', 'النحو', '', 'سيُضاف ملخص الدرس هنا.', []),
];

class Medal {
  final String title, hint;
  final IconData icon;
  final bool Function(AppState) test;
  Medal(this.title, this.hint, this.icon, this.test);
}

final medals = [
  Medal('أول خطوة', 'أنهِ أول اختبار', Icons.rocket_launch_outlined, (s) => s.results.isNotEmpty),
  Medal('متفوق', 'درجة كاملة في اختبار', Icons.emoji_events_outlined, (s) => s.results.any((r) => r.score == r.total)),
  Medal('مثابر', 'اجمع ٥٠ نقطة', Icons.local_fire_department_outlined, (s) => s.xp >= 50),
  Medal('نجم المنصة', 'اجمع ١٠٠ نقطة', Icons.star_outline, (s) => s.xp >= 100),
  Medal('محترف', 'أنهِ ٣ اختبارات', Icons.workspace_premium_outlined, (s) => s.results.length >= 3),
  Medal('أسطورة', 'اجمع ٣٠٠ نقطة', Icons.military_tech_outlined, (s) => s.xp >= 300),
];

// حالة التطبيق (مربوطة بـ Supabase مع إبقاء التوافق الكامل مع واجهة التطبيق)
class AppState extends ChangeNotifier {
  SupabaseClient get _sb => Supabase.instance.client;
  StreamSubscription<AuthState>? _authSub;

  String? name;
  String grade = 'الثالث الإعدادي';
  String phone = '';
  String governorate = 'القاهرة';
  String address = '';
  int xp = 0;
  final results = <Result>[];

  AppState() {
    _listenAuth();
  }

  bool get loggedIn => name != null || _sb.auth.currentUser != null;
  int get level => xp ~/ 100 + 1;
  double get progress => (xp % 100) / 100;

  String get fullLocation {
    if (address.trim().isEmpty) return governorate;
    return '$governorate - ${address.trim()}';
  }

  void _listenAuth() {
    _authSub?.cancel();
    try {
      _authSub = _sb.auth.onAuthStateChange.listen((data) async {
        final user = data.session?.user;
        if (user != null) {
          await loadProfile();
        }
      });
    } catch (_) {}
  }

  Future<void> loadProfile() async {
    try {
      final user = _sb.auth.currentUser;
      if (user == null) return;

      final meta = user.userMetadata ?? {};
      final row = await _sb.from('profiles').select().eq('id', user.id).maybeSingle();
      if (row != null) {
        name = (row['name'] as String?)?.trim().isNotEmpty == true
            ? row['name'].toString()
            : (meta['name']?.toString() ?? user.email?.split('@').first ?? name);
        if (row['grade'] != null && row['grade'].toString().isNotEmpty) {
          grade = row['grade'].toString();
        } else if (meta['grade'] != null) {
          grade = meta['grade'].toString();
        }
        phone = (row['phone'] ?? meta['phone'] ?? phone).toString();
        if ((row['governorate'] ?? meta['governorate']) != null &&
            (row['governorate'] ?? meta['governorate']).toString().isNotEmpty) {
          governorate = (row['governorate'] ?? meta['governorate']).toString();
        }
        address = (row['address'] ?? meta['address'] ?? address).toString();
        xp = (row['xp'] as num?)?.toInt() ?? xp;
        results.clear();
        if (row['results'] is List) {
          for (final item in (row['results'] as List)) {
            if (item is Map<String, dynamic>) {
              results.add(Result.fromJson(item));
            } else if (item is Map) {
              results.add(Result.fromJson(Map<String, dynamic>.from(item)));
            }
          }
        }
      } else {
        name ??= meta['name']?.toString() ?? user.email?.split('@').first ?? 'طالب';
        if (meta['grade'] != null) grade = meta['grade'].toString();
        if (meta['phone'] != null) phone = meta['phone'].toString();
        if (meta['governorate'] != null) governorate = meta['governorate'].toString();
        if (meta['address'] != null) address = meta['address'].toString();
        await _syncProfile();
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _syncProfile() async {
    try {
      final user = _sb.auth.currentUser;
      if (user == null) return;
      await _sb.from('profiles').upsert({
        'id': user.id,
        'name': name,
        'grade': grade,
        'phone': phone,
        'governorate': governorate,
        'address': address,
        'xp': xp,
        'results': results.map((e) => e.toJson()).toList(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (_) {}
  }

  void login(
    String n, [
    String? g,
    String? studentPhone,
    String? studentGov,
    String? studentAddress,
  ]) {
    name = n;
    if (g != null && g.isNotEmpty) grade = g;
    if (studentPhone != null && studentPhone.isNotEmpty) phone = studentPhone;
    if (studentGov != null && studentGov.isNotEmpty) governorate = studentGov;
    if (studentAddress != null && studentAddress.isNotEmpty) address = studentAddress;
    notifyListeners();
    unawaited(_syncProfile());
  }

  void logout() {
    name = null;
    phone = '';
    governorate = 'القاهرة';
    address = '';
    xp = 0;
    results.clear();
    notifyListeners();
    unawaited(() async {
      try {
        await _sb.auth.signOut();
      } catch (_) {}
    }());
  }

  void finish(Result r) {
    results.add(r);
    xp += r.score * 10;
    notifyListeners();
    unawaited(_syncProfile());
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}

final app = AppState();

// ───────── الحركة ─────────
class Reveal extends StatefulWidget {
  final Widget child;
  final int delay;
  final Offset from;
  const Reveal({super.key, required this.child, this.delay = 0, this.from = const Offset(0, .15)});
  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> {
  bool _go = false, _shown = false;
  ScrollPosition? _pos;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pos?.removeListener(_check);
    _pos = Scrollable.maybeOf(context)?.position;
    _pos?.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (_go || !mounted) return;
    final o = context.findRenderObject();
    if (o is! RenderBox || !o.attached || !o.hasSize) return;
    if (o.localToGlobal(Offset.zero).dy < MediaQuery.sizeOf(context).height * .92) {
      _go = true;
      Future.delayed(Duration(milliseconds: widget.delay), () {
        if (mounted) setState(() => _shown = true);
      });
    }
  }

  @override
  void dispose() {
    _pos?.removeListener(_check);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
        opacity: _shown ? 1 : 0,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOut,
        child: AnimatedSlide(
          offset: _shown ? Offset.zero : widget.from,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      );
}

class Float extends StatefulWidget {
  final Widget child;
  final double amp, phase;
  const Float({super.key, required this.child, this.amp = 10, this.phase = 0});
  @override
  State<Float> createState() => _FloatState();
}

class _FloatState extends State<Float> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: c,
        child: widget.child,
        builder: (_, ch) => Transform.translate(
          offset: Offset(0, math.sin((c.value + widget.phase) * 2 * math.pi) * widget.amp),
          child: ch,
        ),
      );
}

class Lift extends StatefulWidget {
  final Widget Function(bool hovered) builder;
  final VoidCallback? onTap;
  final double dy;
  const Lift({super.key, required this.builder, this.onTap, this.dy = -6});
  @override
  State<Lift> createState() => _LiftState();
}

class _LiftState extends State<Lift> {
  bool h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (_) => setState(() => h = true),
        onExit: (_) => setState(() => h = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(0, h ? widget.dy : 0, 0),
            child: widget.builder(h),
          ),
        ),
      );
}

class AText extends StatelessWidget {
  final String t;
  final TextStyle s;
  const AText(this.t, this.s, {super.key});
  @override
  Widget build(BuildContext context) =>
      AnimatedDefaultTextStyle(style: s, duration: const Duration(milliseconds: 250), child: Text(t));
}

class AnimBar extends StatelessWidget {
  final double v;
  final Color fg, bg;
  const AnimBar(this.v, {super.key, this.fg = C.amber, this.bg = C.line});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: v),
          duration: const Duration(milliseconds: 1100),
          curve: Curves.easeOutCubic,
          builder: (_, t, __) => LinearProgressIndicator(value: t, minHeight: 10, color: fg, backgroundColor: bg),
        ),
      );
}

class RingPainter extends CustomPainter {
  final double v, w;
  final Color fg, bg;
  RingPainter(this.v, this.fg, this.bg, this.w);
  @override
  void paint(Canvas c, Size s) {
    final r = Rect.fromLTWH(w / 2, w / 2, s.width - w, s.height - w);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..color = bg;
    c.drawArc(r, 0, 2 * math.pi, false, p);
    p.color = fg;
    c.drawArc(r, -math.pi / 2, 2 * math.pi * v, false, p);
  }

  @override
  bool shouldRepaint(RingPainter o) => o.v != v;
}

class AnimRing extends StatelessWidget {
  final double v, size;
  final Color fg, bg;
  final Widget child;
  const AnimRing({super.key, required this.v, required this.size, required this.child, this.fg = C.amber, this.bg = C.line});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: v),
        duration: const Duration(milliseconds: 1300),
        curve: Curves.easeOutCubic,
        builder: (_, t, __) => SizedBox(
          width: size,
          height: size,
          child: CustomPaint(painter: RingPainter(t, fg, bg, 12), child: Center(child: child)),
        ),
      );
}

// ───────── مكوّنات عامة ─────────
class Btn extends StatelessWidget {
  final String t;
  final VoidCallback onTap;
  final bool small, outline, onDark, ink;
  const Btn(this.t, this.onTap, {super.key, this.small = false, this.outline = false, this.onDark = false, this.ink = false});
  @override
  Widget build(BuildContext context) {
    final fg = outline ? (onDark ? Colors.white : C.ink) : C.ink;
    return Lift(
      dy: -2,
      onTap: onTap,
      builder: (h) {
        final bg = ink
            ? (h ? C.ink2 : C.ink)
            : outline
                ? (h ? fg : Colors.transparent)
                : (h ? const Color(0xFFF2B85C) : C.amber);
        final tc = ink
            ? Colors.white
            : outline
                ? (h ? (onDark ? C.ink : Colors.white) : fg)
                : C.ink;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: EdgeInsets.symmetric(horizontal: small ? 20 : 32, vertical: small ? 10 : 16),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(40),
            border: outline ? Border.all(color: fg, width: 1.5) : null,
            boxShadow: [if (!outline && !ink && h) BoxShadow(color: C.amber.withAlpha(110), blurRadius: 24, offset: const Offset(0, 8))],
          ),
          child: Text(t, textAlign: TextAlign.center, style: sans(small ? 15 : 17, w: FontWeight.w700, c: tc)),
        );
      },
    );
  }
}

class Wide extends StatelessWidget {
  final Widget child;
  final double pad;
  const Wide({super.key, required this.child, this.pad = 0});
  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Padding(padding: EdgeInsets.symmetric(horizontal: narrow(context) ? 20 : 40, vertical: pad), child: child),
        ),
      );
}

class Grid extends StatelessWidget {
  final List<Widget> items;
  final int cols;
  final double gap;
  const Grid(this.items, {super.key, this.cols = 4, this.gap = 20});
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (c, bc) {
        final n = bc.maxWidth < 560 ? 1 : (bc.maxWidth < 900 ? math.min(2, cols) : cols);
        final w = (bc.maxWidth - gap * (n - 1)) / n;
        return Wrap(spacing: gap, runSpacing: gap, children: [for (final i in items) SizedBox(width: w, child: i)]);
      });
}

class Box extends StatelessWidget {
  final Widget child;
  final Color color;
  final double pad;
  const Box({super.key, required this.child, this.color = paper, this.pad = 28});
  @override
  Widget build(BuildContext context) => Paper(color: color, pad: pad, child: child);
}

class Nav extends StatelessWidget {
  final bool dark;
  const Nav({super.key, this.dark = false});
  @override
  Widget build(BuildContext context) {
    final fg = dark ? Colors.white : C.ink;
    const items = {'الرئيسية': '/', 'الدروس': '/lesson', 'إنجازاتي': '/achievements'};
    final n = narrow(context);
    return Wide(
      child: SizedBox(
        height: 92,
        child: ListenableBuilder(
          listenable: app,
          builder: (context, _) => Row(children: [
            Lift(
              dy: -2,
              onTap: () => context.go('/'),
              builder: (_) => Image.asset(dark ? 'assets/images/logo_light.png' : 'assets/images/logo_dark.png', height: 52),
            ),
            const Spacer(),
            if (!n)
              for (final e in items.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Lift(
                    dy: -2,
                    onTap: () => context.go(e.value),
                    builder: (h) => AText(e.key, sans(16, w: FontWeight.w700, c: h ? C.amber : fg)),
                  ),
                ),
            const SizedBox(width: 8),
            app.loggedIn
                ? Btn(app.name ?? 'حسابي', () => context.go('/profile'), small: true)
                : Btn('ابدأ مجانًا', () => context.go('/auth'), small: true),
            if (n)
              PopupMenuButton<String>(
                icon: Icon(Icons.menu, color: fg),
                onSelected: (v) => context.go(v),
                itemBuilder: (_) => [for (final e in items.entries) PopupMenuItem<String>(value: e.value, child: Text(e.key))],
              ),
          ]),
        ),
      ),
    );
  }
}

class Footer extends StatelessWidget {
  const Footer({super.key});
  @override
  Widget build(BuildContext context) => Container(
        color: C.ink,
        child: Wide(
          pad: 48,
          child: Column(children: [
            Row(children: [
              Image.asset('assets/images/logo_light.png', height: 56),
              const Spacer(),
              Text('منصة تعليمية مجانية', style: sans(16, w: FontWeight.w700, c: C.amber)),
            ]),
            const SizedBox(height: 24),
            const Divider(color: Colors.white24),
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text('© ٢٠٢٦ أ/ محمد النقيب — جميع الحقوق محفوظة', style: sans(15, c: Colors.white70)),
            ),
          ]),
        ),
      );
}

class Shell extends StatelessWidget {
  final Widget child;
  const Shell({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: C.ink,
        body: SingleChildScrollView(
          child: CustomPaint(
            painter: const BoardPainter(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Nav(dark: true),
              Wide(pad: 12, child: child),
              const SizedBox(height: 72),
              const Footer(),
            ]),
          ),
        ),
      );
}