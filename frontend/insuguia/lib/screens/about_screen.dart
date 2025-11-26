import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final ok = await AuthService.instance.requireLogin(context);
    if (!ok) return; 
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
          'Sobre o InsuGuia',
          style: TextStyle(
            color: Color(0xFF0D1B2A),
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF0D1B2A)),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.medical_services_outlined,
                        size: 36,
                        color: Colors.blue.shade900,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        "InsuGuia Mobile",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0D1B2A),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'O InsuGuia Mobile é um protótipo acadêmico desenvolvido para auxiliar '
                    'profissionais de saúde no acompanhamento de pacientes que fazem uso de insulina.',
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.45,
                      color: Color(0xFF1B263B),
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'O aplicativo permite:\n'
                    '• Cadastro de pacientes\n'
                    '• Registro de dados clínicos\n'
                    '• Acompanhamento diário da evolução\n'
                    '• Apoio à decisão clínica baseada em protocolos',
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.55,
                      color: Color(0xFF1B263B),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Informações da Versão",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0D1B2A),
                    ),
                  ),

                  SizedBox(height: 16),

                  Text(
                    "Versão: 1.0.0\n"
                    "Desenvolvido como parte de um projeto acadêmico do curso de Sistemas de Informação.\n",
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: Color(0xFF1B263B),
                    ),
                  ),

                  SizedBox(height: 12),

                  Text(
                    "Aviso Importante:",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0D1B2A),
                    ),
                  ),

                  SizedBox(height: 6),

                  Text(
                    "Este aplicativo não substitui a orientação de profissionais "
                    "da saúde. Todos os dados possuem caráter educativo e acadêmico.",
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.45,
                      color: Color(0xFF1B263B),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
