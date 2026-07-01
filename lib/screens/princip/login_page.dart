// lib/screens/princip/login_page.dart
// Design: Dark Terminal / Cockpit Style — RESPONSIVE ✓
// Compatible: Mobile (small/medium/large) + Tablet + Desktop

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dashboard_screen.dart';
import 'package:drm_ai/screens/avant/forgot_password_page.dart';
import 'package:drm_ai/screens/avant/sign_up_page.dart';

// ─── COLORS ──────────────────────────────────────────────
class AppColors {
  static const black    = Color(0xFF02040A);
  static const panel    = Color(0xFF0C1220);
  static const border   = Color(0xFF1A2540);
  static const border2  = Color(0xFF243050);
  static const cyan     = Color(0xFF00E5FF);
  static const cyanDim  = Color(0x2600E5FF);
  static const green    = Color(0xFF00FF88);
  static const amber    = Color(0xFFFFB800);
  static const textMain = Color(0xFFC8D8F0);
  static const muted    = Color(0xFF4A5F80);
  static const white    = Color(0xFFEDF2FF);
  static const red      = Color(0xFFFF5F57);
}

// ─── RESPONSIVE BREAKPOINTS ───────────────────────────────
class _Screen {
  final double width;
  const _Screen(this.width);

  bool get isSmall  => width < 360;
  bool get isMobile => width < 600;
  bool get isTablet => width >= 600 && width < 900;
  bool get isDesktop => width >= 900;

  // Card width — adapts to screen
  double get cardWidth {
    if (isSmall)   return width - 16;    // 8px margin each side
    if (isMobile)  return width - 32;    // 16px margin each side
    if (isTablet)  return 460;
    return 460;
  }

  // Horizontal margin on card
  double get cardHPadding {
    if (isSmall)   return 16;
    if (isMobile)  return 24;
    return 40;
  }

  // Font scale factor
  double get scale {
    if (isSmall)   return 0.80;
    if (isMobile)  return 0.90;
    return 1.0;
  }

  // Logo icon size
  double get logoSize  => isSmall ? 38 : 48;
  double get logoIcon  => isSmall ? 17 : 22;
  double get titleSize => isSmall ? 20 : 26;
  double get btnHeight => isSmall ? 46 : 52;

  // Show HUD corners only on larger screens
  bool get showHud       => !isMobile;
  bool get showSideDeco  => !isMobile;
  bool get showRightText => !isMobile;
}

// ─── LOGIN PAGE ───────────────────────────────────────────
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {

  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool   _isLoading = false;
  String _btnText   = 'INITIALISER SESSION';
  Color  _btnColor  = AppColors.cyan;

  final String _terminalText = 'login --secure --force';
  String _typedText  = '';
  bool   _showCursor = true;
  Timer? _typingTimer;
  Timer? _cursorTimer;
  Timer? _clockTimer;
  String _clockStr = '00:00:00';

  late AnimationController _scanController;
  late Animation<double>   _scanAnim;

  @override
  void initState() {
    super.initState();
    _startTyping();
    _startClock();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _scanAnim = Tween<double>(begin: -0.01, end: 1.01).animate(
      CurvedAnimation(parent: _scanController, curve: Curves.linear),
    );
  }

  void _startTyping() {
    int i = 0;
    _typingTimer = Timer.periodic(const Duration(milliseconds: 60), (t) {
      if (i < _terminalText.length) {
        if (mounted) setState(() => _typedText += _terminalText[i++]);
      } else {
        t.cancel();
        if (mounted) setState(() => _showCursor = false);
      }
    });
    _cursorTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (mounted && _showCursor) setState(() {});
    });
  }

  void _startClock() {
    _updateClock();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) => _updateClock());
  }

  void _updateClock() {
    final now = DateTime.now();
    if (mounted) {
      setState(() {
        _clockStr =
        '${now.hour.toString().padLeft(2, '0')}:'
            '${now.minute.toString().padLeft(2, '0')}:'
            '${now.second.toString().padLeft(2, '0')}';
      });
    }
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _cursorTimer?.cancel();
    _clockTimer?.cancel();
    _scanController.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_emailCtrl.text.trim().isEmpty || _passwordCtrl.text.trim().isEmpty) {
      _showSnack('⚠️ Veuillez remplir tous les champs.');
      return;
    }

    setState(() {
      _isLoading = true;
      _btnColor  = AppColors.amber;
      _btnText   = 'VÉRIFICATION...';
    });

    try {
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text.trim(),
      );

      if (userCredential.user != null) {
        if (!mounted) return;
        setState(() {
          _btnColor = AppColors.green;
          _btnText = 'ACCÈS AUTORISÉ ✓';
        });
        await Future.delayed(const Duration(milliseconds: 200));
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String msg = 'Erreur de connexion.';
      if (e.code == 'user-not-found') msg = 'Aucun utilisateur trouvé.';
      if (e.code == 'wrong-password') msg = 'Mot de passe incorrect.';
      if (e.code == 'invalid-email')  msg = 'Email invalide.';
      _showSnack('⚠️ $msg');
      setState(() {
        _isLoading = false;
        _btnText   = 'INITIALISER SESSION';
        _btnColor  = AppColors.cyan;
      });
    } catch (e) {
      if (!mounted) return;
      _showSnack('⚠️ Erreur inattendue.');
      setState(() {
        _isLoading = false;
        _btnText   = 'INITIALISER SESSION';
        _btnColor  = AppColors.cyan;
      });
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: AppColors.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: AppColors.border2),
      ),
      content: Text(msg, style: const TextStyle(
          fontFamily: 'monospace', color: AppColors.textMain, fontSize: 12)),
    ));
  }

  // ── BUILD ─────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    // 🔑 LayoutBuilder + MediaQuery للتكيف مع الشاشة
    return Scaffold(
      backgroundColor: AppColors.black,
      // resizeToAvoidBottomInset باش الكيبورد ما يتكسرش الواجهة
      resizeToAvoidBottomInset: true,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final sc = _Screen(constraints.maxWidth);
          return Stack(children: [
            _buildBackground(),
            _buildDotMatrix(),
            _buildScanLine(),
            if (sc.showHud)      _buildHudCorners(),
            if (sc.showSideDeco) _buildSideDecoration(),
            if (sc.showRightText) _buildRightText(),
            // على موبايل: نضيف SafeArea باش ما يطغاش على notch
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  // على الموبايل نضيف padding إضافي باش ما يلصقش بالحواف
                  padding: EdgeInsets.symmetric(
                    vertical: sc.isMobile ? 12 : 20,
                    horizontal: sc.isMobile ? 0 : 16,
                  ),
                  child: _buildCard(sc),
                ),
              ),
            ),
          ]);
        },
      ),
    );
  }

  Widget _buildBackground() => Container(
    decoration: const BoxDecoration(
      gradient: RadialGradient(
        center: Alignment(0, -0.8), radius: 1.2,
        colors: [Color(0x0D00E5FF), AppColors.black],
      ),
    ),
  );

  Widget _buildDotMatrix() => Positioned.fill(
    child: IgnorePointer(child: CustomPaint(painter: _DotMatrixPainter())),
  );

  Widget _buildScanLine() => AnimatedBuilder(
    animation: _scanAnim,
    builder: (_, __) {
      final h = MediaQuery.of(context).size.height;
      return Positioned(
        top: _scanAnim.value * h, left: 0, right: 0,
        child: Container(height: 3, decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [
            Colors.transparent, Color(0x2600E5FF), Colors.transparent,
          ]),
        )),
      );
    },
  );

  // ── HUD ───────────────────────────────────────────────────
  Widget _buildHudCorners() => Stack(children: [
    Positioned(top: 20, left: 24, child: _hud([
      _hudLine(dot: AppColors.green, label: 'SYS_ONLINE'),
      const SizedBox(height: 4),
      _hudText('NODE_ID: DRM-07'),
    ])),
    Positioned(top: 20, right: 24, child: _hud([
      _hudLine(label: _clockStr, right: true),
      const SizedBox(height: 4),
      _hudText('v3.2.1 STABLE', right: true),
    ])),
    Positioned(bottom: 20, left: 24, child: _hud([
      _hudText('ENCRYPT: AES-256'),
      const SizedBox(height: 4),
      _hudLine(dot: AppColors.amber, label: 'AUTH_GATE ACTIVE'),
    ])),
    Positioned(bottom: 20, right: 24, child: _hud([
      _hudText('ALGIERS / DZ', right: true),
      const SizedBox(height: 4),
      _hudText('SESSION: NULL', right: true),
    ])),
  ]);

  Widget _hud(List<Widget> c) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: c);

  Widget _hudText(String t, {bool right = false}) => Text(t,
      textAlign: right ? TextAlign.right : TextAlign.left,
      style: const TextStyle(fontFamily: 'monospace', fontSize: 9,
          color: AppColors.muted, letterSpacing: 1.5));

  Widget _hudLine({Color? dot, required String label, bool right = false}) =>
      Row(mainAxisSize: MainAxisSize.min, children: right
          ? [_hudText(label, right: true),
        if (dot != null) ...[const SizedBox(width: 6), _dot(dot)]]
          : [if (dot != null) ...[_dot(dot), const SizedBox(width: 6)],
        _hudText(label)]);

  Widget _dot(Color c) => Container(
    width: 5, height: 5,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: c.withOpacity(0.6), blurRadius: 4)]),
  );

  Widget _buildSideDecoration() => Positioned(
    left: 20, top: 0, bottom: 0,
    child: Center(child: Opacity(opacity: 0.35, child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _vLine(),
        const SizedBox(height: 12),
        ...List.generate(3, (_) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 5, height: 5,
                decoration: const BoxDecoration(color: AppColors.cyan, shape: BoxShape.circle)),
            Container(width: 20, height: 1, color: AppColors.cyan),
          ]),
        )),
        const SizedBox(height: 12),
        _vLine(),
      ],
    ))),
  );

  Widget _vLine() => Container(
    width: 1, height: 80,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Colors.transparent, AppColors.cyan, Colors.transparent],
      ),
    ),
  );

  Widget _buildRightText() => Positioned(
    right: 20, top: 0, bottom: 0,
    child: Center(child: RotatedBox(
      quarterTurns: 1,
      child: Opacity(opacity: 0.2, child: const Text(
        'DATA RESOURCE MANAGER AI · SECURE ACCESS',
        style: TextStyle(fontFamily: 'monospace', fontSize: 9,
            color: AppColors.cyan, letterSpacing: 1.5),
      )),
    )),
  );

  // ── CARD — Responsive ────────────────────────────────────
  Widget _buildCard(_Screen sc) => Container(
    width: sc.cardWidth,
    // على الموبايل نحذف الـ margin الأفقية من هنا (موجودة في padding أعلاه)
    margin: sc.isMobile
        ? const EdgeInsets.symmetric(horizontal: 12)
        : const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
      boxShadow: [BoxShadow(
          color: Colors.black.withOpacity(sc.isMobile ? 0.3 : 0.5),
          blurRadius: 60, spreadRadius: 10)],
    ),
    child: Column(children: [
      _buildTopBar(sc),
      _buildCardBody(sc),
      _buildCardFooter(sc),
    ]),
  );

  Widget _buildTopBar(_Screen sc) => Container(
    padding: EdgeInsets.symmetric(
        horizontal: sc.isMobile ? 12 : 18,
        vertical: sc.isMobile ? 9 : 12),
    decoration: const BoxDecoration(
      color: AppColors.panel,
      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      border: Border(bottom: BorderSide(color: AppColors.border2)),
    ),
    child: Row(children: [
      _trafficDot(AppColors.red),
      const SizedBox(width: 7),
      _trafficDot(AppColors.amber),
      const SizedBox(width: 7),
      _trafficDot(const Color(0xFF28C840)),
      const Spacer(),
      // على الموبايل نقصر النص
      Text(
        sc.isMobile ? 'DRM-AI TERMINAL' : 'DRM-AI — SECURE TERMINAL',
        style: TextStyle(
            fontFamily: 'monospace',
            fontSize: sc.isMobile ? 8 : 10,
            color: AppColors.muted,
            letterSpacing: sc.isMobile ? 1.5 : 2),
      ),
      const Spacer(),
      Container(
        padding: EdgeInsets.symmetric(
            horizontal: sc.isMobile ? 6 : 8,
            vertical: sc.isMobile ? 2 : 3),
        decoration: BoxDecoration(
          color: AppColors.cyanDim,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0x3300E5FF)),
        ),
        child: Text('ENCRYPTED',
            style: TextStyle(
                fontFamily: 'monospace',
                fontSize: sc.isMobile ? 7 : 9,
                color: AppColors.cyan,
                letterSpacing: 1)),
      ),
    ]),
  );

  Widget _trafficDot(Color c) => Container(
    width: 10, height: 10,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
  );

  Widget _buildCardBody(_Screen sc) => Container(
    padding: EdgeInsets.fromLTRB(
      sc.cardHPadding,
      sc.isMobile ? 24 : 40,
      sc.cardHPadding,
      sc.isMobile ? 20 : 32,
    ),
    color: AppColors.panel,
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Logo
      Row(children: [
        Container(
          width: sc.logoSize, height: sc.logoSize,
          decoration: BoxDecoration(
            color: AppColors.cyanDim,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0x4D00E5FF)),
            boxShadow: [BoxShadow(
                color: AppColors.cyan.withOpacity(0.15), blurRadius: 20)],
          ),
          child: Icon(Icons.storage_rounded, color: AppColors.cyan, size: sc.logoIcon),
        ),
        const SizedBox(width: 16),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('DRM-AI', style: TextStyle(
              fontSize: sc.titleSize,
              fontWeight: FontWeight.w800,
              color: AppColors.white,
              letterSpacing: -0.5)),
          const SizedBox(height: 4),
          Text('DATA RESOURCE MANAGER', style: TextStyle(
              fontFamily: 'monospace',
              fontSize: sc.isSmall ? 7 : 9,
              color: AppColors.cyan,
              letterSpacing: sc.isSmall ? 1.5 : 2.5)),
        ]),
      ]),
      SizedBox(height: sc.isMobile ? 22 : 36),

      // Terminal prompt — على الموبايل نخففه
      Container(
        padding: const EdgeInsets.only(bottom: 14),
        decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border))),
        child: sc.isSmall
        // شاشة صغيرة جداً: نعرض بطريقة مختصرة
            ? Row(children: [
          Text('\$ ', style: _mono(AppColors.muted)),
          Flexible(child: Text(_typedText, style: _mono(AppColors.textMain), overflow: TextOverflow.ellipsis)),
          if (_showCursor) Container(width: 6, height: 12, color: AppColors.cyan),
        ])
        // موبايل / تابلت / ديسكتوب
            : Wrap(children: [
          Text('admin',      style: _mono(AppColors.green)),
          Text('@',          style: _mono(AppColors.muted)),
          Text('drm-server', style: _mono(AppColors.cyan)),
          Text(':',          style: _mono(AppColors.muted)),
          Text('~/auth',     style: _mono(AppColors.amber)),
          Text('\$ ',        style: _mono(AppColors.muted)),
          Text(_typedText,   style: _mono(AppColors.textMain)),
          if (_showCursor) Container(width: 7, height: 13, color: AppColors.cyan),
        ]),
      ),
      SizedBox(height: sc.isMobile ? 16 : 22),

      // Fields
      _buildField(sc: sc, label: 'Identifiant', icon: '⌬',
          controller: _emailCtrl, hint: 'votre@email.com', obscure: false),
      SizedBox(height: sc.isMobile ? 12 : 16),
      _buildField(sc: sc, label: "Clé d'accès", icon: '◈',
          controller: _passwordCtrl, hint: '••••••••••••', obscure: true),
      SizedBox(height: sc.isMobile ? 18 : 26),

      // Button
      SizedBox(
        width: double.infinity,
        height: sc.btnHeight,
        child: OutlinedButton(
          onPressed: _isLoading ? null : _login,
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: _btnColor),
            backgroundColor: _btnColor.withOpacity(0.05),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: Text(_btnText, style: TextStyle(
            fontFamily: 'monospace',
            fontSize: sc.isSmall ? 10 : 12,
            fontWeight: FontWeight.w700,
            color: _btnColor,
            letterSpacing: sc.isSmall ? 2 : 3,
          )),
        ),
      ),
    ]),
  );

  TextStyle _mono(Color c) =>
      TextStyle(fontFamily: 'monospace', fontSize: 11, color: c);

  Widget _buildField({
    required _Screen sc,
    required String label,
    required String icon,
    required TextEditingController controller,
    required String hint,
    required bool obscure,
  }) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      const Text('▸ ', style: TextStyle(color: AppColors.cyan, fontSize: 10)),
      Text(label, style: const TextStyle(fontFamily: 'monospace',
          fontSize: 9, color: AppColors.muted, letterSpacing: 2)),
    ]),
    const SizedBox(height: 8),
    TextField(
      controller: controller,
      obscureText: obscure,
      // على الموبايل نجعل الكيبورد يظهر بشكل صحيح
      keyboardType: obscure ? TextInputType.visiblePassword : TextInputType.emailAddress,
      textInputAction: obscure ? TextInputAction.done : TextInputAction.next,
      style: TextStyle(
          fontFamily: 'monospace',
          fontSize: sc.isMobile ? 13 : 13,
          color: AppColors.white,
          letterSpacing: 0.5),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12, color: AppColors.muted),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 15, right: 8),
          child: Text(icon, style: const TextStyle(
              color: AppColors.muted, fontSize: 15)),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 44),
        filled: true,
        fillColor: const Color(0xCC02040A),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: const BorderSide(color: AppColors.border2)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: const BorderSide(color: AppColors.border2)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: const BorderSide(color: AppColors.cyan, width: 1.5)),
        contentPadding: EdgeInsets.symmetric(
            vertical: sc.isMobile ? 12 : 14,
            horizontal: 16),
      ),
    ),
  ]);

  // ── FOOTER — Responsive ───────────────────────────────────
  Widget _buildCardFooter(_Screen sc) => Container(
    padding: EdgeInsets.symmetric(
        horizontal: sc.cardHPadding,
        vertical: sc.isMobile ? 12 : 16),
    decoration: const BoxDecoration(
      color: Color(0xF2080D18),
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
      border: Border(top: BorderSide(color: AppColors.border2)),
    ),
    child: Row(children: [
      GestureDetector(
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ForgotPasswordPage())),
        child: Text(
          sc.isSmall ? 'MOT DE PASSE ?' : 'MOT DE PASSE ?',
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: sc.isSmall ? 8 : 9,
            color: AppColors.muted,
            letterSpacing: 1.5,
            decoration: TextDecoration.underline,
            decorationColor: AppColors.muted,
          ),
        ),
      ),
      SizedBox(width: sc.isSmall ? 12 : 24),
      GestureDetector(
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const SignUpPage())),
        child: Text("S'ENREGISTRER", style: TextStyle(
          fontFamily: 'monospace',
          fontSize: sc.isSmall ? 8 : 9,
          color: AppColors.muted,
          letterSpacing: 1.5,
          decoration: TextDecoration.underline,
          decorationColor: AppColors.muted,
        )),
      ),
      const Spacer(),
      Container(width: 6, height: 6,
          decoration: BoxDecoration(
            color: AppColors.green, shape: BoxShape.circle,
            boxShadow: [BoxShadow(
                color: AppColors.green.withOpacity(0.7), blurRadius: 6)],
          )),
      const SizedBox(width: 6),
      Text('SECURE', style: TextStyle(
          fontFamily: 'monospace',
          fontSize: sc.isSmall ? 8 : 9,
          color: AppColors.green,
          letterSpacing: 1)),
    ]),
  );
}

// ── DOT MATRIX PAINTER ────────────────────────────────────
class _DotMatrixPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 28.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        final dx = (x - size.width  / 2) / (size.width  / 2);
        final dy = (y - size.height / 2) / (size.height / 2);
        final dist = dx * dx + dy * dy;
        if (dist < 1.2) {
          canvas.drawCircle(
            Offset(x, y), 1,
            Paint()..color = Color.fromRGBO(0, 229, 255, 0.12 * (1 - dist * 0.7)),
          );
        }
      }
    }
  }
  @override bool shouldRepaint(_) => false;
}