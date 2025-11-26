import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool loggedIn = false;
  String? userName;
  String? userType;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final auth = AuthService.instance;

    final stillValid = await auth.refreshUser();

    if (!auth.isLoggedIn || !stillValid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/login');
      });
      return;
    }

    setState(() {
      loggedIn = true;
      userName = auth.user?['nome'] ?? "Usuário";
      userType = auth.user?['tipo'] ?? "paciente";
    });
  }


  List<Map<String, dynamic>> _menuOptions() {
    final List<Map<String, dynamic>> menu = [];

    if (userType == 'medico') {
      menu.addAll([
        {
          'label': 'Cadastrar Paciente',
          'icon': Icons.person_add,
          'route': '/patient-form',
        },
        {
          'label': 'Lista de Pacientes',
          'icon': Icons.list_alt,
          'route': '/patient-list',
        },
        {
          'label': 'Calcular Prescrição',
          'icon': Icons.calculate,
          'route': '/insulin-calculation',
        },
        {
          'label': 'Acompanhamento',
          'icon': Icons.health_and_safety,
          'route': '/follow-up',
        },
      ]);
    }

    if (userType == 'enfermeiro') {
      menu.addAll([
        {
          'label': 'Lista de Pacientes',
          'icon': Icons.list_alt,
          'route': '/patient-list',
        },
        {
          'label': 'Acompanhamento',
          'icon': Icons.health_and_safety,
          'route': '/follow-up',
        },
      ]);
    }

    if (userType == 'paciente') {
      menu.addAll([
        {
          'label': 'Minha Prescrição',
          'icon': Icons.favorite,
          'route': '/follow-up',
        },
        {
          'label': 'Sobre o InsuGuia',
          'icon': Icons.info_outline,
          'route': '/about',
        },
      ]);
    }

    return menu;
  }

  Widget _buildMenuCard(String label, IconData icon, String route) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white,
              Colors.grey.shade100,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 12,
              offset: const Offset(0, 6),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 46, color: Colors.blue.shade900),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1C1C1C),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!loggedIn) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final menu = _menuOptions();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),

      appBar: AppBar(
        title: const Text(
          'InsuGuia Mobile',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF0D1B2A),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 2,
        shadowColor: Colors.black12,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.account_circle, color: Colors.blue.shade900, size: 28),
            onPressed: () async {
              await Navigator.pushNamed(context, '/profile');
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(22.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Olá, ${userName ?? ''}",
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0D1B2A),
              ),
            ),

            Text(
              userType == 'medico'
                  ? "Acesso Médico"
                  : userType == 'enfermeiro'
                      ? "Acesso Enfermeiro"
                      : "Acesso Paciente",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
              ),
            ),

            const SizedBox(height: 28),

            Expanded(
              child: GridView.builder(
                itemCount: menu.length,
                padding: const EdgeInsets.only(bottom: 12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 18,
                  mainAxisSpacing: 18,
                ),
                itemBuilder: (context, index) {
                  final item = menu[index];
                  return _buildMenuCard(
                    item['label'],
                    item['icon'],
                    item['route'],
                  );
                },
              ),
            ),

            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 4),
                child: Text(
                  "Versão 1.0.0  •  Protótipo acadêmico",
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}