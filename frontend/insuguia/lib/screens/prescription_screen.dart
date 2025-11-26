import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class PrescriptionScreen extends StatefulWidget {
  final int? patientId; 

  const PrescriptionScreen({super.key, this.patientId});

  @override
  State<PrescriptionScreen> createState() => _PrescriptionScreenState();
}

class _PrescriptionScreenState extends State<PrescriptionScreen> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _prescription;
  Map<String, dynamic>? _patient;
  bool _loading = true;

  String _formatTDD(dynamic tddValue) {
    if (tddValue == null) return '--';
    try {
      final tdd = double.tryParse(tddValue.toString());
      return tdd?.toStringAsFixed(1) ?? '--';
    } catch (e) {
      return '--';
    }
  }

  @override
  void initState() {
    super.initState();
    _loadPrescription();
  }

  Future<void> _loadPrescription() async {
    final ok = await AuthService.instance.requireLogin(context);
    if (!ok) return;

    setState(() => _loading = true);

    try {
      if (widget.patientId != null) {
        _prescription = await _apiService.getPatientPrescription(context, widget.patientId!);
        _patient = await _apiService.getPacienteById(context, widget.patientId!);
      } else {
        final prescriptions = await _apiService.getMyPrescriptions(context);
        if (prescriptions.isNotEmpty) {
          _prescription = prescriptions.first;
          _patient = await _apiService.getPacienteById(context, _prescription!['paciente_id']);
        }
      }
    } catch (e) {
      print('Erro ao carregar prescrição: $e');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Widget _infoCard(String title, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0D1B2A),
            ),
          ),
        ],
      ),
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
          'Prescrição Médica',
          style: TextStyle(
            color: Color(0xFF0D1B2A),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF0D1B2A)),
        actions: [
          if (_prescription != null)
            IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: () {
                Navigator.pushNamed(
                  context, 
                  '/prescription-calendar',
                  arguments: {'prescription': _prescription, 'patient': _patient}
                );
              },
            ),
        ],
      ),

      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF1E3A8A)),
            )
          : _prescription == null
              ? const Center(
                  child: Text(
                    'Nenhuma prescrição encontrada.',
                    style: TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
                  ),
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
                            Row(
                              children: [
                                Icon(Icons.person, color: Colors.blue.shade900),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _patient?['nome'] ?? 'Paciente',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0D1B2A),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Idade: ${_patient?['idade'] ?? '--'} anos',
                                    style: const TextStyle(color: Color(0xFF6B7280)),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    'Peso: ${_patient?['peso'] ?? '--'} kg',
                                    style: const TextStyle(color: Color(0xFF6B7280)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '📊 Cálculos Realizados',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1E3A8A),
                              ),
                            ),
                            const SizedBox(height: 12),
                            _infoCard('Dose Diária Total (TDD)', '${_formatTDD(_prescription!['tdd_calculado'])} UI'),
                            _infoCard('Perfil de Sensibilidade', _prescription!['perfil_sensibilidade'] ?? '--'),
                            _infoCard('Fator de Correção', '1 UI reduz ${_prescription!['fator_correcao'] ?? '--'} mg/dL'),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '💊 Prescrição de Insulina',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0D1B2A),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _infoCard('Insulina Basal', '${_prescription!['dose_basal'] ?? '--'} UI às 08:00'),
                            _infoCard('Insulina Prandial', '${_prescription!['dose_prandial'] ?? '--'} UI antes das refeições'),
                            _infoCard('Dispositivo', _prescription!['dispositivo'] == '1_unidade' ? '1/1 Unidade' : '2/2 Unidades'),
                            _infoCard('Tipo de Dieta', _getDietTypeLabel(_prescription!['dieta_tipo'])),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.green.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '📋 Instruções',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF166534),
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildInstructionItem('Correção de Hiperglicemia', '(Glicemia atual - 100) ÷ ${_prescription!['fator_correcao'] ?? '--'} = UI adicional'),
                            _buildInstructionItem('Horário das 22h', _get22hProtocol()),
                            _buildInstructionItem('Observações', _prescription!['observacoes'] ?? 'Sem observações adicionais'),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
    );
  }

  Widget _buildInstructionItem(String title, String description) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  String _getDietTypeLabel(String? dietType) {
    switch (dietType) {
      case 'oral_boa': return 'Oral - Boa Aceitação';
      case 'oral_ma': return 'Oral - Má Aceitação';
      case 'enteral': return 'Dieta Enteral';
      case 'npo': return 'Jejum (NPO)';
      default: return '--';
    }
  }

  String _get22hProtocol() {
    return 'Glicemia < 100: Oferecer lanche\n'
           '100-250: Não aplicar\n'
           '251-350: 2 UI\n'
           '> 350: 4 UI';
  }
}