import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool _isLogin = true;
  bool _yukleniyor = false;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _adSoyadController = TextEditingController();
  final _telefonController = TextEditingController();
  String _secilenRol = 'Yardım Kuruluşu';

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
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
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .set({
          'adSoyad': _adSoyadController.text.trim(),
          'telefon': _telefonController.text.trim(),
          'rol': _secilenRol,
          'kayitTarihi': FieldValue.serverTimestamp(),
        });
      }
    } on FirebaseAuthException catch (e) {
      String mesaj = 'Bir hata oluştu.';
      if (e.code == 'user-not-found') mesaj = 'Bu e-posta ile kayıtlı kullanıcı bulunamadı.';
      else if (e.code == 'wrong-password') mesaj = 'Şifre hatalı.';
      else if (e.code == 'email-already-in-use') mesaj = 'Bu e-posta zaten kullanımda.';
      else if (e.code == 'invalid-credential') mesaj = 'E-posta veya şifre hatalı.';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mesaj), backgroundColor: Colors.red.shade700),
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
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1a237e), Color(0xFF283593), Color(0xFF1565c0)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Üst logo & başlık alanı
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.local_shipping_rounded,
                          size: 56, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "ALKS",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Afet Lojistik Koordinasyon Sistemi",
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.85),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),

              // Alt form alanı
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(28),
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isLogin ? 'Giriş Yap' : 'Kayıt Ol',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1a237e),
                              ),
                            ),
                            Text(
                              _isLogin
                                  ? 'Hesabınıza giriş yapın'
                                  : 'Yeni hesap oluşturun',
                              style: TextStyle(
                                  fontSize: 13, color: Colors.grey.shade500),
                            ),
                            const SizedBox(height: 24),

                            if (!_isLogin) ...[
                              _buildField(
                                controller: _adSoyadController,
                                label: 'Ad Soyad',
                                icon: Icons.person_outline,
                                validator: (v) =>
                                    v!.isEmpty ? 'Ad Soyad gerekli' : null,
                              ),
                              const SizedBox(height: 12),
                              _buildField(
                                controller: _telefonController,
                                label: 'Telefon',
                                icon: Icons.phone_outlined,
                                keyboardType: TextInputType.phone,
                                validator: (v) =>
                                    v!.isEmpty ? 'Telefon gerekli' : null,
                              ),
                              const SizedBox(height: 12),
                            ],

                            _buildField(
                              controller: _emailController,
                              label: 'E-posta',
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) => !v!.contains('@')
                                  ? 'Geçerli e-posta girin'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            _buildField(
                              controller: _passwordController,
                              label: 'Şifre',
                              icon: Icons.lock_outline,
                              obscureText: true,
                              validator: (v) => v!.length < 6
                                  ? 'En az 6 karakter'
                                  : null,
                            ),

                            if (!_isLogin) ...[
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String>(
                                value: _secilenRol,
                                decoration: InputDecoration(
                                  labelText: 'Göreviniz',
                                  prefixIcon: const Icon(Icons.badge_outlined),
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  filled: true,
                                  fillColor: Colors.grey.shade50,
                                ),
                                items: [
                                  'Depo Sorumlusu',
                                  'Saha Sorumlusu',
                                  'Yardım Kuruluşu'
                                ]
                                    .map((e) => DropdownMenuItem(
                                        value: e, child: Text(e)))
                                    .toList(),
                                onChanged: (v) =>
                                    setState(() => _secilenRol = v!),
                              ),
                            ],

                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1a237e),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14)),
                                  elevation: 2,
                                ),
                                onPressed: _yukleniyor ? null : _submit,
                                child: _yukleniyor
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                            color: Colors.white, strokeWidth: 2),
                                      )
                                    : Text(
                                        _isLogin ? 'Giriş Yap' : 'Kayıt Ol',
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold),
                                      ),
                              ),
                            ),

                            const SizedBox(height: 16),
                            Center(
                              child: TextButton(
                                onPressed: _modDegistir,
                                child: RichText(
                                  text: TextSpan(
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade600),
                                    children: [
                                      TextSpan(
                                        text: _isLogin
                                            ? 'Hesabın yok mu? '
                                            : 'Zaten hesabın var mı? ',
                                      ),
                                      TextSpan(
                                        text: _isLogin ? 'Kayıt Ol' : 'Giriş Yap',
                                        style: const TextStyle(
                                          color: Color(0xFF1a237e),
                                          fontWeight: FontWeight.bold,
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
                ),
              ),
            ],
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
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      validator: validator,
    );
  }
}