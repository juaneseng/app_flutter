import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/home_controller.dart';
import '../theme/app_theme.dart';
import '../theme/fleet_palette.dart';
import '../widgets/fleet_illustrations.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _userCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _userFocus = FocusNode();
  final _passFocus = FocusNode();

  bool _obscure = true;
  bool _remember = true;
  bool _isLoading = false;

  late final AnimationController _anim;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward();
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _passwordCtrl.dispose();
    _userFocus.dispose();
    _passFocus.dispose();
    _anim.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    _userFocus.unfocus();
    _passFocus.unfocus();
    AppHaptics.medium();

    final user = _userCtrl.text.trim();
    final pass = _passwordCtrl.text;

    if (user.isEmpty || pass.isEmpty) {
      _showError('Ingresa tu usuario y contraseña');
      return;
    }

    setState(() => _isLoading = true);
    final error = await Get.find<AuthController>().login(user, pass);
    if (!mounted) {
      return;
    }
    setState(() => _isLoading = false);

    if (error != null) {
      AppHaptics.error();
      _showError(error);
      return;
    }

    AppHaptics.success();
    Get.put(HomeController());
    Get.offAll(() => const HomeScreen());
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: FleetText.body.copyWith(color: FleetPalette.white),
        ),
        backgroundColor: const Color(0xFFB62323),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: FleetPalette.blue900,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final screenHeight = constraints.maxHeight;
            final heroHeight = math.max(
              380.0,
              math.min(screenHeight * 0.44, 438.0),
            );

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: FadeTransition(
                  opacity: _fade,
                  child: SlideTransition(
                    position: _slide,
                    child: Column(
                      children: [
                        SizedBox(
                          height: heroHeight,
                          width: double.infinity,
                          child: _HeroSection(height: heroHeight),
                        ),
                        Transform.translate(
                          offset: const Offset(0, -14),
                          child: _buildFormPanel(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFormPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(28, 34, 28, 34),
      decoration: BoxDecoration(
        color: FleetPalette.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(44)),
        boxShadow: FleetDecor.panelShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Iniciar sesión',
            style: FleetText.sectionTitle.copyWith(fontSize: 32),
          ),
          const SizedBox(height: 26),
          _LoginField(
            controller: _userCtrl,
            focusNode: _userFocus,
            nextFocus: _passFocus,
            label: 'Usuario',
            hint: 'Ingresa tu usuario',
            icon: Icons.person_outline_rounded,
            action: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          _LoginField(
            controller: _passwordCtrl,
            focusNode: _passFocus,
            label: 'Contraseña',
            hint: 'Ingresa tu contraseña',
            icon: Icons.lock_outline_rounded,
            action: TextInputAction.done,
            obscure: _obscure,
            onToggleObscure: () => setState(() => _obscure = !_obscure),
            onSubmit: (_) => _handleLogin(),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _remember = !_remember),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: _remember
                            ? FleetPalette.blue700
                            : FleetPalette.panel,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _remember
                              ? FleetPalette.blue700
                              : FleetPalette.line,
                        ),
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 20,
                        color: _remember
                            ? FleetPalette.white
                            : FleetPalette.soft,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text('Recordarme', style: FleetText.body),
                  ],
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                child: Text(
                  '¿Olvidaste tu contraseña?',
                  style: FleetText.body.copyWith(color: FleetPalette.blue700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          _buildLoginButton(),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(child: Container(height: 1, color: FleetPalette.line)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'o continúa con',
                  style: FleetText.bodyMuted.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(child: Container(height: 1, color: FleetPalette.line)),
            ],
          ),
          const SizedBox(height: 26),
          _buildGoogleButton(),
          const SizedBox(height: 28),
          Center(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: FleetPalette.blue700, width: 2),
                  ),
                  child: const Icon(
                    Icons.question_mark_rounded,
                    color: FleetPalette.blue700,
                    size: 22,
                  ),
                ),
                Text('¿Necesitas ayuda?', style: FleetText.bodyMuted),
                Text(
                  'Contáctanos',
                  style: FleetText.body.copyWith(color: FleetPalette.blue700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginButton() {
    return Container(
      height: 78,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [FleetPalette.blue700, FleetPalette.blue800],
        ),
        boxShadow: FleetDecor.primaryShadow,
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          disabledBackgroundColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: _isLoading
              ? const SizedBox(
                  key: ValueKey('loading'),
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: FleetPalette.white,
                  ),
                )
              : Row(
                  key: const ValueKey('idle'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.login_rounded,
                      color: FleetPalette.white,
                      size: 32,
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Iniciar sesión',
                      style: FleetText.button.copyWith(
                        color: FleetPalette.white,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildGoogleButton() {
    return Container(
      height: 74,
      decoration: BoxDecoration(
        color: FleetPalette.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: FleetPalette.line, width: 1.6),
        boxShadow: FleetDecor.softShadow,
      ),
      child: TextButton(
        onPressed: () {},
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          foregroundColor: FleetPalette.ink,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [
                    Color(0xFF4285F4),
                    Color(0xFF34A853),
                    Color(0xFFFBBC05),
                    Color(0xFFEA4335),
                    Color(0xFF4285F4),
                  ],
                ),
              ),
              child: Container(
                margin: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: FleetPalette.white,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  'G',
                  style: FleetText.cardTitle.copyWith(
                    color: const Color(0xFF4285F4),
                    fontSize: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Text(
              'Continuar con Google',
              style: FleetText.cardTitle.copyWith(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [FleetPalette.blue900, Color(0xFF10366F)],
              ),
            ),
          ),
        ),
        Positioned(
          right: -50,
          top: 64,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: FleetPalette.blue500.withValues(alpha: 0.18),
            ),
          ),
        ),
        Positioned(
          right: 78,
          top: 160,
          child: Container(
            width: 116,
            height: 116,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: FleetPalette.blue500.withValues(alpha: 0.32),
            ),
          ),
        ),
        Positioned(
          right: 42,
          top: 118,
          child: Icon(
            Icons.cloud_rounded,
            size: 88,
            color: FleetPalette.blue500.withValues(alpha: 0.22),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: SizedBox(
            height: height * 0.30,
            child: CustomPaint(painter: _RoadPainter()),
          ),
        ),
        Positioned(
          left: 28,
          top: topPadding + 52,
          child: SizedBox(
            width: 270,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('¡Bienvenido!', style: FleetText.hero),
                const SizedBox(height: 18),
                Text(
                  'Ingresa para gestionar\ntu vehículo fácilmente',
                  style: FleetText.heroBody.copyWith(fontSize: 19),
                ),
              ],
            ),
          ),
        ),
        const Positioned(left: 28, bottom: 46, child: FleetShieldMedallion()),
        Positioned(
          right: -8,
          bottom: 18,
          child: FleetHeroBusIllustration(
            width: math.min(430.0, height * 1.1).toDouble(),
            height: math.min(240.0, height * 0.60).toDouble(),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 70,
          child: SizedBox(
            width: 154,
            height: 108,
            child: CustomPaint(painter: _SkylinePainter()),
          ),
        ),
      ],
    );
  }
}

class _RoadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final base = Paint()..color = const Color(0xFF1B4D9D);
    final road = Path()
      ..moveTo(size.width * 0.28, size.height)
      ..quadraticBezierTo(
        size.width * 0.56,
        size.height * 0.28,
        size.width,
        size.height * 0.10,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(road, base);

    final lane = Paint()
      ..color = Colors.white.withValues(alpha: 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromLTWH(
        size.width * 0.42,
        size.height * 0.06,
        size.width * 0.48,
        size.height * 1.18,
      ),
      3.55,
      1.06,
      false,
      lane,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0D2F69).withValues(alpha: 0.62);
    final rects = <Rect>[
      Rect.fromLTWH(
        size.width * 0.08,
        size.height * 0.50,
        size.width * 0.16,
        size.height * 0.34,
      ),
      Rect.fromLTWH(
        size.width * 0.18,
        size.height * 0.28,
        size.width * 0.22,
        size.height * 0.56,
      ),
      Rect.fromLTWH(
        size.width * 0.34,
        size.height * 0.40,
        size.width * 0.18,
        size.height * 0.44,
      ),
      Rect.fromLTWH(
        size.width * 0.58,
        size.height * 0.34,
        size.width * 0.18,
        size.height * 0.50,
      ),
      Rect.fromLTWH(
        size.width * 0.78,
        size.height * 0.44,
        size.width * 0.14,
        size.height * 0.40,
      ),
    ];

    for (final rect in rects) {
      canvas.drawRect(rect, paint);
    }

    final roof = Path()
      ..moveTo(size.width * 0.18, size.height * 0.28)
      ..lineTo(size.width * 0.28, size.height * 0.18)
      ..lineTo(size.width * 0.40, size.height * 0.28)
      ..close();
    canvas.drawPath(roof, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LoginField extends StatelessWidget {
  const _LoginField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.action,
    this.focusNode,
    this.nextFocus,
    this.obscure = false,
    this.onToggleObscure,
    this.onSubmit,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputAction action;
  final FocusNode? focusNode;
  final FocusNode? nextFocus;
  final bool obscure;
  final VoidCallback? onToggleObscure;
  final ValueChanged<String>? onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 108,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: FleetPalette.snow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: FleetPalette.line, width: 1.4),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: FleetPalette.blue100,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: FleetPalette.blue700, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: FleetText.body.copyWith(fontSize: 15)),
                const SizedBox(height: 8),
                TextField(
                  controller: controller,
                  focusNode: focusNode,
                  obscureText: obscure,
                  textInputAction: action,
                  onSubmitted:
                      onSubmit ??
                      (nextFocus != null
                          ? (_) =>
                                FocusScope.of(context).requestFocus(nextFocus)
                          : null),
                  style: FleetText.bodyMuted.copyWith(
                    fontSize: 17,
                    color: FleetPalette.ink,
                  ),
                  cursorColor: FleetPalette.blue700,
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: FleetText.bodyMuted.copyWith(fontSize: 17),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
          if (onToggleObscure != null)
            IconButton(
              onPressed: onToggleObscure,
              icon: Icon(
                obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: FleetPalette.soft,
                size: 30,
              ),
            ),
        ],
      ),
    );
  }
}
