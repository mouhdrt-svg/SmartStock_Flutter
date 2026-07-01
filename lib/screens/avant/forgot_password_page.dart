// lib/screens/avant/forgot_password_page.dart
// Design: Dark Terminal / Cockpit Style — متناسق مع LoginPage

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class _C {
  static const black   = Color(0xFF02040A);
  static const panel   = Color(0xFF0C1220);
  static const border  = Color(0xFF1A2540);
  static const border2 = Color(0xFF243050);
  static const cyan    = Color(0xFF00E5FF);
  static const green   = Color(0xFF00FF88);
  static const amber   = Color(0xFFFFB800);
  static const muted   = Color(0xFF4A5F80);
  static const white   = Color(0xFFEDF2FF);
  static const text    = Color(0xFFC8D8F0);
  static const red     = Color(0xFFFF5F57);
}

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});
  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage>
    with TickerProviderStateMixin {

  final _emailCtrl = TextEditingController();
  bool   _isLoading = false;
  String _btnText   = 'ENVOYER LE LIEN';
  Color  _btnColor  = _C.amber;

  Timer? _clockTimer;
  String _clockStr = '00:00:00';

  late AnimationController _scanCtrl;
  late Animation<double>   _scanAnim;

  final String _termCmd = 'reset-password --email';
  String _typed      = '';
  bool   _showCursor = true;
  Timer? _typeTimer;
  Timer? _cursorTimer;

  @override
  void initState() {
    super.initState();
    _startClock();
    _startTyping();
    _scanCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 6))..repeat();
    _scanAnim = Tween<double>(begin: -0.01, end: 1.01).animate(
        CurvedAnimation(parent: _scanCtrl, curve: Curves.linear));
  }

  void _startClock() {
    _updateClock();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) => _updateClock());
  }

  void _updateClock() {
    final n = DateTime.now();
    setState(() {
      _clockStr = '${n.hour.toString().padLeft(2,'0')}:'
          '${n.minute.toString().padLeft(2,'0')}:'
          '${n.second.toString().padLeft(2,'0')}';
    });
  }

  void _startTyping() {
    int i = 0;
    _typeTimer = Timer.periodic(const Duration(milliseconds: 65), (t) {
      if (i < _termCmd.length) {
        setState(() => _typed += _termCmd[i++]);
      } else {
        t.cancel();
        setState(() => _showCursor = false);
      }
    });
    _cursorTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (mounted && _showCursor) setState(() {});
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _typeTimer?.cancel();
    _cursorTimer?.cancel();
    _scanCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    if (_emailCtrl.text.trim().isEmpty) {
      _showSnack('⚠️ Veuillez entrer votre email.');
      return;
    }
    setState(() {
      _isLoading = true;
      _btnColor  = _C.cyan;
      _btnText   = 'ENVOI EN COURS...';
    });
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: _emailCtrl.text.trim(),
      );
      if (!mounted) return;
      setState(() { _btnColor = _C.green; _btnText = 'LIEN ENVOYÉ ✓'; });
      await Future.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;
      _showSnack('✅ Vérifiez votre boîte mail.');
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String msg = 'Erreur lors de l\'envoi.';
      if (e.code == 'user-not-found') msg = 'Aucun compte avec cet email.';
      if (e.code == 'invalid-email')  msg = 'Email invalide.';
      _showSnack('⚠️ $msg');
      setState(() { _isLoading = false; _btnText = 'ENVOYER LE LIEN'; _btnColor = _C.amber; });
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: _C.panel,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: _C.border2)),
      content: Text(msg, style: const TextStyle(
          fontFamily: 'monospace', color: _C.text, fontSize: 12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.black,
      body: Stack(children: [
        // Background amber tint
        Container(decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.8), radius: 1.2,
            colors: [Color(0x0DFFB800), _C.black],
          ),
        )),
        // Dot matrix
        Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _DotPainter()))),
        // Scan line amber
        AnimatedBuilder(
          animation: _scanAnim,
          builder: (_, __) {
            final h = MediaQuery.of(context).size.height;
            return Positioned(
              top: _scanAnim.value * h, left: 0, right: 0,
              child: Container(height: 3, decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [
                  Colors.transparent, Color(0x20FFB800), Colors.transparent,
                ]),
              )),
            );
          },
        ),
        // HUD corners
        Positioned(top: 20, left: 24, child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 5, height: 5, decoration: BoxDecoration(
                color: _C.amber, shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: _C.amber.withOpacity(0.6), blurRadius: 4)])),
            const SizedBox(width: 6),
            const Text('RESET_MODE', style: TextStyle(fontFamily: 'monospace',
                fontSize: 9, color: _C.muted, letterSpacing: 1.5)),
          ]),
          const SizedBox(height: 4),
          const Text('MODULE: AUTH/RESET', style: TextStyle(fontFamily: 'monospace',
              fontSize: 9, color: _C.muted, letterSpacing: 1.5)),
        ],
        )),
        Positioned(top: 20, right: 24, child: Column(
          crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(_clockStr, style: const TextStyle(fontFamily: 'monospace',
              fontSize: 9, color: _C.muted, letterSpacing: 1.5)),
          const SizedBox(height: 4),
          const Text('v3.2.1 STABLE', style: TextStyle(fontFamily: 'monospace',
              fontSize: 9, color: _C.muted, letterSpacing: 1.5)),
        ],
        )),
        Positioned(bottom: 20, left: 24,
            child: const Text('ENCRYPT: AES-256', style: TextStyle(fontFamily: 'monospace',
                fontSize: 9, color: _C.muted, letterSpacing: 1.5))),
        Positioned(bottom: 20, right: 24,
            child: const Text('ALGIERS / DZ', style: TextStyle(fontFamily: 'monospace',
                fontSize: 9, color: _C.muted, letterSpacing: 1.5))),
        // Side deco (amber)
        Positioned(left: 20, top: 0, bottom: 0,
            child: Center(child: Opacity(opacity: 0.35, child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _vLine(),
                const SizedBox(height: 12),
                ...List.generate(3, (_) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(width: 5, height: 5,
                        decoration: const BoxDecoration(color: _C.amber, shape: BoxShape.circle)),
                    Container(width: 20, height: 1, color: _C.amber),
                  ]),
                )),
                const SizedBox(height: 12),
                _vLine(),
              ],
            )))),
        // Right text
        Positioned(right: 20, top: 0, bottom: 0,
            child: Center(child: RotatedBox(quarterTurns: 1,
              child: Opacity(opacity: 0.2, child: const Text(
                'DATA RESOURCE MANAGER AI · PASSWORD RESET',
                style: TextStyle(fontFamily: 'monospace', fontSize: 9,
                    color: _C.amber, letterSpacing: 1.5),
              )),
            ))),
        // Card
        Center(child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: _buildCard(),
        )),
      ]),
    );
  }

  Widget _vLine() => Container(
    width: 1, height: 80,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Colors.transparent, _C.amber, Colors.transparent],
      ),
    ),
  );

  Widget _buildCard() => Container(
    width: 460,
    margin: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: _C.border),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5),
          blurRadius: 60, spreadRadius: 10)],
    ),
    child: Column(children: [
      // ── TOP BAR ──
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: const BoxDecoration(
          color: _C.panel,
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
          border: Border(bottom: BorderSide(color: _C.border2)),
        ),
        child: Row(children: [
          _tDot(_C.red), const SizedBox(width: 7),
          _tDot(_C.amber), const SizedBox(width: 7),
          _tDot(const Color(0xFF28C840)),
          const Spacer(),
          const Text('DRM-AI — PASSWORD RESET', style: TextStyle(
              fontFamily: 'monospace', fontSize: 10, color: _C.muted, letterSpacing: 2)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0x26FFB800),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0x33FFB800)),
            ),
            child: const Text('SECURE RESET', style: TextStyle(
                fontFamily: 'monospace', fontSize: 9, color: _C.amber, letterSpacing: 1)),
          ),
        ]),
      ),

      // ── BODY ──
      Container(
        padding: const EdgeInsets.fromLTRB(40, 40, 40, 32),
        color: _C.panel,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Icon + title
          Row(children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: const Color(0x26FFB800),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0x4DFFB800)),
                boxShadow: [BoxShadow(color: _C.amber.withOpacity(0.15), blurRadius: 20)],
              ),
              child: const Icon(Icons.lock_reset_rounded, color: _C.amber, size: 22),
            ),
            const SizedBox(width: 16),
            const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('MOT DE PASSE', style: TextStyle(fontSize: 22,
                  fontWeight: FontWeight.w800, color: _C.white, letterSpacing: -0.5)),
              SizedBox(height: 4),
              Text('RÉINITIALISATION', style: TextStyle(
                  fontFamily: 'monospace', fontSize: 9,
                  color: _C.amber, letterSpacing: 2.5)),
            ]),
          ]),
          const SizedBox(height: 28),

          // Terminal prompt
          Container(
            padding: const EdgeInsets.only(bottom: 16),
            decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: _C.border))),
            child: Row(children: [
              Text('admin',       style: _m(_C.green)),
              Text('@',           style: _m(_C.muted)),
              Text('drm-server',  style: _m(_C.cyan)),
              Text(':',           style: _m(_C.muted)),
              Text('~/auth',      style: _m(_C.amber)),
              Text('\$ ',         style: _m(_C.muted)),
              Text(_typed,        style: _m(_C.text)),
              if (_showCursor) Container(width: 7, height: 13, color: _C.amber),
            ]),
          ),
          const SizedBox(height: 20),

          // Info box
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0x0FFFB800),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0x1FFFB800)),
            ),
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('ℹ ', style: TextStyle(color: _C.amber, fontSize: 13)),
              Expanded(child: Text(
                'Un lien de réinitialisation sera envoyé à votre adresse email.',
                style: TextStyle(fontFamily: 'monospace', fontSize: 10,
                    color: _C.muted, letterSpacing: 0.5, height: 1.6),
              )),
            ]),
          ),
          const SizedBox(height: 22),

          // Email label
          const Row(children: [
            Text('▸ ', style: TextStyle(color: _C.amber, fontSize: 10)),
            Text('EMAIL', style: TextStyle(fontFamily: 'monospace',
                fontSize: 9, color: _C.muted, letterSpacing: 2)),
          ]),
          const SizedBox(height: 8),

          // Email field
          TextField(
            controller: _emailCtrl,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13,
                color: _C.white, letterSpacing: 0.5),
            decoration: InputDecoration(
              hintText: 'votre@email.com',
              hintStyle: const TextStyle(fontSize: 12, color: _C.muted),
              prefixIcon: const Padding(
                padding: EdgeInsets.only(left: 15, right: 8),
                child: Text('⌬', style: TextStyle(color: _C.muted, fontSize: 15)),
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 44),
              filled: true,
              fillColor: const Color(0xCC02040A),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(7),
                  borderSide: const BorderSide(color: _C.border2)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(7),
                  borderSide: const BorderSide(color: _C.border2)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(7),
                  borderSide: const BorderSide(color: _C.amber, width: 1.5)),
              contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            ),
          ),
          const SizedBox(height: 26),

          // Submit button
          SizedBox(
            width: double.infinity, height: 52,
            child: OutlinedButton(
              onPressed: _isLoading ? null : _resetPassword,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: _btnColor),
                backgroundColor: _btnColor.withOpacity(0.05),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(_btnText, style: TextStyle(
                fontFamily: 'monospace', fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _btnColor, letterSpacing: 3,
              )),
            ),
          ),
        ]),
      ),

      // ── FOOTER ──
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
        decoration: const BoxDecoration(
          color: Color(0xF2080D18),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
          border: Border(top: BorderSide(color: _C.border2)),
        ),
        child: Row(children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Row(children: [
              Text('← ', style: TextStyle(color: _C.cyan, fontSize: 11)),
              Text('RETOUR CONNEXION', style: TextStyle(
                fontFamily: 'monospace', fontSize: 9,
                color: _C.muted, letterSpacing: 1.5,
                decoration: TextDecoration.underline,
                decorationColor: _C.muted,
              )),
            ]),
          ),
          const Spacer(),
          Container(width: 6, height: 6,
              decoration: BoxDecoration(
                color: _C.amber, shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: _C.amber.withOpacity(0.7), blurRadius: 6)],
              )),
          const SizedBox(width: 6),
          const Text('RESET MODE', style: TextStyle(
              fontFamily: 'monospace', fontSize: 9,
              color: _C.amber, letterSpacing: 1)),
        ]),
      ),
    ]),
  );

  TextStyle _m(Color c) => TextStyle(fontFamily: 'monospace', fontSize: 11, color: c);
  Widget _tDot(Color c) => Container(
      width: 10, height: 10,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle));
}

// ── DOT MATRIX PAINTER ────────────────────────────────────
class _DotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 28.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        final dx = (x - size.width  / 2) / (size.width  / 2);
        final dy = (y - size.height / 2) / (size.height / 2);
        final dist = dx * dx + dy * dy;
        if (dist < 1.2) {
          canvas.drawCircle(Offset(x, y), 1,
              Paint()..color = Color.fromRGBO(255, 184, 0, 0.08 * (1 - dist * 0.7)));
        }
      }
    }
  }
  @override bool shouldRepaint(_) => false;
}