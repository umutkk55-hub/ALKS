import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class _AC {
  static const navyMid    = Color(0xFF1B3A5C);
  static const steel      = Color(0xFF4A90D9);
  static const safeGreen  = Color(0xFF27AE60);
  static const alertRed   = Color(0xFFE74C3C);
  static const bgCard     = Color(0xFFFFFFFF);
  static const bgField    = Color(0xFFF0F4F8);
  static const border     = Color(0xFFDDE4ED);
  static const txtPrimary = Color(0xFF0D1B2A);
  static const txtSecond  = Color(0xFF5A7184);
  static const txtMuted   = Color(0xFF94A8B8);
}
class _AlksLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    
    canvas.drawCircle(
      Offset(cx, cy),
      w / 2,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.fromRGBO(74, 144, 217, 0.22),
            Color.fromRGBO(74, 144, 217, 0.0),
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: w / 2))
        ..style = PaintingStyle.fill,
    );

    canvas.drawCircle(
      Offset(cx, cy),
      w * 0.37,
      Paint()
        ..color = Color.fromRGBO(74, 144, 217, 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.04,
    );

    canvas.drawCircle(
      Offset(cx, cy),
      w * 0.23,
      Paint()
        ..color = Color.fromRGBO(74, 144, 217, 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.026,
    );

     
    final cross = Paint()
      ..color = Color.fromRGBO(255, 255, 255, 0.5)
      ..strokeWidth = w * 0.03
      ..strokeCap = StrokeCap.round;
    const gap = 0.12;
    const len = 0.14;
    canvas.drawLine(Offset(cx, cy - w * (gap + len)), Offset(cx, cy - w * gap), cross);
    canvas.drawLine(Offset(cx, cy + w * gap), Offset(cx, cy + w * (gap + len)), cross);
    canvas.drawLine(Offset(cx - w * (gap + len), cy), Offset(cx - w * gap, cy), cross);
    canvas.drawLine(Offset(cx + w * gap, cy), Offset(cx + w * (gap + len), cy), cross);

    final green = Paint()..color = const Color(0xFF27AE60)..style = PaintingStyle.fill;
    final pr = w * 0.118;   // pin radius
    final pcy = cy - w * 0.055; // pin center y
    canvas.drawCircle(Offset(cx, pcy), pr, green);
    canvas.drawPath(
      Path()
        ..moveTo(cx - pr * 0.7, pcy + pr * 0.55)
        ..lineTo(cx + pr * 0.7, pcy + pr * 0.55)
        ..lineTo(cx, pcy + pr * 1.95)
        ..close(),
      green,
    );
    
    canvas.drawCircle(
      Offset(cx, pcy),
      pr * 0.36,
      Paint()..color = const Color(0xFF0D1B2A),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool _isLogin = true;
  bool _yukleniyor = false;
  bool _sifreGoster = false;

  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();
  final _adSoyadController  = TextEditingController();
  final _telefonController  = TextEditingController();
  String _secilenRol = 'Yardım Kuruluşu';

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 450));
    _fadeAnim =
        CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _adSoyadController.dispose();
    _telefonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _yukleniyor = true);
    try {
      if (_isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } else {
        final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        await FirebaseFirestore.instance
            .collection('users')
            .doc(cred.user!.uid)
            .set({
          'adSoyad': _adSoyadController.text.trim(),
          'telefon': _telefonController.text.trim(),
          'rol': _secilenRol,
          'kayitTarihi': FieldValue.serverTimestamp(),
        });
      }
    } on FirebaseAuthException catch (e) {
      String mesaj = 'Bir hata oluştu.';
      if (e.code == 'user-not-found')
        mesaj = 'Bu e-posta ile kayıtlı kullanıcı bulunamadı.';
      else if (e.code == 'wrong-password')
        mesaj = 'Şifre hatalı.';
      else if (e.code == 'email-already-in-use')
        mesaj = 'Bu e-posta zaten kullanımda.';
      else if (e.code == 'invalid-credential')
        mesaj = 'E-posta veya şifre hatalı.';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              Expanded(child: Text(mesaj)),
            ]),
            backgroundColor: _AC.alertRed,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _yukleniyor = false);
    }
  }

  void _modDegistir() {
    _animController.reset();
    setState(() => _isLogin = !_isLogin);
    _animController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0D1B2A),
              Color(0xFF1B3A5C),
              Color(0xFF1F4E79),
            ],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(flex: 5, child: _buildLogoSection()),
              Expanded(flex: 7, child: _buildFormCard()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoSection() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Logo dairesi
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color.fromRGBO(13, 27, 42, 0.5),
            border: Border.all(
              color: Color.fromRGBO(74, 144, 217, 0.4),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Color.fromRGBO(74, 144, 217, 0.2),
                blurRadius: 28,
                spreadRadius: 6,
              ),
            ],
          ),
          child: CustomPaint(painter: _AlksLogoPainter()),
        ),
        const SizedBox(height: 22),

        // Uygulama adı
        const Text(
          "ALKS",
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 8,
          ),
        ),
        const SizedBox(height: 8),

        // Alt başlık 
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 28, height: 1, color: Color.fromRGBO(74, 144, 217, 0.55)),
            const SizedBox(width: 10),
            const Text(
              "Afet Lojistik Koordinasyon Sistemi",
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF9DB8D0),
                letterSpacing: 0.8,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 10),
            Container(width: 28, height: 1, color: Color.fromRGBO(74, 144, 217, 0.55)),
          ],
        ),
      ],
    );
  }

  Widget _buildFormCard() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: _AC.bgCard,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 24,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: FadeTransition(
          opacity: _fadeAnim,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Form başlığı
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 26,
                      decoration: BoxDecoration(
                        color: _AC.steel,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isLogin ? 'Giriş Yap' : 'Hesap Oluştur',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: _AC.txtPrimary,
                            letterSpacing: 0.2,
                          ),
                        ),
                        Text(
                          _isLogin
                              ? 'Hesabınıza güvenli giriş yapın'
                              : 'Sisteme yeni hesap kaydedin',
                          style: const TextStyle(
                              fontSize: 12, color: _AC.txtMuted),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                if (!_isLogin) ...[
                  _buildField(
                    controller: _adSoyadController,
                    label: 'Ad Soyad',
                    icon: Icons.person_outline_rounded,
                    validator: (v) =>
                        v!.isEmpty ? 'Ad Soyad gerekli' : null,
                  ),
                  const SizedBox(height: 10),
                  _buildField(
                    controller: _telefonController,
                    label: 'Telefon',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: (v) =>
                        v!.isEmpty ? 'Telefon gerekli' : null,
                  ),
                  const SizedBox(height: 10),
                ],

                _buildField(
                  controller: _emailController,
                  label: 'E-posta',
                  icon: Icons.alternate_email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                      !v!.contains('@') ? 'Geçerli e-posta girin' : null,
                ),
                const SizedBox(height: 10),

                TextFormField(
                  controller: _passwordController,
                  obscureText: !_sifreGoster,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: _AC.txtPrimary),
                  decoration: InputDecoration(
                    labelText: 'Şifre',
                    labelStyle:
                        const TextStyle(fontSize: 13, color: _AC.txtSecond),
                    prefixIcon: const Icon(Icons.lock_outline_rounded,
                        size: 18, color: _AC.txtMuted),
                    suffixIcon: GestureDetector(
                      onTap: () =>
                          setState(() => _sifreGoster = !_sifreGoster),
                      child: Icon(
                        _sifreGoster
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18,
                        color: _AC.txtMuted,
                      ),
                    ),
                    filled: true,
                    fillColor: _AC.bgField,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: _AC.border)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: _AC.border)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                            color: _AC.steel, width: 1.5)),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            const BorderSide(color: _AC.alertRed)),
                  ),
                  validator: (v) =>
                      v!.length < 6 ? 'En az 6 karakter' : null,
                ),

                if (!_isLogin) ...[
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: _secilenRol,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _AC.txtPrimary),
                    decoration: InputDecoration(
                      labelText: 'Göreviniz',
                      labelStyle: const TextStyle(
                          fontSize: 13, color: _AC.txtSecond),
                      prefixIcon: const Icon(Icons.badge_outlined,
                          size: 18, color: _AC.txtMuted),
                      filled: true,
                      fillColor: _AC.bgField,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: _AC.border)),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: _AC.border)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                              color: _AC.steel, width: 1.5)),
                    ),
                    dropdownColor: _AC.bgCard,
                    items: [
                      'Depo Sorumlusu',
                      'Saha Sorumlusu',
                      'Yardım Kuruluşu',
                    ]
                        .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(e,
                                style:
                                    const TextStyle(fontSize: 13))))
                        .toList(),
                    onChanged: (v) => setState(() => _secilenRol = v!),
                  ),
                ],

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _AC.navyMid,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    onPressed: _yukleniyor ? null : _submit,
                    child: _yukleniyor
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _isLogin ? 'Giriş Yap' : 'Hesabı Oluştur',
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.3),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward_rounded,
                                  size: 17),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: 14),

                Center(
                  child: TextButton(
                    onPressed: _modDegistir,
                    style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8)),
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                            fontSize: 13, color: _AC.txtSecond),
                        children: [
                          TextSpan(
                            text: _isLogin
                                ? 'Hesabın yok mu?  '
                                : 'Zaten hesabın var mı?  ',
                          ),
                          TextSpan(
                            text: _isLogin ? 'Kayıt Ol' : 'Giriş Yap',
                            style: const TextStyle(
                              color: _AC.steel,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: _AC.txtPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
            const TextStyle(fontSize: 13, color: _AC.txtSecond),
        prefixIcon: Icon(icon, size: 18, color: _AC.txtMuted),
        filled: true,
        fillColor: _AC.bgField,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _AC.border)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _AC.border)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide:
                const BorderSide(color: _AC.steel, width: 1.5)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _AC.alertRed)),
      ),
      validator: validator,
    );
  }
}