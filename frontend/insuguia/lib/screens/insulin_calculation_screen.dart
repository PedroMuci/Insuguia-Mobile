import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class InsulinCalculationScreen extends StatefulWidget {
  const InsulinCalculationScreen({super.key});

  @override
  State<InsulinCalculationScreen> createState() => _InsulinCalculationScreenState();
}

class _InsulinCalculationScreenState extends State<InsulinCalculationScreen> {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _pacientes = [];
  Map<String, dynamic>? _pacienteSelecionado;
  bool _carregandoPacientes = true;
  bool _calculando = false;

  String _perfilSensibilidade = 'usual';
  String _dietaTipo = 'oral_boa';
  String _dispositivo = '1_unidade';

  @override
  void initState() {
    super.initState();
    _verificarPermissaoECarregarPacientes();
  }

  Future<void> _verificarPermissaoECarregarPacientes() async {
    final ok = await AuthService.instance.requireLogin(context);
    if (!ok) return;

    if (AuthService.instance.user?['tipo'] != 'medico') {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Acesso permitido apenas para médicos.')),
        );
        Navigator.pop(context);
      }
      return;
    }

    _carregarPacientes();
  }

  Future<void> _carregarPacientes() async {
    setState(() => _carregandoPacientes = true);

    final data = await _apiService.getPacientes(context);
    if (!mounted) return;

    setState(() {
      _pacientes = List<Map<String, dynamic>>.from(data);
      _carregandoPacientes = false;
    });
  }

  Future<void> _calcularPrescricao() async {
    if (_pacienteSelecionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione um paciente.')),
      );
      return;
    }

    setState(() => _calculando = true);

    final payload = {
      'perfil_sensibilidade': _perfilSensibilidade,
      'dieta_tipo': _dietaTipo,
      'dispositivo': _dispositivo,
    };

    try {
      final response = await _apiService.calculatePrescription(
        context, 
        _pacienteSelecionado!['id'], 
        payload
      );

      if (!mounted) return;

      if (response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? 'Prescrição calculada com sucesso!')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? 'Erro ao calcular prescrição.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _calculando = false);
      }
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Colors.white,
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
          'Calcular Prescrição',
          style: TextStyle(
            color: Color(0xFF0D1B2A),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF0D1B2A)),
      ),

      body: _carregandoPacientes
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF1E3A8A)),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        DropdownButtonFormField<Map<String, dynamic>>(
                          value: _pacienteSelecionado,
                          decoration: _inputDecoration('Selecionar Paciente'),
                          items: _pacientes.map((paciente) {
                            return DropdownMenuItem(
                              value: paciente,
                              child: Text(paciente['nome'] ?? 'Sem nome'),
                            );
                          }).toList(),
                          onChanged: (paciente) {
                            setState(() => _pacienteSelecionado = paciente);
                          },
                        ),

                        const SizedBox(height: 20),

                        DropdownButtonFormField<String>(
                          value: _perfilSensibilidade,
                          decoration: _inputDecoration('Perfil de Sensibilidade'),
                          items: const [
                            DropdownMenuItem(value: 'sensivel', child: Text('Sensível')),
                            DropdownMenuItem(value: 'usual', child: Text('Usual')),
                            DropdownMenuItem(value: 'resistente', child: Text('Resistente')),
                          ],
                          onChanged: (value) => setState(() => _perfilSensibilidade = value!),
                        ),

                        const SizedBox(height: 20),

                        DropdownButtonFormField<String>(
                          value: _dietaTipo,
                          decoration: _inputDecoration('Tipo de Dieta'),
                          items: const [
                            DropdownMenuItem(value: 'oral_boa', child: Text('Oral - Boa Aceitação')),
                            DropdownMenuItem(value: 'oral_ma', child: Text('Oral - Má Aceitação')),
                            DropdownMenuItem(value: 'enteral', child: Text('Enteral')),
                            DropdownMenuItem(value: 'npo', child: Text('NPO (Jejum)')),
                          ],
                          onChanged: (value) => setState(() => _dietaTipo = value!),
                        ),

                        const SizedBox(height: 20),

                        DropdownButtonFormField<String>(
                          value: _dispositivo,
                          decoration: _inputDecoration('Dispositivo de Aplicação'),
                          items: const [
                            DropdownMenuItem(value: '1_unidade', child: Text('1/1 Unidade (Preciso)')),
                            DropdownMenuItem(value: '2_unidades', child: Text('2/2 Unidades (Hospitalar)')),
                          ],
                          onChanged: (value) => setState(() => _dispositivo = value!),
                        ),

                        const SizedBox(height: 30),

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _calculando ? null : _calcularPrescricao,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade900,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _calculando
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text(
                                    'Calcular Prescrição',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ℹ️ Como funciona:',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '• O sistema calcula automaticamente a Dose Diária Total (TDD)\n'
                          '• Distribui entre insulina basal e prandial\n'
                          '• Ajusta doses conforme o dispositivo selecionado\n'
                          '• Gera fator de correção para hiperglicemias',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF374151),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}