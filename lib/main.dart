import 'package:flutter/material.dart';
import 'home_screen.dart';

final GlobalKey<NavigatorState> navigatorKey =
    GlobalKey<NavigatorState>();

void main() {
  runApp(const MavoraApp());
}

// ==========================================
// MAVORA CONFIGURATION
// ==========================================

const Color primaryBlue = Color(0xFF0875E8);
const Color lightBlue = Color(0xFFDCEEFF);
const Color backgroundBlue = Color(0xFFEAF4FF);

class MavoraApp extends StatelessWidget {
  const MavoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'MAVORA',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryBlue,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// Splash screen
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const AuthPage(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset(
          'assets/images/mavoralogo.jpeg',
          width: 270,
          height: 270,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

// Authentication

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = true;
  bool obscurePassword = true;
  bool agreePolicy = false;

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final nimController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    nimController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // Sign In / Sign Up Proses

  void submitForm() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    if (!isLogin && !agreePolicy) {
      showMessage(
        'Silakan setujui Kebijakan Privasi dan Syarat & Ketentuan.',
      );
      return;
    }

    if (isLogin) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(
            onLogout: () {
              navigatorKey.currentState?.pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const AuthPage(),
                ),
                (route) => false,
              );
            },
          ),
        ),
      );
    } else {
      showMessage(
        'Pendaftaran berhasil divalidasi. Backend belum terhubung.',
      );

      setState(() {
        isLogin = true;
        agreePolicy = false;
      });
    }
  }

  void openForgotPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ForgotPasswordPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryBlue,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(
                maxWidth: 480,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 28,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const MavoraLogo(),

                    const SizedBox(height: 22),

                    Text(
                      isLogin
                          ? 'Selamat datang'
                          : 'Buat akun baru',
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      isLogin
                          ? 'Masuk untuk melanjutkan ke MAVORA'
                          : 'Mulai jual beli produk lokal dengan mudah',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Sign In / Sign Up Tab
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F3F3),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          tabButton('Masuk', true),
                          tabButton('Daftar', false),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Halaman Sign Up
                    if (!isLogin) ...[
                      buildField(
                        label: 'Nama',
                        hint: 'Masukkan nama lengkap',
                        icon: Icons.person_outline,
                        controller: nameController,
                      ),

                      const SizedBox(height: 18),

                      buildField(
                        label: 'NIM',
                        hint: 'Masukkan NIM',
                        icon: Icons.badge_outlined,
                        controller: nimController,
                        keyboard: TextInputType.number,
                      ),

                      const SizedBox(height: 18),

                      buildField(
                        label: 'Email UMRAH',
                        hint: 'Masukkan email kampus',
                        icon: Icons.email_outlined,
                        controller: emailController,
                        keyboard: TextInputType.emailAddress,
                        email: true,
                      ),

                      const SizedBox(height: 18),
                    ],

                    // Halaman Sign In
                    if (isLogin)
                      buildField(
                        label: 'NIM',
                        hint: 'Masukkan NIM',
                        icon: Icons.person_outline,
                        controller: nimController,
                        keyboard: TextInputType.number,
                      ),

                    if (isLogin)
                      const SizedBox(height: 18),

                    buildField(
                      label: 'Password',
                      hint: 'Masukkan password',
                      icon: Icons.lock_outline,
                      controller: passwordController,
                      password: true,
                    ),

                    // Lupa Password
                    if (isLogin) ...[
                      const SizedBox(height: 10),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: openForgotPassword,
                          child: const Text(
                            'Lupa password?',
                            style: TextStyle(
                              color: primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],

                    // Privacy Policy
                    if (!isLogin) ...[
                      const SizedBox(height: 18),

                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.grey.shade300,
                          ),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: CheckboxListTile(
                            value: agreePolicy,
                            onChanged: (value) {
                              setState(() {
                                agreePolicy = value ?? false;
                              });
                            },
                            controlAffinity:
                                ListTileControlAffinity.leading,
                            contentPadding: EdgeInsets.zero,
                            activeColor: primaryBlue,
                            title: const Text(
                              'Saya setuju dengan Kebijakan Privasi dan Syarat & Ketentuan MAVORA.',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 22),

                    // Tombol Submit
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: ElevatedButton(
                        onPressed: submitForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBlue,
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(17),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              isLogin ? 'Masuk' : 'Daftar',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(width: 10),

                            Icon(
                              isLogin
                                  ? Icons.arrow_forward
                                  : Icons.person_add_alt_1,
                            ),
                          ],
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
    );
  }

  // Sign In / Sign Up Tab

  Widget tabButton(String text, bool loginTab) {
    final selected = isLogin == loginTab;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            isLogin = loginTab;
            agreePolicy = false;
            obscurePassword = true;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            vertical: 15,
          ),
          decoration: BoxDecoration(
            color: selected
                ? primaryBlue
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected
                  ? Colors.white
                  : Colors.grey.shade700,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    bool password = false,
    bool email = false,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),

        const SizedBox(height: 9),

        TextFormField(
          controller: controller,
          keyboardType: keyboard,
          obscureText: password && obscurePassword,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return '$label wajib diisi';
            }

            if (email &&
                (!value.contains('@') || !value.contains('.'))) {
              return 'Format email tidak valid';
            }

            if (password && value.length < 6) {
              return 'Password minimal 6 karakter';
            }

            return null;
          },
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(
              icon,
              color: primaryBlue,
            ),
            suffixIcon: password
                ? IconButton(
                    onPressed: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: Colors.grey,
                    ),
                  )
                : null,
            filled: true,
            fillColor: lightBlue.withOpacity(0.55),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 18,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Colors.red,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: primaryBlue,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Halaman Lupa Password

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() =>
      _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final emailController = TextEditingController();
  final otpController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final emailFormKey = GlobalKey<FormState>();
  final otpFormKey = GlobalKey<FormState>();
  final passwordFormKey = GlobalKey<FormState>();

  int currentStep = 0;

  bool obscureNewPassword = true;
  bool obscureConfirmPassword = true;

  @override
  void dispose() {
    emailController.dispose();
    otpController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // Email

  void submitEmail() {
    if (!emailFormKey.currentState!.validate()) {
      return;
    }

    setState(() {
      currentStep = 1;
    });

    showMessage(
      'Tampilan verifikasi OTP siap. Hubungkan pengiriman OTP melalui backend.',
    );
  }

  // OTP

  void verifyOtp() {
    if (!otpFormKey.currentState!.validate()) {
      return;
    }

    setState(() {
      currentStep = 2;
    });
  }

  // Ganti Password

  void changePassword() {
    if (!passwordFormKey.currentState!.validate()) {
      return;
    }

    if (passwordController.text !=
        confirmPasswordController.text) {
      showMessage('Konfirmasi password tidak sama.');
      return;
    }

    setState(() {
      currentStep = 3;
    });
  }

  // Kembali Login

  void backToLogin() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundBlue,
      appBar: AppBar(
        backgroundColor: backgroundBlue,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            if (currentStep == 0 || currentStep == 3) {
              Navigator.pop(context);
            } else {
              setState(() {
                currentStep--;
              });
            }
          },
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black87,
          ),
        ),
        title: const Text(
          'Lupa Password',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(
                maxWidth: 460,
              ),
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: _buildCurrentStep(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (currentStep) {
      case 0:
        return _buildEmailStep();
      case 1:
        return _buildOtpStep();
      case 2:
        return _buildNewPasswordStep();
      case 3:
        return _buildSuccessStep();
      default:
        return _buildEmailStep();
    }
  }

  Widget _buildEmailStep() {
    return Form(
      key: emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.lock_reset_rounded,
            size: 75,
            color: primaryBlue,
          ),

          const SizedBox(height: 20),

          const Text(
            'Atur Ulang Password',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Masukkan email kampus UMRAH yang terdaftar pada akun MAVORA. Kami akan mengirimkan kode verifikasi ke email tersebut.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Colors.grey.shade600,
            ),
          ),

          const SizedBox(height: 30),

          const Text(
            'Email Kampus UMRAH',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 9),

          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Email kampus wajib diisi';
              }

              if (!value.contains('@') || !value.contains('.')) {
                return 'Format email tidak valid';
              }

              return null;
            },
            decoration: _inputDecoration(
              hint: 'Masukkan email kampus',
              icon: Icons.email_outlined,
            ),
          ),

          const SizedBox(height: 25),

          _primaryButton(
            text: 'Kirim Kode OTP',
            onPressed: submitEmail,
            icon: Icons.send_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildOtpStep() {
    return Form(
      key: otpFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.mark_email_read_outlined,
            size: 75,
            color: primaryBlue,
          ),

          const SizedBox(height: 20),

          const Text(
            'Verifikasi Email',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Masukkan 6 digit kode OTP yang nantinya dikirim ke:',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Colors.grey.shade600,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            emailController.text.trim(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: primaryBlue,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 30),

          const Text(
            'Kode OTP',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 9),

          TextFormField(
            controller: otpController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              letterSpacing: 12,
              fontWeight: FontWeight.bold,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Kode OTP wajib diisi';
              }

              if (value.length != 6) {
                return 'Kode OTP harus terdiri dari 6 digit';
              }

              return null;
            },
            decoration: _inputDecoration(
              hint: '000000',
              icon: Icons.password_rounded,
            ).copyWith(
              counterText: '',
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Pengiriman dan pengecekan OTP akan aktif setelah backend terhubung.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.orange.shade800,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 25),

          _primaryButton(
            text: 'Verifikasi OTP',
            onPressed: verifyOtp,
            icon: Icons.verified_user_outlined,
          ),

          const SizedBox(height: 10),

          TextButton(
            onPressed: () {
              setState(() {
                currentStep = 0;
              });
            },
            child: const Text(
              'Ganti Email',
              style: TextStyle(
                color: primaryBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewPasswordStep() {
    return Form(
      key: passwordFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.password_rounded,
            size: 75,
            color: primaryBlue,
          ),

          const SizedBox(height: 20),

          const Text(
            'Buat Password Baru',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Buat password baru untuk akun MAVORA kamu. Gunakan minimal 6 karakter.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Colors.grey.shade600,
            ),
          ),

          const SizedBox(height: 30),

          const Text(
            'Password Baru',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 9),

          TextFormField(
            controller: passwordController,
            obscureText: obscureNewPassword,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Password baru wajib diisi';
              }

              if (value.length < 6) {
                return 'Password minimal 6 karakter';
              }

              return null;
            },
            decoration: _inputDecoration(
              hint: 'Masukkan password baru',
              icon: Icons.lock_outline,
            ).copyWith(
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    obscureNewPassword = !obscureNewPassword;
                  });
                },
                icon: Icon(
                  obscureNewPassword
                      ? Icons.visibility_off
                      : Icons.visibility,
                  color: Colors.grey,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Konfirmasi Password',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 9),

          TextFormField(
            controller: confirmPasswordController,
            obscureText: obscureConfirmPassword,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Konfirmasi password wajib diisi';
              }

              if (value != passwordController.text) {
                return 'Password tidak sama';
              }

              return null;
            },
            decoration: _inputDecoration(
              hint: 'Ulangi password baru',
              icon: Icons.lock_reset_outlined,
            ).copyWith(
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    obscureConfirmPassword =
                        !obscureConfirmPassword;
                  });
                },
                icon: Icon(
                  obscureConfirmPassword
                      ? Icons.visibility_off
                      : Icons.visibility,
                  color: Colors.grey,
                ),
              ),
            ),
          ),

          const SizedBox(height: 25),

          _primaryButton(
            text: 'Simpan Password Baru',
            onPressed: changePassword,
            icon: Icons.check_circle_outline,
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(
          Icons.check_circle_rounded,
          size: 90,
          color: Colors.green,
        ),

        const SizedBox(height: 22),

        const Text(
          'Password Berhasil Diubah!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        Text(
          'Password akun MAVORA kamu berhasil diperbarui. Silakan masuk kembali menggunakan password baru.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: Colors.grey.shade600,
          ),
        ),

        const SizedBox(height: 30),

        _primaryButton(
          text: 'Kembali ke Login',
          onPressed: backToLogin,
          icon: Icons.login_rounded,
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: primaryBlue,
      ),
      filled: true,
      fillColor: lightBlue.withOpacity(0.55),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: primaryBlue,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _primaryButton({
    required String text,
    required VoidCallback onPressed,
    required IconData icon,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 9),
            Icon(icon, size: 20),
          ],
        ),
      ),
    );
  }
}

class MavoraLogo extends StatelessWidget {
  const MavoraLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      height: 140,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.asset(
          'assets/images/mavoralogo.jpeg',
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
