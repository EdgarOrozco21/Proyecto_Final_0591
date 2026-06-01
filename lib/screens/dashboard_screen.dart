import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/gasto_service.dart';
import '../utils/currency_formatter.dart';
import 'ingresos_crud_screen.dart';
import 'gastos_crud_screen.dart';
import 'presupuesto_screen.dart';
import 'perfil_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  final AuthService _authService = AuthService();

  // We will keep a controller or key to communicate tab switches
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      _DashboardHome(
        authService: _authService,
        onNavigateToTab: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
      const GastosCrudScreen(),
      const IngresosCrudScreen(),
      const PerfilScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFE0E0E0), // Grey background for nav bar as in screenshot
          border: Border(
            top: BorderSide(color: Colors.grey.shade400, width: 0.5),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: const Color(0xFFE0E0E0),
          selectedItemColor: Colors.blue.shade800,
          unselectedItemColor: Colors.black87,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 11),
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Inicio',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.wysiwyg_outlined), // Looks like dollar banknotes/list
              activeIcon: Icon(Icons.wysiwyg),
              label: 'Gastos',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.monetization_on_outlined), // Income/dollar icon
              activeIcon: Icon(Icons.monetization_on),
              label: 'Ingresos',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// VISTA DE INICIO (TAB 0)
// ============================================================
class _DashboardHome extends StatelessWidget {
  final AuthService authService;
  final Function(int) onNavigateToTab;

  const _DashboardHome({
    required this.authService,
    required this.onNavigateToTab,
  });

  @override
  Widget build(BuildContext context) {
    final uid = authService.currentUid;
    if (uid == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      });
      return const SizedBox.shrink();
    }

    final gastoSvc = GastoService();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Top Header matching the screenshot
          Container(
            width: double.infinity,
            height: MediaQuery.of(context).size.height * 0.42,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF006080), // Deep blue-cyan gradient matching the screenshot
                  Color(0xFF00A3CC), // Lighter blue-cyan
                  Colors.white,
                ],
                stops: [0.0, 0.75, 1.0],
              ),
            ),
            child: SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text(
                    'Resumen Mensual',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      fontFamily: 'serif',
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Total Gastado Card matching the screenshot
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    child: Card(
                      color: const Color(0xFFE0E0E0), // Grey background for cards
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                        child: Column(
                          children: [
                            const Text(
                              'Total gastado del mes',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                                fontFamily: 'serif',
                              ),
                            ),
                            const SizedBox(height: 12),
                            StreamBuilder<double>(
                              stream: gastoSvc.obtenerTotalGastos(uid),
                              builder: (context, snapshot) {
                                final total = snapshot.data ?? 0.0;
                                return Text(
                                  CurrencyFormatter.formatMonto(total),
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // Menu Buttons matching screenshot style
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 8),
              child: Column(
                children: [
                  // Button: Agregar gasto
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        // Switch to Gastos tab and open add dialog if possible,
                        // or we can push GastosCrudScreen with openAddDialog: true
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const GastosCrudScreen(openAddDialog: true),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE0E0E0),
                        foregroundColor: Colors.black87,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: const Text(
                        'Agregar gasto',
                        style: TextStyle(
                          fontSize: 15,
                          fontFamily: 'serif',
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Button: Ver gasto
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        // Switch to Gastos tab
                        onNavigateToTab(1);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE0E0E0),
                        foregroundColor: Colors.black87,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: const Text(
                        'Ver gasto',
                        style: TextStyle(
                          fontSize: 15,
                          fontFamily: 'serif',
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Button: Presupuestos
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const PresupuestoScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE0E0E0),
                        foregroundColor: Colors.black87,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: const Text(
                        'Presupuestos',
                        style: TextStyle(
                          fontSize: 15,
                          fontFamily: 'serif',
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
