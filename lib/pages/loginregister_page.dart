// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../main.dart';
import '../home_shell.dart';

class LoginRegisterPage extends StatefulWidget {
  const LoginRegisterPage({super.key});

  @override
  State<LoginRegisterPage> createState() => _LoginRegisterPageState();
}

class _LoginRegisterPageState extends State<LoginRegisterPage> {
  // Controller Login
  late TextEditingController loginEmailC;
  late TextEditingController loginPassC;
  String loginError = '';
  bool loginShowPassword = false;

  // Controller Register
  late TextEditingController regNameC;
  late TextEditingController regEmailC;
  late TextEditingController regPassC;
  late TextEditingController regConfirmPassC;
  late TextEditingController regPhoneC;
  late TextEditingController regKosNameC;
  late TextEditingController regKosAddressC;
  late TextEditingController regKosDescC;
  late TextEditingController regRoomCountC;
  String regInfo = '';
  bool regShowPassword = false;
  bool regShowConfirmPassword = false;

  @override
  void initState() {
    super.initState();
    loginEmailC = TextEditingController();
    loginPassC = TextEditingController();
    regNameC = TextEditingController();
    regEmailC = TextEditingController();
    regPassC = TextEditingController();
    regConfirmPassC = TextEditingController();
    regPhoneC = TextEditingController();
    regKosNameC = TextEditingController();
    regKosAddressC = TextEditingController();
    regKosDescC = TextEditingController();
    regRoomCountC = TextEditingController();
  }

  @override
  void dispose() {
    loginEmailC.dispose();
    loginPassC.dispose();
    regNameC.dispose();
    regEmailC.dispose();
    regPassC.dispose();
    regConfirmPassC.dispose();
    regPhoneC.dispose();
    regKosNameC.dispose();
    regKosAddressC.dispose();
    regKosDescC.dispose();
    regRoomCountC.dispose();

    super.dispose();
  }

  // Fungsi Login
  void attemptLogin() {
    final email = loginEmailC.text.trim();
    final pass = loginPassC.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      setState(() => loginError = "Email dan password tidak boleh kosong");
      return;
    }

    setState(() => loginError = '');
    // Use Firebase Auth to login
    FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email, password: pass)
        .then((cred) async {
          final uid = cred.user?.uid;
          if (uid == null) {
            TextStyle(fontSize: 18);
            setState(() => loginError = 'Gagal login (uid tidak ditemukan)');
            return;
          }
          final ok = await appData.loadOwnerFromUid(uid);
          if (ok && appData.currentUser != null) {
            if (!mounted) return;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => HomeShell(currentUser: appData.currentUser!),
              ),
            );
          } else {
            setState(() => loginError = 'Akun tidak ditemukan di database');
          }
        })
        .catchError((e) {
          String msg = 'Gagal login';
          if (e is FirebaseAuthException) msg = e.message ?? e.code;
          setState(() => loginError = msg);
          appScaffoldMessengerKey.currentState?.showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: Colors.red),
          );
        });
  }

  // Fungsi Lupa Password
  void forgotPassword() {
    final emailC = TextEditingController();
    final newPassC = TextEditingController();
    final confirmPassC = TextEditingController();
    String forgotError = '';
    bool showPassword = false;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) {
          return Dialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 24),
            backgroundColor: Colors
                .black54, // dim the background but keep the dialog readable
            child: Container(
              decoration: BoxDecoration(
                color: const Color.fromARGB(
                  199,
                  129,
                  196,
                  255,
                ), // make dialog body opaque for readability
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 20,
                    spreadRadius: 3,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 18,
                    ),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color.fromARGB(255, 44, 88, 163),
                          Color.fromARGB(255, 39, 79, 144),
                          Color.fromARGB(255, 42, 107, 177),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lock_reset, color: Colors.white),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Reset Password',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close, color: Colors.white),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Masukkan email yang terdaftar dan password baru Anda',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.black87),
                        ),
                        const SizedBox(height: 12),

                        // Email field
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 6,
                              ),
                            ],
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: TextField(
                            controller: emailC,
                            style: const TextStyle(color: Colors.black87),
                            decoration: InputDecoration(
                              prefixIcon: const Icon(
                                Icons.email,
                                color: brandPrimary,
                              ),
                              labelText: 'Email',
                              labelStyle: const TextStyle(
                                color: Colors.black54,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.all(15),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // New password
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 6,
                              ),
                            ],
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: TextField(
                            controller: newPassC,
                            style: const TextStyle(color: Colors.black87),
                            obscureText: !showPassword,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(
                                Icons.lock,
                                color: brandPrimary,
                              ),
                              labelText: 'Password Baru',
                              labelStyle: const TextStyle(
                                color: Colors.black54,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.all(15),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  showPassword
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: Colors.black54,
                                ),
                                onPressed: () => setState(
                                  () => showPassword = !showPassword,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Confirm password
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 6,
                              ),
                            ],
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: TextField(
                            controller: confirmPassC,
                            style: const TextStyle(color: Colors.black87),
                            obscureText: !showPassword,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(
                                Icons.lock,
                                color: brandPrimary,
                              ),
                              labelText: 'Konfirmasi Password',
                              labelStyle: const TextStyle(
                                color: Colors.black54,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.all(15),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  showPassword
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: Colors.black54,
                                ),
                                onPressed: () => setState(
                                  () => showPassword = !showPassword,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),
                        if (forgotError.isNotEmpty)
                          Text(
                            forgotError,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        const SizedBox(height: 14),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  emailC.dispose();
                                  newPassC.dispose();
                                  confirmPassC.dispose();
                                  Navigator.pop(ctx);
                                },
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: Colors.grey[300]!),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Batal',
                                  style: TextStyle(color: Colors.black87),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  final email = emailC.text.trim();
                                  final newPass = newPassC.text.trim();
                                  final confirmPass = confirmPassC.text.trim();

                                  if (email.isEmpty) {
                                    setState(
                                      () => forgotError =
                                          'Email tidak boleh kosong',
                                    );
                                    return;
                                  }

                                  if (appData.currentUser == null ||
                                      appData.currentUser!.email != email) {
                                    setState(
                                      () =>
                                          forgotError = 'Email tidak ditemukan',
                                    );
                                    return;
                                  }

                                  if (newPass.isEmpty || confirmPass.isEmpty) {
                                    setState(
                                      () => forgotError =
                                          'Password tidak boleh kosong',
                                    );
                                    return;
                                  }

                                  if (newPass != confirmPass) {
                                    setState(
                                      () =>
                                          forgotError = 'Password tidak sesuai',
                                    );
                                    return;
                                  }

                                  if (newPass.length < 6) {
                                    setState(
                                      () => forgotError =
                                          'Password minimal 6 karakter',
                                    );
                                    return;
                                  }

                                  appData.currentUser!.password = newPass;
                                  emailC.dispose();
                                  newPassC.dispose();
                                  confirmPassC.dispose();
                                  Navigator.pop(ctx);

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Password berhasil direset! Silakan login.',
                                      ),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: brandPrimary,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Reset Password',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void register() {
    final name = regNameC.text.trim();
    final email = regEmailC.text.trim();
    final pass = regPassC.text.trim();
    final confirmPass = regConfirmPassC.text.trim();
    final phone = regPhoneC.text.trim();
    final kosName = regKosNameC.text.trim();
    final kosAddress = regKosAddressC.text.trim();
    final kosDesc = regKosDescC.text.trim();
    final roomCount = int.tryParse(regRoomCountC.text) ?? 3;

    // Validate common fields
    if (name.isEmpty || email.isEmpty || pass.isEmpty || phone.isEmpty) {
      setState(
        () => regInfo = "Isi semua field (nama, email, phone, password)",
      );
      return;
    }

    // Owner-only validation (kos fields required)
    if (kosName.isEmpty || kosAddress.isEmpty) {
      setState(() => regInfo = "Isi semua field (termasuk data kos)");
      return;
    }

    if (pass != confirmPass) {
      setState(() => regInfo = "Password tidak sesuai");
      return;
    }

    if (pass.length < 6) {
      setState(() => regInfo = "Password minimal 6 karakter");
      return;
    }

    if (appData.currentUser != null) {
      setState(
        () => regInfo =
            "Sudah ada pemilik kos terdaftar. Silakan login atau hapus akun lama.",
      );
      return;
    }

    final owner = KosOwner(
      name: name,
      email: email,
      password: pass,
      phone: phone,
      dateOfBirth: DateTime.now(),
      kosName: kosName,
      kosAddress: kosAddress,
      kosDescription: kosDesc,
      roomCount: roomCount,
    );
    setState(() => regInfo = '');

    // Create Firebase Auth user and save profile depending on role
    FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: email, password: pass)
        .then((cred) async {
          final uid = cred.user?.uid;
          if (uid == null) {
            setState(
              () => regInfo = 'Gagal membuat akun (uid tidak ditemukan)',
            );
            return;
          }

          // Save owner profile
          await FirebaseFirestore.instance.collection('owners').doc(uid).set({
            'name': name,
            'email': email,
            'password': pass,
            'phone': phone,
            'dateOfBirth': Timestamp.fromDate(DateTime.now()),
            'kosName': kosName,
            'kosAddress': kosAddress,
            'kosDescription': kosDesc,
            'roomCount': roomCount,
            'role': 'admin',
          });

          // Create kos locally and persist via appData to avoid creating duplicate docs
          // (appData.registerKosOwner will create the kos and persist it to Firestore)

          // Also update local appData for immediate UX (but user still must login)
          appData.registerKosOwner(owner);
          appData.logout();

          setState(
            () => regInfo =
                "Berhasil mendaftar sebagai pemilik kos! Silakan login.",
          );
        })
        .catchError((e) {
          String msg = 'Gagal mendaftar';
          if (e is FirebaseAuthException) msg = e.message ?? e.code;
          setState(() => regInfo = msg);
          appScaffoldMessengerKey.currentState?.showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: Colors.red),
          );
        });
  }

  // Build UI
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.fromARGB(255, 22, 76, 169),
                Color.fromARGB(255, 26, 65, 129),
                Color.fromARGB(255, 11, 113, 221),
              ],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // Main content
              Scaffold(
                backgroundColor: Colors.transparent,
                appBar: AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  centerTitle: true,
                  title: const Text(
                    "Kos Owner App",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(57),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 30),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TabBar(
                        labelColor: Colors.white,
                        unselectedLabelColor: Colors.white70,
                        indicator: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        indicatorSize: TabBarIndicatorSize.tab,
                        tabs: const [
                          Tab(
                            child: Text(
                              "Login",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Tab(
                            child: Text(
                              "Register",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                body: TabBarView(
                  children: [
                    // LOGIN TAB
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(25),
                      child: Column(
                        children: [
                          const SizedBox(height: 30),
                          // Logo
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color.fromARGB(
                                    255,
                                    5,
                                    12,
                                    67,
                                  ).withValues(alpha: 0.18),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(50),
                              child: Image.asset(
                                "assets/images/icon_juragankost.webp",
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(height: 25),
                          const Text(
                            "Login Sebagai Pemilik Kos",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 35),
                          // Email Field
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.transparent),
                            ),
                            child: TextField(
                              controller: loginEmailC,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(
                                  Icons.email,
                                  color: Colors.white70,
                                ),
                                labelText: "Email",
                                labelStyle: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(15),
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),
                          // Password Field
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.transparent),
                            ),
                            child: TextField(
                              controller: loginPassC,
                              obscureText: !loginShowPassword,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(
                                  Icons.lock,
                                  color: Colors.white70,
                                ),
                                labelText: "Password",
                                labelStyle: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(15),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    loginShowPassword
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    color: Colors.white70,
                                  ),
                                  onPressed: () {
                                    setState(
                                      () => loginShowPassword =
                                          !loginShowPassword,
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 25),
                          if (loginError.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                loginError,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: forgotPassword,
                              child: const Text(
                                'Lupa Password?',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Login Button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [brandAccent, Color(0xFF1E6FD9)],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color.fromARGB(
                                      255,
                                      5,
                                      12,
                                      67,
                                    ).withValues(alpha: 0.18),
                                    blurRadius: 15,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: attemptLogin,
                                  borderRadius: BorderRadius.circular(12),
                                  child: const Center(
                                    child: Text(
                                      "Login",
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: Color.fromARGB(
                                          255,
                                          255,
                                          255,
                                          255,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // REGISTER TAB
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(25),
                      child: Column(
                        children: [
                          const SizedBox(height: 30),
                          // Logo
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color.fromARGB(
                                    255,
                                    5,
                                    12,
                                    67,
                                  ).withValues(alpha: 0.18),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(50),
                              child: Image.asset(
                                "assets/images/icon_juragankost.webp",
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(height: 25),
                          const Text(
                            "Daftar Sebagai Pemilik Kos",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 35),
                          // Full Name
                          Container(
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(
                                255,
                                213,
                                198,
                                198,
                              ).withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.transparent),
                            ),
                            child: Row(
                              children: [
                                const SizedBox(width: 12),
                                const Icon(Icons.person, color: Colors.white70),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    'Pemilik Kos',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Name field
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.transparent),
                            ),
                            child: TextField(
                              controller: regNameC,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(
                                  Icons.person,
                                  color: Colors.white70,
                                ),
                                labelText: "Nama Lengkap",
                                labelStyle: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(15),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Email
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.transparent),
                            ),
                            child: TextField(
                              controller: regEmailC,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(
                                  Icons.email,
                                  color: Colors.white70,
                                ),
                                labelText: "Email",
                                labelStyle: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(15),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Phone
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.transparent),
                            ),
                            child: TextField(
                              controller: regPhoneC,
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(
                                  Icons.phone,
                                  color: Colors.white70,
                                ),
                                labelText: "Nomor HP",
                                labelStyle: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(15),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Password
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.transparent),
                            ),
                            child: TextField(
                              controller: regPassC,
                              obscureText: !regShowPassword,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(
                                  Icons.lock,
                                  color: Colors.white70,
                                ),
                                labelText: "Password",
                                labelStyle: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(15),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    regShowPassword
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    color: Colors.white70,
                                  ),
                                  onPressed: () {
                                    setState(
                                      () => regShowPassword = !regShowPassword,
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Confirm Password
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.transparent),
                            ),
                            child: TextField(
                              controller: regConfirmPassC,
                              obscureText: !regShowConfirmPassword,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(
                                  Icons.lock,
                                  color: Colors.white70,
                                ),
                                labelText: "Konfirmasi Password",
                                labelStyle: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(15),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    regShowConfirmPassword
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    color: Colors.white70,
                                  ),
                                  onPressed: () {
                                    setState(
                                      () => regShowConfirmPassword =
                                          !regShowConfirmPassword,
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // --- KOS DETAILS (header with divider) ---
                          Row(
                            children: [
                              Expanded(
                                child: Divider(
                                  color: Colors.white70.withValues(alpha: 0.35),
                                  thickness: 1,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'KOS DETAIL',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Divider(
                                  color: Colors.white70.withValues(alpha: 0.35),
                                  thickness: 1,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Nama Kos field (restored)
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.transparent),
                            ),
                            child: TextField(
                              controller: regKosNameC,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(
                                  Icons.home,
                                  color: Colors.white70,
                                ),
                                labelText: "Nama Kos",
                                labelStyle: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(15),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.transparent),
                            ),
                            child: TextField(
                              controller: regKosAddressC,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(
                                  Icons.location_on,
                                  color: Colors.white70,
                                ),
                                labelText: "Alamat Kos",
                                labelStyle: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(15),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.transparent),
                            ),
                            child: TextField(
                              controller: regRoomCountC,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(
                                  Icons.list,
                                  color: Colors.white70,
                                ),
                                labelText: "Jumlah Kamar",
                                labelStyle: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(15),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          if (regInfo.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color.fromARGB(
                                    255,
                                    28,
                                    46,
                                    164,
                                  ).withValues(alpha: 0.5),
                                ),
                              ),
                              child: Text(
                                regInfo,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          const SizedBox(height: 20),
                          // Register Button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [brandAccent, Color(0xFF1E6FD9)],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color.fromARGB(
                                      255,
                                      10,
                                      29,
                                      105,
                                    ).withValues(alpha: 0.2),
                                    blurRadius: 15,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: register,
                                  borderRadius: BorderRadius.circular(12),
                                  child: const Center(
                                    child: Text(
                                      "Daftar",
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: Color.fromARGB(
                                          255,
                                          255,
                                          255,
                                          255,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
