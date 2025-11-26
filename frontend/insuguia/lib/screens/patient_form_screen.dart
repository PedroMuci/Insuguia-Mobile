import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class PatientFormScreen extends StatefulWidget {
  const PatientFormScreen({super.key});

  @override
  State<PatientFormScreen> createState() => _PatientFormScreenState();
}

class _PatientFormScreenState extends State<PatientFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _creatinineController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  bool _usoCorticoide = false;
  String _dispositivo = '1/1 unidade';
  String _sexoSelecionado = 'Masculino';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AuthService.instance.requireLogin(context);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _creatinineController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  bool _validateEmailFormat(String email) {
    final idx = email.indexOf('@');
    if (idx <= 0) return false;
    final domain = email.substring(idx + 1);
    return domain.contains('.') && !domain.startsWith('.') && !domain.endsWith('.');
  }

  Future<void> _salvarPaciente() async {
    final ok = await AuthService.instance.requireLogin(context);
    if (!ok) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final idade = int.tryParse(_ageController.text);
    final peso = double.tryParse(_weightController.text);
    final altura = double.tryParse(_heightController.text);
    final creatinina = _creatinineController.text.isNotEmpty
        ? double.tryParse(_creatinineController.text)
        : null;

    if (idade == null || peso == null || altura == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Verifique os valores numéricos digitados.')),
        );
      }
      setState(() => _saving = false);
      return;
    }

    final nome = _nameController.text.trim();
    final email = _emailController.text.trim();
    if (email.isEmpty || !_validateEmailFormat(email)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('E-mail inválido.')));
      setState(() => _saving = false);
      return;
    }

    final Map<String, dynamic> payload = {
      'nome': nome,
      'email': email,
      'sexo': _sexoSelecionado,
      'idade': idade,
      'peso': peso,
      'altura': altura,
      'creatinina': creatinina,
      'local_internacao': _locationController.text,
      'uso_corticoide': _usoCorticoide ? 1 : 0,
      'dispositivo': _dispositivo,
    };

    final res = await _apiService.createPaciente(context, payload);

    if (!mounted) return;
    setState(() => _saving = false);

    if (res['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message'] ?? 'Paciente cadastrado com sucesso!')),
      );
      Navigator.pop(context);
    } else {
      final msg = res['message'] ?? 'Falha ao cadastrar paciente.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  InputDecoration _fieldDecoration(String label, {Widget? prefix}) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      filled: true,
      fillColor: Colors.white,
      prefixIcon: prefix,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 2,
        shadowColor: Colors.black12,
        title: const Text(
          'Cadastro de Paciente',
          style: TextStyle(
            color: Color(0xFF0D1B2A),
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF0D1B2A)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
                ),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: _fieldDecoration('Nome completo'),
                      validator: (v) => (v == null || v.isEmpty) ? 'Informe o nome' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emailController,
                      decoration: _fieldDecoration('E-mail', prefix: const Icon(Icons.email_outlined)),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Informe o e-mail';
                        if (!_validateEmailFormat(v.trim())) return 'E-mail inválido';
                        return null;
                      },
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _sexoSelecionado,
                      decoration: _fieldDecoration('Sexo'),
                      items: const [
                        DropdownMenuItem(value: 'Masculino', child: Text('Masculino')),
                        DropdownMenuItem(value: 'Feminino', child: Text('Feminino')),
                        DropdownMenuItem(value: 'Outro', child: Text('Outro')),
                      ],
                      onChanged: (v) => setState(() => _sexoSelecionado = v!),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _ageController,
                      decoration: _fieldDecoration('Idade'),
                      keyboardType: TextInputType.number,
                      validator: (v) => (v == null || v.isEmpty) ? 'Informe a idade' : null,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
                ),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _weightController,
                      decoration: _fieldDecoration('Peso (kg)'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) => (v == null || v.isEmpty) ? 'Informe o peso' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _heightController,
                      decoration: _fieldDecoration('Altura (cm)'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) => (v == null || v.isEmpty) ? 'Informe a altura' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _creatinineController,
                            decoration: _fieldDecoration('Creatinina (mg/dL)'),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.info_outline),
                          onPressed: () => _mostrarInfo(
                            'Creatinina',
                            'Usada para avaliar a função renal e calcular TFG.',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _locationController,
                            decoration: _fieldDecoration('Local de Internação'),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.info_outline),
                          onPressed: () => _mostrarInfo(
                            'Local de Internação',
                            'Setor onde o paciente está internado (ex: UTI, enfermaria).',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: const Text('Paciente em uso de corticoide?'),
                      value: _usoCorticoide,
                      onChanged: (v) => setState(() => _usoCorticoide = v),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _dispositivo,
                      decoration: _fieldDecoration('Dispositivo de aplicação'),
                      items: const [
                        DropdownMenuItem(value: '1/1 unidade', child: Text('1/1 unidade')),
                        DropdownMenuItem(value: '2/2 unidades', child: Text('2/2 unidades')),
                      ],
                      onChanged: (v) => setState(() => _dispositivo = v!),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _saving ? null : _salvarPaciente,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade900,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _saving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Salvar Cadastro', style: TextStyle(fontSize: 17)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarInfo(String titulo, String mensagem) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: Text(mensagem),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fechar')),
        ],
      ),
    );
  }
}