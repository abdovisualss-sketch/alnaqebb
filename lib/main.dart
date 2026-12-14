import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth.dart';
import 'core.dart';
import 'home.dart';
import 'lesson.dart';
import 'profile.dart';

const String kSupabaseUrl = 'https://ajudzmdlsbomdtjjxzkj.supabase.co';
const String kSupabasePublishableKey =
    'sb_publishable_xHcEVa_TyG0SbTKY0DoVjQ_7DbSyn_S';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: kSupabaseUrl,
    anonKey: kSupabasePublishableKey,
  );

  runApp(const NaqebApp());
}

final supabase = Supabase.instance.client;

final _router = GoRouter(
  refreshListenable: app,
  redirect: (context, state) {
    final p = state.matchedLocation;
    if (!app.loggedIn && (p == '/profile' || p == '/achievements')) return '/auth';
    return null;
  },
  routes: [
    _page('/', const HomePage()),
    _page('/auth', const AuthPage()),
    _page('/lesson', const LessonPage()),
    _page('/profile', const ProfilePage()),
    _page('/achievements', const AchievementsPage()),
  ],
);

GoRoute _page(String path, Widget w) => GoRoute(
      path: path,
      pageBuilder: (c, s) => CustomTransitionPage<void>(
        key: s.pageKey,
        child: w,
        transitionDuration: const Duration(milliseconds: 500),
        transitionsBuilder: (c, a, sa, child) {
          final t = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: t,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, .02), end: Offset.zero).animate(t),
              child: child,
            ),
          );
        },
      ),
    );

class NaqebApp extends StatelessWidget {
  const NaqebApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'منصة النقيب',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'ThmanyahSans',
          colorScheme: ColorScheme.fromSeed(seedColor: C.amber),
          scaffoldBackgroundColor: C.cream,
        ),
        routerConfig: _router,
        builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      );
}