import 'package:flutter/material.dart';

class PrescriptionCalendarScreen extends StatefulWidget {
  final Map<String, dynamic>? prescription;
  final Map<String, dynamic>? patient;

  const PrescriptionCalendarScreen({super.key, this.prescription, this.patient});

  @override
  State<PrescriptionCalendarScreen> createState() => _PrescriptionCalendarScreenState();
}

class _PrescriptionCalendarScreenState extends State<PrescriptionCalendarScreen> {
  final List<Map<String, dynamic>> _dailySchedule = [];

  @override
  void initState() {
    super.initState();
    _generateSchedule();
  }

  void _generateSchedule() {
    final basalDose = widget.prescription?['dose_basal'] ?? 0;
    final prandialDose = widget.prescription?['dose_prandial'] ?? 0;

    _dailySchedule.addAll([
      {
        'time': '06:00',
        'title': 'Insulina Basal',
        'dose': '$basalDose UI',
        'type': 'basal',
        'icon': Icons.nightlight_round,
      },
      {
        'time': '08:00',
        'title': 'Café da Manhã',
        'subtitle': 'Aplicar insulina prandial',
        'dose': '$prandialDose UI',
        'type': 'prandial',
        'icon': Icons.breakfast_dining,
      },
      {
        'time': '12:00',
        'title': 'Almoço',
        'subtitle': 'Aplicar insulina prandial',
        'dose': '$prandialDose UI',
        'type': 'prandial',
        'icon': Icons.lunch_dining,
      },
      {
        'time': '18:00',
        'title': 'Jantar',
        'subtitle': 'Aplicar insulina prandial',
        'dose': '$prandialDose UI',
        'type': 'prandial',
        'icon': Icons.dinner_dining,
      },
      {
        'time': '22:00',
        'title': 'Verificação Noturna',
        'subtitle': 'Aplicar correção se necessário',
        'dose': 'Ver protocolo',
        'type': 'correction',
        'icon': Icons.bedtime,
      },
    ]);
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'basal':
        return Colors.blue.shade700;
      case 'prandial':
        return Colors.green.shade700;
      case 'correction':
        return Colors.orange.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  Widget _scheduleItem(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: _getTypeColor(item['type']).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              item['icon'],
              color: _getTypeColor(item['type']),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['time'],
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6B7280),
                  ),
                ),
                Text(
                  item['title'],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0D1B2A),
                  ),
                ),
                if (item['subtitle'] != null)
                  Text(
                    item['subtitle'],
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B7280),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _getTypeColor(item['type']).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              item['dose'],
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _getTypeColor(item['type']),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _protocolCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📋 Protocolo de Correção às 22h',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF92400E),
            ),
          ),
          const SizedBox(height: 8),
          _protocolItem('Glicemia < 100 mg/dL', 'Oferecer lanche'),
          _protocolItem('Glicemia 100-250 mg/dL', 'Não aplicar insulina'),
          _protocolItem('Glicemia 251-350 mg/dL', 'Aplicar 2 UI'),
          _protocolItem('Glicemia > 350 mg/dL', 'Aplicar 4 UI'),
        ],
      ),
    );
  }

  Widget _protocolItem(String condition, String action) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 6, right: 8),
            decoration: const BoxDecoration(
              color: Color(0xFF92400E),
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF374151),
                ),
                children: [
                  TextSpan(
                    text: '$condition: ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: action),
                ],
              ),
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
          'Calendário de Aplicação',
          style: TextStyle(
            color: Color(0xFF0D1B2A),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF0D1B2A)),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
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
              child: Row(
                children: [
                  Icon(Icons.calendar_today, color: Colors.blue.shade900),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.patient?['nome'] ?? 'Paciente',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0D1B2A),
                          ),
                        ),
                        Text(
                          'Visualização Diária - ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                          style: const TextStyle(
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _LegendItem(color: Colors.blue, text: 'Basal'),
                  _LegendItem(color: Colors.green, text: 'Prandial'),
                  _LegendItem(color: Colors.orange, text: 'Correção'),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              '📅 Cronograma do Dia',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0D1B2A),
              ),
            ),

            const SizedBox(height: 12),

            Column(
              children: _dailySchedule.map(_scheduleItem).toList(),
            ),

            const SizedBox(height: 20),

            _protocolCard(),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String text;

  const _LegendItem({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
      ],
    );
  }
}