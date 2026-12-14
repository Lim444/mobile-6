
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final pwController = TextEditingController();
  final confirmPwController = TextEditingController();

  bool isRegister = false;
  bool isLoading = false;

  Future<void> auth(bool isLogin) async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: pwController.text.trim(),
        );
      } else {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: pwController.text.trim(),
        );

        // Logout setelah register agar tidak langsung masuk Home
        await FirebaseAuth.instance.signOut();

        if (!mounted) return;

        setState(() {
          isRegister = false;
          pwController.clear();
          confirmPwController.clear();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Registrasi berhasil! Silakan login menggunakan akun Anda.',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      String pesan;

      switch (e.code) {
        case 'email-already-in-use':
          pesan = 'Email sudah terdaftar. Silakan gunakan email lain.';
          break;
        case 'invalid-email':
          pesan = 'Format email tidak valid.';
          break;
        case 'weak-password':
          pesan = 'Password terlalu lemah. Gunakan minimal 6 karakter.';
          break;
        case 'user-not-found':
          pesan = 'Akun tidak ditemukan. Silakan register terlebih dahulu.';
          break;
        case 'wrong-password':
          pesan = 'Password yang Anda masukkan salah.';
          break;
        case 'invalid-credential':
          pesan = 'Email atau password salah.';
          break;
        case 'user-disabled':
          pesan = 'Akun ini telah dinonaktifkan.';
          break;
        case 'too-many-requests':
          pesan = 'Terlalu banyak percobaan. Silakan coba lagi nanti.';
          break;
        case 'network-request-failed':
          pesan = 'Koneksi internet bermasalah. Periksa jaringan Anda.';
          break;
        case 'operation-not-allowed':
          pesan = 'Metode login email/password belum diaktifkan.';
          break;
        default:
          pesan = 'Terjadi kesalahan. Silakan coba kembali.';
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(pesan),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    pwController.dispose();
    confirmPwController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 350),
            child: Padding(
              padding: const EdgeInsets.all(25),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lock, size: 70),
                    const SizedBox(height: 15),

                    Text(
                      isRegister ? 'Register Firebase' : 'Login Firebase',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Email
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Email wajib diisi.';
                        }

                        final emailRegex = RegExp(
                          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                        );

                        if (!emailRegex.hasMatch(value.trim())) {
                          return 'Masukkan format email yang valid.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 15),

                    // Password
                    TextFormField(
                      controller: pwController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Password wajib diisi.';
                        }

                        if (value.length < 6) {
                          return 'Password minimal 6 karakter.';
                        }

                        return null;
                      },
                    ),

                    // Konfirmasi password hanya muncul saat register
                    if (isRegister) ...[
                      const SizedBox(height: 15),

                      TextFormField(
                        controller: confirmPwController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Konfirmasi Password',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Konfirmasi password wajib diisi.';
                          }

                          if (value != pwController.text) {
                            return 'Password tidak sama.';
                          }

                          return null;
                        },
                      ),
                    ],

                    const SizedBox(height: 15),

                    // Tombol Login / Register
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: isLoading
                            ? null
                            : () => auth(!isRegister),
                        child: isLoading
                            ? const CircularProgressIndicator()
                            : Text(isRegister ? 'Register' : 'Login'),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Pindah mode Login / Register
                    TextButton(
                      onPressed: isLoading
                          ? null
                          : () {
                              setState(() {
                                isRegister = !isRegister;
                                formKey.currentState?.reset();
                                pwController.clear();
                                confirmPwController.clear();
                              });
                            },
                      child: Text(
                        isRegister
                            ? 'Sudah punya akun? Login'
                            : 'Belum punya akun? Register',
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
}
