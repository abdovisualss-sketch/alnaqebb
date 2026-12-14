import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core.dart';
import 'scene.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool signup = true;
  bool _codeSent = false;
  bool _loading = false;
  bool _obscurePass = true;
  String? _errorMsg;

  final _k = GlobalKey<FormState>();
  String name = '',
      grade = 'الثالث الإعدادي',
      phone = '',
      governorate = 'القاهرة',
      address = '',
      email = '',
      password = '',
      code = '';

  SupabaseClient get _sb => Supabase.instance.client;

  InputDecoration _dec(String l, IconData i, {Widget? suffix, String? hint}) {
    OutlineInputBorder b(Color c, [double w = 1]) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c, width: w));
    return InputDecoration(
      labelText: l,
      hintText: hint,
      hintStyle: sans(14, c: C.muted.withAlpha(160)),
      labelStyle: sans(15, c: C.muted),
      prefixIcon: Icon(i, color: C.brown),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      border: b(C.line),
      enabledBorder: b(C.line),
      focusedBorder: b(C.amber, 2),
    );
  }

  Widget _f(
    String label,
    IconData ic, {
    String? hint,
    bool obscure = false,
    bool ltr = false,
    bool enabled = true,
    int maxLines = 1,
    TextInputType? keyboardType,
    bool isPassword = false,
    ValueChanged<String>? on,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        enabled: enabled,
        obscureText: obscure,
        maxLines: maxLines,
        textDirection: ltr ? TextDirection.ltr : null,
        keyboardType: keyboardType,
        onChanged: on,
        validator: validator ?? ((v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null),
        style: sans(16, w: FontWeight.w700),
        decoration: _dec(
          label,
          ic,
          hint: hint,
          suffix: isPassword
              ? IconButton(
                  icon: Icon(_obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: C.muted),
                  onPressed: () => setState(() => _obscurePass = !_obscurePass),
                )
              : null,
        ),
      );

  Future<void> _sendCode() async {
    if (_loading) return;
    if (!_k.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    final cleanName = name.trim().isNotEmpty ? name.trim() : 'طالبنا';
    final cleanPhone = phone.trim();
    final cleanAddress = address.trim();
    final cleanEmail = email.trim().toLowerCase();

    final userMeta = {
      'name': cleanName,
      'grade': grade,
      'phone': cleanPhone,
      'governorate': governorate,
      'address': cleanAddress,
    };

    try {
      if (signup) {
        final res = await _sb.auth.signUp(
          email: cleanEmail,
          password: password,
          data: userMeta,
        );

        // لو تأكيد البريد غير مفعل في Supabase، يدخل مباشرة
        if (res.session != null) {
          app.login(cleanName, grade, cleanPhone, governorate, cleanAddress);
          await app.loadProfile();
          if (!mounted) return;
          context.go('/profile');
          return;
        }
      } else {
        try {
          await _sb.auth.signInWithPassword(email: cleanEmail, password: password);
          await app.loadProfile();
          app.login(app.name ?? cleanName);
          if (!mounted) return;
          context.go('/profile');
          return;
        } on AuthException catch (e) {
          if (!e.message.toLowerCase().contains('email not confirmed')) {
            rethrow;
          }
        }
      }

      // إرسال رمز تأكيد إلى البريد الإلكتروني
      await _sb.auth.signInWithOtp(
        email: cleanEmail,
        shouldCreateUser: signup,
        data: signup ? userMeta : null,
      );

      if (!mounted) return;
      setState(() {
        _codeSent = true;
        _errorMsg = null;
      });
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        final msg = e.message.toLowerCase();
        if (msg.contains('invalid login credentials')) {
          _errorMsg = 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
        } else if (msg.contains('already registered') || msg.contains('user already exists')) {
          _errorMsg = 'هذا البريد مسجل مسبقاً، جرّب تسجيل الدخول.';
        } else {
          _errorMsg = e.message;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMsg = 'تعذر الاتصال بالخادم، تأكد من الإنترنت أو إعدادات Supabase.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verifyCode() async {
    if (_loading) return;
    if (!_k.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    final cleanName = name.trim().isNotEmpty ? name.trim() : 'طالبنا';
    final cleanPhone = phone.trim();
    final cleanAddress = address.trim();
    final cleanEmail = email.trim().toLowerCase();

    try {
      await _sb.auth.verifyOTP(
        email: cleanEmail,
        token: code.trim(),
        type: signup ? OtpType.signup : OtpType.email,
      );

      if (signup) {
        app.login(cleanName, grade, cleanPhone, governorate, cleanAddress);
      } else {
        app.login(app.name ?? cleanName);
      }
      await app.loadProfile();

      if (!mounted) return;
      context.go('/profile');
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        final msg = e.message.toLowerCase();
        if (msg.contains('invalid') || msg.contains('expired') || msg.contains('token')) {
          _errorMsg = 'رمز التأكيد غير صحيح أو منتهي الصلاحية.';
        } else {
          _errorMsg = e.message;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMsg = 'حدث خطأ أثناء تأكيد الرمز.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _form() => Form(
        key: _k,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Reveal(child: Text(signup ? 'إنشاء حساب جديد' : 'أهلًا بعودتك', style: disp(36))),
          const SizedBox(height: 8),
          Reveal(
            delay: 80,
            child: Text(
              _codeSent
                  ? 'أدخل رمز التأكيد الذي وصل إلى بريدك الإلكتروني.'
                  : (signup ? 'سجّل بياناتك وسنرسل رمز تأكيد إلى بريدك.' : 'سجّل دخولك ببريدك الإلكتروني وكلمة المرور.'),
              style: sans(17, c: C.muted),
            ),
          ),
          const SizedBox(height: 26),
          _Seg(signup, (v) => setState(() {
                signup = v;
                _codeSent = false;
                code = '';
                _errorMsg = null;
              })),
          const SizedBox(height: 22),
          AnimatedSize(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: signup && !_codeSent
                ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    _f('الاسم بالكامل', Icons.person_outline, on: (v) => name = v),
                    const SizedBox(height: 14),
                    _f(
                      'رقم تليفون الطالب',
                      Icons.phone_android_outlined,
                      hint: '01xxxxxxxxx',
                      ltr: true,
                      keyboardType: TextInputType.phone,
                      on: (v) => phone = v,
                      validator: (v) {
                        final val = (v ?? '').trim();
                        if (val.isEmpty) return 'مطلوب';
                        if (!RegExp(r'^01[0125][0-9]{8}$').hasMatch(val)) {
                          return 'أدخل رقم موبايل صحيح مكون من ١١ رقم';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: grade,
                      isExpanded: true,
                      items: [
                        for (final g in grades)
                          DropdownMenuItem(value: g, child: Text(g, style: sans(15, w: FontWeight.w700)))
                      ],
                      onChanged: (v) => setState(() => grade = v!),
                      decoration: _dec('المرحلة / الصف الدراسي', Icons.school_outlined),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: governorate,
                      isExpanded: true,
                      items: [
                        for (final gov in governorates)
                          DropdownMenuItem(value: gov, child: Text(gov, style: sans(15, w: FontWeight.w700)))
                      ],
                      onChanged: (v) => setState(() => governorate = v!),
                      decoration: _dec('المحافظة', Icons.map_outlined),
                    ),
                    const SizedBox(height: 14),
                    _f(
                      'مكان الطالب التفصيلي (المركز / المدينة / الشارع)',
                      Icons.location_on_outlined,
                      hint: 'مثال: مدينة نصر أو مركز ببا',
                      on: (v) => address = v,
                      validator: (v) {
                        if (v == null || v.trim().length < 2) {
                          return 'اكتب مكانك بشكل مختصر';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                  ])
                : const SizedBox(width: double.infinity),
          ),
          _f(
            'البريد الإلكتروني (Gmail)',
            Icons.email_outlined,
            ltr: true,
            enabled: !_codeSent,
            keyboardType: TextInputType.emailAddress,
            on: (v) => email = v,
            validator: (v) {
              final val = (v ?? '').trim();
              if (val.isEmpty) return 'مطلوب';
              if (!val.contains('@') || !val.contains('.')) return 'أدخل بريدًا إلكترونيًا صحيحًا';
              return null;
            },
          ),
          if (!_codeSent) ...[
            const SizedBox(height: 14),
            _f(
              'كلمة المرور',
              Icons.lock_outline,
              obscure: _obscurePass,
              isPassword: true,
              on: (v) => password = v,
              validator: (v) {
                if (v == null || v.length < 6) return 'كلمة المرور ٦ أحرف أو أرقام على الأقل';
                return null;
              },
            ),
          ],
          if (_codeSent) ...[
            const SizedBox(height: 14),
            _f(
              'رمز التأكيد',
              Icons.mark_email_read_outlined,
              ltr: true,
              keyboardType: TextInputType.number,
              on: (v) => code = v,
              validator: (v) {
                if ((v ?? '').trim().length < 4) return 'أدخل رمز التأكيد المرسل لبريدك';
                return null;
              },
            ),
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: _loading
                    ? null
                    : () => setState(() {
                          _codeSent = false;
                          code = '';
                          _errorMsg = null;
                        }),
                child: Text('تغيير البريد الإلكتروني', style: sans(14, w: FontWeight.w700, c: C.brown)),
              ),
            ),
          ],
          if (_errorMsg != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: C.red.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: C.red.withAlpha(90)),
              ),
              child: Text(_errorMsg!, style: sans(14, w: FontWeight.w700, c: C.red)),
            ),
          ],
          const SizedBox(height: 26),
          Btn(
            _loading ? 'جاري التنفيذ...' : (_codeSent ? 'تأكيد الرمز والدخول' : 'إرسال رمز التأكيد'),
            _codeSent ? _verifyCode : _sendCode,
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final n = narrow(context);
    final top = Row(children: [
      Lift(dy: -2, onTap: () => context.go('/'), builder: (_) => Image.asset('assets/images/logo_dark.png', height: 52)),
      const Spacer(),
      Lift(dy: -2, onTap: () => context.go('/'), builder: (h) => AText('الرجوع للرئيسية', sans(15, w: FontWeight.w700, c: h ? C.brown : C.muted))),
    ]);
    final side = SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(n ? 24 : 40),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [top, const SizedBox(height: 36), _form()]),
          ),
        ),
      ),
    );
    return Scaffold(
      backgroundColor: C.cream,
      body: n ? side : Row(children: [Expanded(flex: 5, child: side), const Expanded(flex: 4, child: _Brand())]),
    );
  }
}

class _Seg extends StatelessWidget {
  final bool signup;
  final ValueChanged<bool> on;
  const _Seg(this.signup, this.on);
  Widget _t(String l, bool v) => Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => on(v),
          child: SizedBox(height: 46, child: Center(child: AText(l, sans(15, w: FontWeight.w700, c: signup == v ? Colors.white : C.ink)))),
        ),
      );
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(color: C.line, borderRadius: BorderRadius.circular(40)),
        child: Stack(children: [
          AnimatedAlign(
            alignment: signup ? Alignment.centerRight : Alignment.centerLeft,
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: .5,
              child: Container(height: 46, decoration: BoxDecoration(color: C.ink, borderRadius: BorderRadius.circular(40))),
            ),
          ),
          Row(children: [_t('حساب جديد', true), _t('تسجيل الدخول', false)]),
        ]),
      );
}

class _Threads extends CustomPainter {
  const _Threads();
  @override
  void paint(Canvas c, Size s) {
    final pts = [Offset(0, s.height * .2), Offset(s.width * .65, s.height * .36), Offset(s.width * .25, s.height * .52), Offset(s.width, s.height * .12)];
    final p = Paint()
      ..strokeWidth = 2
      ..color = thread;
    for (var i = 0; i < pts.length - 1; i++) {
      c.drawLine(pts[i], pts[i + 1], p);
      c.drawCircle(pts[i + 1], 6, p);
    }
  }

  @override
  bool shouldRepaint(_Threads old) => false;
}

class _Brand extends StatelessWidget {
  const _Brand();
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.all(16),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: C.ink, borderRadius: BorderRadius.circular(36)),
        child: Stack(fit: StackFit.expand, children: [
          Image.asset('assets/images/teacher.jpg', fit: BoxFit.cover, opacity: const AlwaysStoppedAnimation(.3)),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [C.ink.withAlpha(120), C.ink]),
            ),
          ),
          const CustomPaint(painter: _Threads()),
          const FlyingPapers(),
          Padding(
            padding: const EdgeInsets.all(48),
            child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Image.asset('assets/images/logo_light.png', height: 90),
              const SizedBox(height: 24),
              Text('رحلتك مع العربية تبدأ من هنا', style: disp(36, w: FontWeight.w900, c: Colors.white)),
              const SizedBox(height: 14),
              Text('دروس مرتبة، اختبار بعد كل درس، وشارات تحفّزك تكمّل.', style: sans(18, c: Colors.white70, h: 1.8)),
            ]),
          ),
        ]),
      );
}