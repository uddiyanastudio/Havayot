import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'custom_dialog.dart';
import 'data.dart';
import 'painters.dart';
import 'platform.dart';
import 'screens.dart';
import 'streak.dart';
import 'streak_screen.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: C.bg,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  runApp(const BeingsApp());
}

class BeingsApp extends StatelessWidget {
  const BeingsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ההוויות שלי להיום',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: C.bg,
        colorScheme: ColorScheme.fromSeed(seedColor: C.orange, surface: C.bg),
        fontFamily: 'Heebo',
      ),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const AppRoot(),
    );
  }
}

enum AppScreen { intro, select, result, streak }

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> with WidgetsBindingObserver {
  SharedPreferences? _prefs;
  bool _female = true;
  Set<int> _saved = {}; // today's confirmed selection
  Set<int> _draft = {}; // selection being edited
  List<String> _customsSaved = []; // today's confirmed free-text beings
  List<String> _customsDraft = []; // free-text beings while editing
  Set<String> _used = {}; // ISO dates on which the user confirmed their beings
  AppScreen _screen = AppScreen.intro;
  bool _ready = false;
  bool _busy = false;
  Timer? _timer;

  /// The "day" rolls over at 05:00, not at midnight.
  static String _dayKey(DateTime t) {
    final d = t.subtract(const Duration(hours: 5));
    return '${d.year}-${d.month}-${d.day}';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _resetIfNewDay();
      _scheduleReset();
    }
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    _prefs = p;
    _female = p.getBool('female') ?? true;
    _used = (p.getStringList('used') ?? const <String>[]).toSet();
    final day = p.getString('day');
    final ids = (p.getStringList('ids') ?? const <String>[])
        .map(int.tryParse)
        .whereType<int>()
        .where(validBeingIds.contains)
        .toSet();
    final customs = <String>[
      for (final s in p.getStringList('customs') ?? const <String>[])
        if (cleanCustom(s) != null) cleanCustom(s)!,
    ].take(math.max(0, maxBeings - ids.length)).toList();
    if (day == _dayKey(DateTime.now()) && (ids.isNotEmpty || customs.isNotEmpty)) {
      _saved = ids;
      _customsSaved = customs;
      _screen = AppScreen.result;
    } else {
      await p.remove('day');
      await p.remove('ids');
      await p.remove('customs');
    }
    setState(() => _ready = true);
    _scheduleReset();
  }

  void _resetIfNewDay() {
    final p = _prefs;
    if (p == null) return;
    final day = p.getString('day');
    if (day != null && day != _dayKey(DateTime.now())) {
      p.remove('day');
      p.remove('ids');
      p.remove('customs');
      setState(() {
        _saved = {};
        _draft = {};
        _customsSaved = [];
        _customsDraft = [];
        _screen = AppScreen.intro;
      });
    }
  }

  void _scheduleReset() {
    _timer?.cancel();
    final now = DateTime.now();
    var next = DateTime(now.year, now.month, now.day, 5);
    if (!next.isAfter(now)) next = DateTime(now.year, now.month, now.day + 1, 5);
    _timer = Timer(next.difference(now) + const Duration(seconds: 2), () {
      _resetIfNewDay();
      _scheduleReset();
    });
  }

  bool get _hasSaved => _saved.isNotEmpty || _customsSaved.isNotEmpty;

  /// Today's words in grid order, with the free-text being last.
  List<String> get _words => [
        for (final b in beings)
          if (_saved.contains(b.id)) b.text(_female),
        ..._customsSaved,
      ];

  void _setGender(bool female) {
    setState(() => _female = female);
    _prefs?.setBool('female', female);
  }

  int get _draftCount => _draft.length + _customsDraft.length;

  void _toggle(int id) {
    setState(() {
      if (_draft.contains(id)) {
        _draft = {..._draft}..remove(id);
      } else if (_draftCount < maxBeings) {
        _draft = {..._draft, id};
      }
    });
  }

  /// Adds a free-text being ([index] == null) or edits/removes an existing one.
  Future<void> _editCustom(int? index) async {
    if (index == null && _draftCount >= maxBeings) return;
    final r = await showCustomBeingDialog(
      context,
      initial: index == null ? null : _customsDraft[index],
    );
    if (r == null || !mounted) return;
    setState(() {
      final list = [..._customsDraft];
      if (r.remove) {
        if (index != null) list.removeAt(index);
      } else if (r.text != null) {
        if (index != null) {
          list[index] = r.text!;
        } else if (!list.contains(r.text)) {
          list.add(r.text!);
        }
      }
      _customsDraft = list;
    });
  }

  Future<void> _confirm() async {
    if (_draftCount == 0) return;
    final p = _prefs;
    final today = isoOf(dayOf(DateTime.now()));
    final firstTimeToday = !_used.contains(today);
    setState(() {
      _saved = {..._draft};
      _customsSaved = [..._customsDraft];
      if (firstTimeToday) _used = {..._used, today};
      // The streak celebration is shown once per day, right after choosing.
      _screen = firstTimeToday ? AppScreen.streak : AppScreen.result;
    });
    await p?.setString('day', _dayKey(DateTime.now()));
    await p?.setStringList('ids', (_saved.toList()..sort()).map((e) => '$e').toList());
    if (_customsSaved.isNotEmpty) {
      await p?.setStringList('customs', _customsSaved);
    } else {
      await p?.remove('customs');
    }
    await p?.setStringList('used', _used.toList()..sort());
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg, style: ts(16, color: Colors.white)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: C.chipSelected,
      ));
  }

  Future<void> _saveWallpaper() async {
    setState(() => _busy = true);
    try {
      final view = View.of(context);
      var w = view.physicalSize.width;
      var h = view.physicalSize.height;
      if (w > h) {
        // Desktop browser or landscape: use a typical phone shape.
        w = 1080;
        h = 2340;
      }
      final k = math.min(1.0, 1440 / w);
      w *= k;
      h *= k;
      final png = await renderPng(_words, card: false, width: w.round(), height: h.round());
      final ok = await saveAsWallpaper(png);
      if (kIsWeb) {
        _toast(ok
            ? 'התמונה נשמרה. פתחו אותה בגלריה והגדירו אותה כרקע'
            : 'לא הצלחנו לשמור את התמונה');
      } else {
        _toast(ok ? 'הרקע עודכן בהצלחה' : 'לא הצלחנו לעדכן את הרקע');
      }
    } catch (_) {
      _toast('לא הצלחנו לעדכן את הרקע');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      final png = await renderPng(_words, card: true, width: 1080, height: 1920);
      await shareImage(png);
    } catch (_) {
      _toast('השיתוף לא הצליח');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _back() {
    // Only reached from the selection screen.
    setState(() => _screen = _hasSaved ? AppScreen.result : AppScreen.intro);
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const Scaffold(backgroundColor: C.bg);
    final Widget body;
    switch (_screen) {
      case AppScreen.intro:
        body = IntroScreen(
          key: const ValueKey('intro'),
          onStart: () => setState(() {
            _draft = {};
            _customsDraft = [];
            _screen = AppScreen.select;
          }),
        );
      case AppScreen.select:
        body = SelectScreen(
          key: const ValueKey('select'),
          female: _female,
          selected: _draft,
          customs: _customsDraft,
          onGender: _setGender,
          onToggle: _toggle,
          onAddCustom: () => _editCustom(null),
          onEditCustom: _editCustom,
          onConfirm: _confirm,
        );
      case AppScreen.result:
        body = ResultScreen(
          key: const ValueKey('result'),
          words: _words,
          busy: _busy,
          onEdit: () => setState(() {
            _draft = {..._saved};
            _customsDraft = [..._customsSaved];
            _screen = AppScreen.select;
          }),
          onWallpaper: _saveWallpaper,
          onShare: _share,
          streak: streakOf(_used, DateTime.now()),
          onStreak: () => setState(() => _screen = AppScreen.streak),
        );
      case AppScreen.streak:
        final now = DateTime.now();
        body = StreakScreen(
          key: const ValueKey('streak'),
          streak: math.max(1, streakOf(_used, now)),
          totalDays: _used.length,
          week: weekUsage(_used, now),
          todayIndex: todayWeekIndex(now),
          onContinue: () => setState(
              () => _screen = _hasSaved ? AppScreen.result : AppScreen.intro),
        );
    }
    return PopScope(
      canPop: _screen == AppScreen.intro || _screen == AppScreen.result,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_screen == AppScreen.streak) {
          setState(() => _screen = _hasSaved ? AppScreen.result : AppScreen.intro);
        } else {
          _back();
        }
      },
      child: body,
    );
  }
}
