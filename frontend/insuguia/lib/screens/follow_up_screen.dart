import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class FollowUpScreen extends StatefulWidget {
  const FollowUpScreen({super.key});

  @override
  State<FollowUpScreen> createState() => _FollowUpScreenState();
}

class _FollowUpScreenState extends State<FollowUpScreen> {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _prescriptions = [];
  bool _loading = true;
  String _userType = '';

  @override
  void initState() {
    super.initState();
    _checkLoginAndLoadData();
  }

  Future<void> _checkLoginAndLoadData() async {
    final ok = await AuthService.instance.requireLogin(context);
    if (!ok) return;

    _userType = AuthService.instance.user?['tipo'] ?? '';
    await _loadPrescriptions();
  }

  Future<void> _loadPrescriptions() async {
    setState(() => _loading = true);

    try {
      if (_userType == 'paciente') {
        final data = await _apiService.getMyPrescriptions(context);
        setState(() => _prescriptions = List<Map<String, dynamic>>.from(data));
      } else {
        final data = await _apiService.getPrescriptions(context);
        setState(() => _prescriptions = List<Map<String, dynamic>>.from(data));
      }
    } catch (e) {
      print('Erro ao carregar prescrições: $e');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _viewPrescription(Map<String, dynamic> prescription) {
    Navigator.pushNamed(
      context,
      '/prescription',
      arguments: {'patientId': prescription['paciente_id']},
    );
  }

  void _viewCalendar(Map<String, dynamic> prescription) {
    Navigator.pushNamed(
      context,
      '/prescription-calendar',
      arguments: {'prescription': prescription},
    );
  }

  Future<void> _deletePrescription(int prescriptionId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: const Text('Tem certeza que deseja resetar esta prescrição?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Resetar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await _apiService.deletePrescription(context, prescriptionId);
      
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Prescrição resetada com sucesso!')),
          );
          _loadPrescriptions();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Erro ao resetar prescrição.')),
          );
        }
      }
    }
  }

  String _formatTDD(dynamic tddValue) {
    if (tddValue == null) return '--';
    try {
      final tdd = double.tryParse(tddValue.toString());
      return tdd?.toStringAsFixed(1) ?? '--';
    } catch (e) {
      return '--';
    }
  }

  Widget _prescriptionCard(Map<String, dynamic> prescription) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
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
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.medical_services,
                  color: Colors.blue.shade800,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prescription['paciente_nome'] ?? 'Paciente',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0D1B2A),
                      ),
                    ),
                    Text(
                      'Médico: ${prescription['medico_nome'] ?? '--'}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              if (_userType == 'medico')
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _deletePrescription(prescription['id']),
                ),
            ],
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _prescriptionDataItem('Basal', '${prescription['dose_basal'] ?? '--'} UI'),
                _prescriptionDataItem('Prandial', '${prescription['dose_prandial'] ?? '--'} UI'),
                _prescriptionDataItem('TDD', '${_formatTDD(prescription['tdd_calculado'])} UI'),
              ],
            ),
          ),

          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _viewPrescription(prescription),
                  icon: const Icon(Icons.description, size: 18),
                  label: const Text('Ver Prescrição'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.blue.shade800,
                    side: BorderSide(color: Colors.blue.shade800),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _viewCalendar(prescription),
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: const Text('Calendário'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _prescriptionDataItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF6B7280),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0D1B2A),
          ),
        ),
      ],
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.medical_services_outlined,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          const Text(
            'Nenhuma prescrição encontrada',
            style: TextStyle(
              fontSize: 18,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _userType == 'paciente' 
              ? 'Sua prescrição ainda não foi cadastrada.'
              : 'Nenhum paciente possui prescrição ativa.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF9CA3AF),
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
        title: Text(
          _userType == 'paciente' ? 'Minha Prescrição' : 'Acompanhamento',
          style: const TextStyle(
            color: Color(0xFF0D1B2A),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF0D1B2A)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPrescriptions,
          ),
        ],
      ),

      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF1E3A8A)),
            )
          : _prescriptions.isEmpty
              ? _emptyState()
              : RefreshIndicator(
                  onRefresh: _loadPrescriptions,
                  color: Colors.blue.shade800,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _prescriptions.length,
                    itemBuilder: (context, index) {
                      return _prescriptionCard(_prescriptions[index]);
                    },
                  ),
                ),
    );
  }
}