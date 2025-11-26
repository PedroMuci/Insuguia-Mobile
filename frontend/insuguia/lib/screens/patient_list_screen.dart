import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class PatientListScreen extends StatefulWidget {
  const PatientListScreen({super.key});

  @override
  State<PatientListScreen> createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen> {
  List<Map<String, dynamic>> pacientes = [];
  bool carregando = true;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final ok = await AuthService.instance.requireLogin(context);
      if (!ok) return;
      _carregarPacientes();
    });
  }

  Future<void> _carregarPacientes() async {
    setState(() => carregando = true);

    final data = await ApiService().getPacientes(context);
    if (!mounted) return;

    setState(() {
      pacientes = List<Map<String, dynamic>>.from(data);
      carregando = false;
    });
  }

  Future<void> _excluirPaciente(int id) async {
    final sucesso = await ApiService().deletePaciente(context, id);

    if (!mounted) return;

    if (sucesso) {
      _carregarPacientes();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paciente removido com sucesso!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao excluir paciente.')),
      );
    }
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
          'Lista de Pacientes',
          style: TextStyle(
            color: Color(0xFF0D1B2A),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),

      body: carregando
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF1E3A8A)),
            )
          : pacientes.isEmpty
              ? const Center(
                  child: Text(
                    'Nenhum paciente cadastrado ainda.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _carregarPacientes,
                  color: Colors.blue.shade800,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: pacientes.length,
                    itemBuilder: (context, index) {
                      final p = pacientes[index];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: Colors.blue.shade900,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.person,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p['nome']?.toString() ?? 'Sem nome',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0D1B2A),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Idade: ${p['idade']?.toString() ?? '-'}  |  Sexo: ${p['sexo']?.toString() ?? '-'}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF4B5563),
                                    ),
                                  ),
                                  if (p['peso'] != null || p['altura'] != null)
                                    const SizedBox(height: 2),
                                  if (p['peso'] != null || p['altura'] != null)
                                    Text(
                                      '${p['peso'] != null ? 'Peso: ${p['peso']} kg' : ''}${p['peso'] != null && p['altura'] != null ? ' | ' : ''}${p['altura'] != null ? 'Altura: ${p['altura']} cm' : ''}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF6B7280),
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            if (p['id'] != null)
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.red, size: 28),
                                onPressed: () => _excluirPaciente(p['id']),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}