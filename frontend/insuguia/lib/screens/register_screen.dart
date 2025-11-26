import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtl = TextEditingController();
  final _emailCtl = TextEditingController();
  final _passCtl = TextEditingController();
  final _confirmCtl = TextEditingController();
  final _ageCtl = TextEditingController();

  String _sexo = 'Masculino';
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passCtl.text != _confirmCtl.text) {
      setState(() => _error = "Senha e confirmação não conferem.");
      return;
    }

    final idade = int.tryParse(_ageCtl.text) ?? 0;

    setState(() {
      _loading = true;
      _error = null;
    });

    final res = await AuthService.instance.registerAsPatient(
      nome: _nameCtl.text.trim(),
      email: _emailCtl.text.trim(),
      password: _passCtl.text,
      sexo: _sexo,
      idade: idade,
    );

    setState(() => _loading = false);

    if (res['success'] == true) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Conta criada! Faça login."))
      );

      Navigator.pushReplacementNamed(context, '/login');
    } else {
      setState(() => _error = res['message'] ?? "Erro ao registrar");
    }
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _emailCtl.dispose();
    _passCtl.dispose();
    _confirmCtl.dispose();
    _ageCtl.dispose();
    super.dispose();
  }

  InputDecoration _input(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF4B5563)),
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF1E3A8A), width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),

      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 2,
        shadowColor: Colors.black12,
        title: const Text(
          "Criar Conta",
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [

            if (_error != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),

            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),

              child: Form(
                key: _formKey,
                child: Column(
                  children: [

                    TextFormField(
                      controller: _nameCtl,
                      decoration: _input("Nome completo"),
                      validator: (v) =>
                          v == null || v.isEmpty ? "Informe o nome" : null,
                    ),
                    const SizedBox(height: 14),

                    DropdownButtonFormField<String>(
                      value: _sexo,
                      decoration: _input("Sexo"),
                      items: const [
                        DropdownMenuItem(value: "Masculino", child: Text("Masculino")),
                        DropdownMenuItem(value: "Feminino", child: Text("Feminino")),
                        DropdownMenuItem(value: "Outro", child: Text("Outro")),
                      ],
                      onChanged: (v) => setState(() => _sexo = v ?? "Masculino"),
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _ageCtl,
                      decoration: _input("Idade"),
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          v == null || v.isEmpty ? "Informe a idade" : null,
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _emailCtl,
                      decoration: _input("E-mail"),
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) =>
                          v == null || v.isEmpty ? "Informe o e-mail" : null,
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _passCtl,
                      decoration: _input("Senha"),
                      obscureText: true,
                      validator: (v) =>
                          v == null || v.isEmpty ? "Informe a senha" : null,
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _confirmCtl,
                      decoration: _input("Confirmar senha"),
                      obscureText: true,
                      validator: (v) =>
                          v == null || v.isEmpty ? "Confirme a senha" : null,
                    ),

                    const SizedBox(height: 22),

                    ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E3A8A),
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Criar Conta",
                              style: TextStyle(
                                fontSize: 17,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
