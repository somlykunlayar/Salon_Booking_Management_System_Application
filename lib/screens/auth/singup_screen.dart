import 'package:flutter/material.dart';
import 'package:final_salon_booking_system/models/user_model.dart';
import 'package:final_salon_booking_system/screens/auth/login_sreen.dart';
import 'package:final_salon_booking_system/services/user_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _employeeCodeController = TextEditingController();

  String _role = "customer";
  bool _isLoading = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserService _userService = UserService();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _employeeCodeController.dispose();
    super.dispose();
  }

  bool isValidEmail(String email) {
    final RegExp regex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return regex.hasMatch(email.trim());
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final employeeCode = _employeeCodeController.text.trim();

    try {
      final isNameExists = await _userService.isNameTaken(name);
      final isEmailOrPhoneExists = await _userService.isEmailOrPhoneTaken(email, phone);

      if (isNameExists) {
        _showMessage("ຊື່ນີ້ຖືກໃຊ້ງານແລ້ວ");
        setState(() => _isLoading = false);
        return;
      }

      if (isEmailOrPhoneExists) {
        _showMessage("ອີເມວຫຼືເບີໂທນີ້ຖືກໃຊ້ແລ້ວ");
        setState(() => _isLoading = false);
        return;
      }

      if (_role == "employee") {
        final isValid = await _userService.isValidEmployeeCode(employeeCode);
        if (!isValid) {
          _showMessage("ລະຫັດພະນັກງານບໍ່ຖືກ");
          setState(() => _isLoading = false);
          return;
        }
      }

      final userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);

      final newUser = UserModel(
        id: userCredential.user!.uid,
        name: name,
        phone: phone,
        email: email,
        role: _role,
      );

      await _userService.addUser(newUser);
      _showMessage("ລົງທະບຽນສໍາເລັດ!", success: true);
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        _showMessage("ອີເມວນີ້ຖືກໃຊ້ງານແລ້ວ");
      } else if (e.code == 'invalid-email') {
        _showMessage("ຮູບແບບອີເມວບໍ່ຖືກຕ້ອງ");
      } else if (e.code == 'weak-password') {
        _showMessage("ລະຫັດອ່ອນເກີນໄປ");
      } else {
        _showMessage("ລົງທະບຽນບໍ່ສໍາເລັດ: ${e.message}");
      }
    } catch (e) {
      _showMessage("ເກີດຄວາມຜິດພາດ: ${e.toString()}");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.pinkAccent,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String label, IconData icon, Color iconColor) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: iconColor),
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Colors.pink[50],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text("ລົງທະບຽນ"),
        backgroundColor: Colors.pink[200],
      ),
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 5,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: ListView(
                shrinkWrap: true,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: _buildInputDecoration("ຊື່", Icons.person, Colors.blue[300]!),
                    validator: (v) => v!.trim().isEmpty ? "ກະລຸນາປ້ອນຊື່" : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _phoneController,
                    decoration: _buildInputDecoration("ເບີໂທ", Icons.phone, Colors.blue[300]!),
                    keyboardType: TextInputType.phone,
                    validator: (v) => v!.trim().isEmpty ? "ກະລຸນາປ້ອນເບີ" : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _emailController,
                    decoration: _buildInputDecoration("ອີເມວ", Icons.email, Colors.blue[300]!),
                    validator: (v) => isValidEmail(v!) ? null : "ອີເມວບໍ່ຖືກ",
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _passwordController,
                    decoration: _buildInputDecoration("ລະຫັດຜ່ານ", Icons.lock, Colors.blue[300]!),
                    obscureText: true,
                    validator: (v) => v!.length < 6 ? "ຕ້ອງມີ 6 ຕົວຂຶ້ນໄປ" : null,
                  ),
                  const SizedBox(height: 20),
                  Text("ເລືອກບົດບາດ:", style: GoogleFonts.prompt(fontSize: 16, fontWeight: FontWeight.w600)),
                  RadioListTile(
                    title: const Text("ລູກຄ້າ"),
                    value: "customer",
                    groupValue: _role,
                    onChanged: (v) => setState(() => _role = v.toString()),
                  ),
                  RadioListTile(
                    title: const Text("ພະນັກງານ"),
                    value: "employee",
                    groupValue: _role,
                    onChanged: (v) => setState(() => _role = v.toString()),
                  ),
                  if (_role == "employee")
                    TextFormField(
                      controller: _employeeCodeController,
                      decoration: _buildInputDecoration("ລະຫັດພະນັກງານ", Icons.badge, Colors.blue[300]!),
                      validator: (v) => (_role == "employee" && (v == null || v.isEmpty)) ? "ກະລຸນາປ້ອນລະຫັດ" : null,
                    ),
                  const SizedBox(height: 20),
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : Container(
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            gradient: LinearGradient(
                              colors: [Colors.pink[300]!, Colors.blue[200]!],
                            ),
                          ),
                          child: InkWell(
                            onTap: _signUp,
                            child: const Center(
                              child: Text(
                                "ລົງທະບຽນ",
                                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                    child: const Text("ມີບັນຊີແລ້ວ? ກົດເພື່ອເຂົ້າສູ່ລະບົບ"),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
