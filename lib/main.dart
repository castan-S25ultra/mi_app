import 'package:flutter/material.dart';

void main() {
  runApp(const SistemaReportesApp());
}

// ============================================================================
// COLORES DEL TEMA (SIN .shade EN CONST PARA EVITAR ERRORES DE COMPILACIÓN)
// ============================================================================
class AppColors {
  static const Color primary = Color(0xFF2563EB);
  static const Color primarySoft = Color(0xFFEFF6FF);
  static const Color background = Color(0xFFF8FAFC);
  static const Color border = Color(0xFFE2E8F0);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);

  static const Color urgent = Color(0xFFDC2626);
  static const Color urgentSoft = Color(0xFFFEF2F2);
  static const Color high = Color(0xFFEA580C);
  static const Color highSoft = Color(0xFFFFF7ED);
  static const Color medium = Color(0xFFCA8A04);
  static const Color mediumSoft = Color(0xFFFEFCE8);
  static const Color low = Color(0xFF16A34A);
  static const Color lowSoft = Color(0xFFF0FDF4);
}

// ============================================================================
// MODELO Y ESTADO COMPARTIDO (ALUMNO <-> ADMINISTRADOR)
// ============================================================================
enum PrioridadReporte { baja, media, alta, urgente }

enum EstadoReporte { pendiente, enProceso, resuelto }

class ReporteEscolar {
  final String id;
  final String titulo;
  final String categoria;
  final PrioridadReporte prioridad;
  final String ubicacion;
  final String descripcion;
  final String alumno;
  final String fecha;
  final bool tieneFoto;
  EstadoReporte estado;
  String? respuestaAdmin;

  ReporteEscolar({
    required this.id,
    required this.titulo,
    required this.categoria,
    required this.prioridad,
    required this.ubicacion,
    required this.descripcion,
    required this.alumno,
    required this.fecha,
    this.tieneFoto = true,
    this.estado = EstadoReporte.pendiente,
    this.respuestaAdmin,
  });
}

class ReportesStore extends ChangeNotifier {
  static final ReportesStore instance = ReportesStore._internal();
  ReportesStore._internal();

  final List<ReporteEscolar> _reportes = [
    ReporteEscolar(
      id: 'REP-001',
      titulo: 'PC 08 no enciende',
      categoria: 'Computadoras',
      prioridad: PrioridadReporte.urgente,
      ubicacion: 'Lab. B-204',
      descripcion: 'Al presionar el botón de encendido no da señal ni enciende el monitor.',
      alumno: 'Sofía López',
      fecha: 'hace 2 h',
      estado: EstadoReporte.pendiente,
    ),
    ReporteEscolar(
      id: 'REP-002',
      titulo: 'Wi-Fi intermitente',
      categoria: 'Internet',
      prioridad: PrioridadReporte.alta,
      ubicacion: 'Biblioteca',
      descripcion: 'La conexión se desconecta cada pocos minutos en el área de estudio.',
      alumno: 'Sofía López',
      fecha: 'hace 1 d',
      estado: EstadoReporte.enProceso,
      respuestaAdmin: 'El equipo de redes está revisando el punto de acceso.',
    ),
    ReporteEscolar(
      id: 'REP-003',
      titulo: 'Residuos en laboratorio',
      categoria: 'Limpieza',
      prioridad: PrioridadReporte.media,
      ubicacion: 'Lab. C-101',
      descripcion: 'Hay derrame de líquido y basura cerca de las mesas del fondo.',
      alumno: 'Sofía López',
      fecha: 'hace 3 h',
      estado: EstadoReporte.pendiente,
    ),
    ReporteEscolar(
      id: 'REP-004',
      titulo: 'Silla con asiento roto',
      categoria: 'Mobiliario',
      prioridad: PrioridadReporte.baja,
      ubicacion: 'Salón A-102',
      descripcion: 'Una silla de la tercera fila tiene el respaldo suelto.',
      alumno: 'Mateo Rivera',
      fecha: '15 oct',
      estado: EstadoReporte.resuelto,
      respuestaAdmin: 'Silla reemplazada por intendencia.',
    ),
    ReporteEscolar(
      id: 'REP-005',
      titulo: 'Proyector sin señal HDMI',
      categoria: 'Computadoras',
      prioridad: PrioridadReporte.alta,
      ubicacion: 'Salón A-103',
      descripcion: 'El cable HDMI está dañado y parpadea la imagen.',
      alumno: 'Sofía López',
      fecha: '14 oct',
      estado: EstadoReporte.enProceso,
    ),
    ReporteEscolar(
      id: 'REP-006',
      titulo: 'Falta jabón en sanitarios',
      categoria: 'Limpieza',
      prioridad: PrioridadReporte.media,
      ubicacion: 'Baños C',
      descripcion: 'Los dispensadores están vacíos desde temprano.',
      alumno: 'Camila Torres',
      fecha: '12 oct',
      estado: EstadoReporte.resuelto,
      respuestaAdmin: 'Se reabastecieron los dispensadores.',
    ),
    ReporteEscolar(
      id: 'REP-007',
      titulo: 'Mesa inestable en biblioteca',
      categoria: 'Mobiliario',
      prioridad: PrioridadReporte.baja,
      ubicacion: 'Biblioteca',
      descripcion: 'A la mesa 4 le falta un soporte de goma en una pata.',
      alumno: 'Sofía López',
      fecha: '10 oct',
      estado: EstadoReporte.resuelto,
    ),
    ReporteEscolar(
      id: 'REP-008',
      titulo: 'Teclado con teclas faltantes',
      categoria: 'Computadoras',
      prioridad: PrioridadReporte.media,
      ubicacion: 'Lab. B-204',
      descripcion: 'La PC 12 no tiene tecla Enter ni barra espaciadora.',
      alumno: 'Sofía López',
      fecha: '9 oct',
      estado: EstadoReporte.pendiente,
    ),
    ReporteEscolar(
      id: 'REP-009',
      titulo: 'Sin red en segundo piso',
      categoria: 'Internet',
      prioridad: PrioridadReporte.alta,
      ubicacion: 'Edificio B',
      descripcion: 'No aparece la red institucional en los salones B-201 a B-203.',
      alumno: 'Luis Hernández',
      fecha: '8 oct',
      estado: EstadoReporte.resuelto,
    ),
    ReporteEscolar(
      id: 'REP-010',
      titulo: 'Pizarrón manchado',
      categoria: 'Mobiliario',
      prioridad: PrioridadReporte.baja,
      ubicacion: 'Salón A-102',
      descripcion: 'Se usó marcador permanente y no se puede borrar.',
      alumno: 'Sofía López',
      fecha: '3 oct',
      estado: EstadoReporte.pendiente,
    ),
  ];

  List<ReporteEscolar> get reportes => List.unmodifiable(_reportes);

  int get total => _reportes.length;
  int get pendientes =>
      _reportes.where((r) => r.estado == EstadoReporte.pendiente).length;
  int get enProceso =>
      _reportes.where((r) => r.estado == EstadoReporte.enProceso).length;
  int get resueltos =>
      _reportes.where((r) => r.estado == EstadoReporte.resuelto).length;
  int get urgentesActivos => _reportes
      .where((r) =>
          r.prioridad == PrioridadReporte.urgente &&
          r.estado != EstadoReporte.resuelto)
      .length;

  double get tasaResolucion => total == 0 ? 0 : resueltos / total;

  Map<String, int> get conteoPorCategoria {
    const categorias = ['Computadoras', 'Mobiliario', 'Limpieza', 'Internet'];
    return {
      for (final c in categorias)
        c: _reportes.where((r) => r.categoria == c).length,
    };
  }

  void agregarReporte({
    required String titulo,
    required String categoria,
    required PrioridadReporte prioridad,
    required String ubicacion,
    required String descripcion,
    required bool tieneFoto,
  }) {
    final nuevoId = 'REP-${(_reportes.length + 1).toString().padLeft(3, '0')}';
    _reportes.insert(
      0,
      ReporteEscolar(
        id: nuevoId,
        titulo: titulo,
        categoria: categoria,
        prioridad: prioridad,
        ubicacion: ubicacion,
        descripcion: descripcion,
        alumno: 'Sofía López',
        fecha: 'justo ahora',
        tieneFoto: tieneFoto,
        estado: EstadoReporte.pendiente,
      ),
    );
    notifyListeners();
  }

  void actualizarReporte(String id, EstadoReporte nuevoEstado, String? nota) {
    final index = _reportes.indexWhere((r) => r.id == id);
    if (index != -1) {
      _reportes[index].estado = nuevoEstado;
      if (nota != null && nota.trim().isNotEmpty) {
        _reportes[index].respuestaAdmin = nota.trim();
      }
      notifyListeners();
    }
  }
}

// ============================================================================
// UTILIDADES VISUALES PARA PRIORIDADES, ESTADOS Y CATEGORÍAS
// ============================================================================
String textoPrioridad(PrioridadReporte p) {
  switch (p) {
    case PrioridadReporte.baja:
      return 'Baja';
    case PrioridadReporte.media:
      return 'Media';
    case PrioridadReporte.alta:
      return 'Alta';
    case PrioridadReporte.urgente:
      return 'Urgente';
  }
}

Color colorPrioridad(PrioridadReporte p) {
  switch (p) {
    case PrioridadReporte.baja:
      return AppColors.low;
    case PrioridadReporte.media:
      return AppColors.medium;
    case PrioridadReporte.alta:
      return AppColors.high;
    case PrioridadReporte.urgente:
      return AppColors.urgent;
  }
}

Color fondoPrioridad(PrioridadReporte p) {
  switch (p) {
    case PrioridadReporte.baja:
      return AppColors.lowSoft;
    case PrioridadReporte.media:
      return AppColors.mediumSoft;
    case PrioridadReporte.alta:
      return AppColors.highSoft;
    case PrioridadReporte.urgente:
      return AppColors.urgentSoft;
  }
}

String textoEstado(EstadoReporte e) {
  switch (e) {
    case EstadoReporte.pendiente:
      return 'Pendiente';
    case EstadoReporte.enProceso:
      return 'En proceso';
    case EstadoReporte.resuelto:
      return 'Resuelto';
  }
}

Color colorEstado(EstadoReporte e) {
  switch (e) {
    case EstadoReporte.pendiente:
      return AppColors.high;
    case EstadoReporte.enProceso:
      return AppColors.primary;
    case EstadoReporte.resuelto:
      return AppColors.low;
  }
}

Color fondoEstado(EstadoReporte e) {
  switch (e) {
    case EstadoReporte.pendiente:
      return AppColors.highSoft;
    case EstadoReporte.enProceso:
      return AppColors.primarySoft;
    case EstadoReporte.resuelto:
      return AppColors.lowSoft;
  }
}

IconData iconoCategoria(String categoria) {
  switch (categoria) {
    case 'Computadoras':
      return Icons.computer_outlined;
    case 'Limpieza':
      return Icons.cleaning_services_outlined;
    case 'Mobiliario':
      return Icons.chair_outlined;
    case 'Internet':
      return Icons.wifi_outlined;
    default:
      return Icons.report_problem_outlined;
  }
}

// ============================================================================
// APP PRINCIPAL
// ============================================================================
class SistemaReportesApp extends StatelessWidget {
  const SistemaReportesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reportes Escolares',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
        ),
      ),
      home: const PantallaLogin(),
    );
  }
}

// ============================================================================
// LOGIN Y REGISTRO
// ============================================================================
class PantallaLogin extends StatefulWidget {
  const PantallaLogin({super.key});

  @override
  State<PantallaLogin> createState() => _PantallaLoginState();
}

class _PantallaLoginState extends State<PantallaLogin> {
  final TextEditingController _correoCtrl =
      TextEditingController(text: 'sofia.lopez@institucion.edu');
  final TextEditingController _passCtrl =
      TextEditingController(text: '123456');

  @override
  void dispose() {
    _correoCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.assignment_turned_in_outlined,
                    color: Colors.white,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Reportes escolares',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Inicia sesión para continuar',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
                ),
                const SizedBox(height: 32),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Correo institucional',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _correoCtrl,
                  decoration: InputDecoration(
                    hintText: 'nombre@institucion.edu',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Contraseña',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _passCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: '••••••••',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Se envió un enlace de recuperación.'),
                        ),
                      );
                    },
                    child: const Text('¿Olvidaste tu contraseña?'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NavegacionAlumno(),
                        ),
                      );
                    },
                    child: const Text(
                      'Iniciar sesión (Alumno)',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: Text('O',
                          style: TextStyle(color: AppColors.textSecondary)),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PantallaRegistroAlumno(),
                        ),
                      );
                    },
                    child: const Text(
                      'Crear cuenta de alumno',
                      style: TextStyle(
                          fontSize: 15, color: AppColors.textPrimary),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.admin_panel_settings_outlined,
                        color: AppColors.primary),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NavegacionAdmin(),
                        ),
                      );
                    },
                    label: const Text(
                      'Entrar como administrador',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PantallaRegistroAlumno extends StatefulWidget {
  const PantallaRegistroAlumno({super.key});

  @override
  State<PantallaRegistroAlumno> createState() => _PantallaRegistroAlumnoState();
}

class _PantallaRegistroAlumnoState extends State<PantallaRegistroAlumno> {
  final TextEditingController _nombre = TextEditingController();
  final TextEditingController _correo = TextEditingController();
  final TextEditingController _pass = TextEditingController();

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Crear cuenta'),
        backgroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Registro de alumno',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Usa tu correo institucional para enviar reportes.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              const Text('Nombre completo',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: _nombre,
                decoration: InputDecoration(
                  hintText: 'Ej. Sofía López',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Correo institucional',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: _correo,
                decoration: InputDecoration(
                  hintText: 'nombre@institucion.edu',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Contraseña',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: _pass,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Mínimo 6 caracteres',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Cuenta creada con éxito')),
                    );
                    Navigator.pop(context);
                  },
                  child: const Text('Registrarme',
                      style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// ============================================================================
//                          LADO DEL ALUMNO
// ============================================================================
// ============================================================================
class NavegacionAlumno extends StatefulWidget {
  const NavegacionAlumno({super.key});

  @override
  State<NavegacionAlumno> createState() => _NavegacionAlumnoState();
}

class _NavegacionAlumnoState extends State<NavegacionAlumno> {
  int _indice = 0;

  final List<Widget> _pantallas = const [
    PantallaInicioAlumno(),
    PantallaMisReportes(),
    PantallaEstadisticasAlumno(),
    PantallaPerfilAlumno(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pantallas[_indice],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (i) => setState(() => _indice = i),
        backgroundColor: Colors.white,
        indicatorColor: AppColors.primarySoft,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: AppColors.primary),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt, color: AppColors.primary),
            label: 'Mis reportes',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart, color: AppColors.primary),
            label: 'Estadísticas',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppColors.primary),
            label: 'Perfil',
          ),
        ],
      ),
      floatingActionButton: _indice < 2
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PantallaCrearReporte(),
                  ),
                );
              },
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Nuevo reporte'),
            )
          : null,
    );
  }
}

// ----------------------------------------------------------------------------
// ALUMNO 1: INICIO
// ----------------------------------------------------------------------------
class PantallaInicioAlumno extends StatelessWidget {
  const PantallaInicioAlumno({super.key});

  @override
  Widget build(BuildContext context) {
    final store = ReportesStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final activos = store.reportes
            .where((r) => r.estado != EstadoReporte.resuelto)
            .toList();

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primarySoft,
                    child: Text(
                      'SL',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Hola, Sofía',
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                        Text('Tu escuela, mejor cada día.',
                            style: TextStyle(
                                color: AppColors.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_none),
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _MiniStatCard(
                      titulo: 'Pendientes',
                      valor: '${store.pendientes}',
                      color: AppColors.high),
                  const SizedBox(width: 10),
                  _MiniStatCard(
                      titulo: 'En proceso',
                      valor: '${store.enProceso}',
                      color: AppColors.primary),
                  const SizedBox(width: 10),
                  _MiniStatCard(
                      titulo: 'Resueltos',
                      valor: '${store.resueltos}',
                      color: AppColors.low),
                ],
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Prioridad de atención',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${activos.length} activos',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...activos.map(
                (r) => _TarjetaPrioridad(
                  reporte: r,
                  onTap: () => _mostrarDetalleAlumno(context, r),
                ),
              ),
              const SizedBox(height: 80),
            ],
          ),
        );
      },
    );
  }
}

// ----------------------------------------------------------------------------
// ALUMNO 2: MIS REPORTES
// ----------------------------------------------------------------------------
class PantallaMisReportes extends StatefulWidget {
  const PantallaMisReportes({super.key});

  @override
  State<PantallaMisReportes> createState() => _PantallaMisReportesState();
}

class _PantallaMisReportesState extends State<PantallaMisReportes> {
  String _busqueda = '';
  EstadoReporte? _filtroEstado;

  @override
  Widget build(BuildContext context) {
    final store = ReportesStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final filtrados = store.reportes.where((r) {
          final coincideTexto = _busqueda.isEmpty ||
              r.titulo.toLowerCase().contains(_busqueda.toLowerCase()) ||
              r.ubicacion.toLowerCase().contains(_busqueda.toLowerCase()) ||
              r.categoria.toLowerCase().contains(_busqueda.toLowerCase());
          final coincideEstado =
              _filtroEstado == null || r.estado == _filtroEstado;
          return coincideTexto && coincideEstado;
        }).toList();

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Mis reportes',
                    style:
                        TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('Sigue cada mejora que has reportado.',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 14)),
                const SizedBox(height: 16),
                TextField(
                  onChanged: (v) => setState(() => _busqueda = v),
                  decoration: InputDecoration(
                    hintText: 'Buscar por título o ubicación',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _ChipFiltro(
                        label: 'Todos',
                        seleccionado: _filtroEstado == null,
                        onTap: () => setState(() => _filtroEstado = null),
                      ),
                      const SizedBox(width: 8),
                      _ChipFiltro(
                        label: 'Pendiente',
                        seleccionado: _filtroEstado == EstadoReporte.pendiente,
                        onTap: () => setState(
                            () => _filtroEstado = EstadoReporte.pendiente),
                      ),
                      const SizedBox(width: 8),
                      _ChipFiltro(
                        label: 'En proceso',
                        seleccionado: _filtroEstado == EstadoReporte.enProceso,
                        onTap: () => setState(
                            () => _filtroEstado = EstadoReporte.enProceso),
                      ),
                      const SizedBox(width: 8),
                      _ChipFiltro(
                        label: 'Resuelto',
                        seleccionado: _filtroEstado == EstadoReporte.resuelto,
                        onTap: () => setState(
                            () => _filtroEstado = EstadoReporte.resuelto),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${filtrados.length} reportes encontrados',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    const Text('Más recientes',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: filtrados.isEmpty
                      ? const Center(
                          child: Text('No hay reportes con este filtro.',
                              style: TextStyle(color: AppColors.textSecondary)),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 90),
                          itemCount: filtrados.length,
                          itemBuilder: (context, index) {
                            final r = filtrados[index];
                            return _TarjetaReporteLista(
                              reporte: r,
                              onTap: () => _mostrarDetalleAlumno(context, r),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ----------------------------------------------------------------------------
// ALUMNO 3: CREAR REPORTE (PANTALLA DEL DISEÑO)
// ----------------------------------------------------------------------------
class PantallaCrearReporte extends StatefulWidget {
  const PantallaCrearReporte({super.key});

  @override
  State<PantallaCrearReporte> createState() => _PantallaCrearReporteState();
}

class _PantallaCrearReporteState extends State<PantallaCrearReporte> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _ubicacionCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();

  String _categoria = 'Computadoras';
  PrioridadReporte _prioridad = PrioridadReporte.alta;
  bool _fotoAdjunta = false;

  final List<String> _categorias = const [
    'Computadoras',
    'Limpieza',
    'Mobiliario',
    'Internet',
  ];

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _ubicacionCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  void _enviar() {
    if (!_fotoAdjunta) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Toca el recuadro de foto para adjuntar evidencia.'),
        ),
      );
      return;
    }
    if (_formKey.currentState!.validate()) {
      ReportesStore.instance.agregarReporte(
        titulo: _tituloCtrl.text.trim(),
        categoria: _categoria,
        prioridad: _prioridad,
        ubicacion: _ubicacionCtrl.text.trim(),
        descripcion: _descripcionCtrl.text.trim(),
        tieneFoto: _fotoAdjunta,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reporte enviado correctamente')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Crear reporte',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Evidencia fotográfica
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Evidencia fotográfica',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _fotoAdjunta
                        ? AppColors.lowSoft
                        : AppColors.urgentSoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _fotoAdjunta ? 'Adjuntada' : 'Requerida',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _fotoAdjunta ? AppColors.low : AppColors.urgent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => setState(() => _fotoAdjunta = !_fotoAdjunta),
              child: Container(
                height: 140,
                decoration: BoxDecoration(
                  color: _fotoAdjunta ? AppColors.primarySoft : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _fotoAdjunta ? AppColors.primary : AppColors.border,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _fotoAdjunta
                          ? Icons.check_circle_outline
                          : Icons.camera_alt_outlined,
                      size: 38,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _fotoAdjunta
                          ? 'Foto capturada (toca para quitar)'
                          : 'Toca para tomar o subir foto',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'JPG o PNG · Máx. 10 MB',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Título
            const Text('Título',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _tituloCtrl,
              decoration: _inputDecor('Ej. PC 08 no enciende'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Ingresa un título' : null,
            ),
            const SizedBox(height: 20),

            // Categoría 2x2
            const Text('Categoría',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.7,
              children: _categorias.map((cat) {
                final selected = _categoria == cat;
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => _categoria = cat),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primarySoft : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.border,
                        width: selected ? 1.8 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          iconoCategoria(cat),
                          size: 20,
                          color: selected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            cat,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Prioridad
            const Text('Prioridad',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 10),
            Row(
              children: PrioridadReporte.values.map((p) {
                final selected = _prioridad == p;
                final c = colorPrioridad(p);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() => _prioridad = p),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected ? fondoPrioridad(p) : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected ? c : AppColors.border,
                            width: selected ? 1.6 : 1,
                          ),
                        ),
                        child: Text(
                          textoPrioridad(p),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected ? c : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Ubicación
            const Text('Ubicación',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _ubicacionCtrl,
              decoration: _inputDecor('Ej. Lab. B-204',
                  icon: Icons.location_on_outlined),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Indica la ubicación' : null,
            ),
            const SizedBox(height: 20),

            // Descripción
            const Text('Descripción',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descripcionCtrl,
              maxLines: 4,
              decoration: _inputDecor(
                  'Describe el problema con el mayor detalle posible...'),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Describe el problema'
                  : null,
            ),
            const SizedBox(height: 28),

            // Botón enviar
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _enviar,
                child: const Text('Enviar reporte',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecor(String hint, {IconData? icon}) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: icon != null ? Icon(icon, size: 20) : null,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    );
  }
}

// ----------------------------------------------------------------------------
// ALUMNO 4: ESTADÍSTICAS
// ----------------------------------------------------------------------------
class PantallaEstadisticasAlumno extends StatelessWidget {
  const PantallaEstadisticasAlumno({super.key});

  @override
  Widget build(BuildContext context) {
    final store = ReportesStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final pct = (store.tasaResolucion * 100).round();
        final categorias = store.conteoPorCategoria;

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Estadísticas',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Resumen general de reportes escolares.',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              const SizedBox(height: 20),

              // Tarjeta tasa de resolución
              _ContenedorCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Reportes resueltos',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary)),
                        Text(
                          '${store.resueltos} de ${store.total}',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$pct%',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: store.tasaResolucion,
                        minHeight: 10,
                        backgroundColor: AppColors.primarySoft,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _BadgeResumen(
                            label: '${store.pendientes} Pendientes',
                            color: AppColors.high,
                            bg: AppColors.highSoft),
                        _BadgeResumen(
                            label: '${store.enProceso} En proceso',
                            color: AppColors.primary,
                            bg: AppColors.primarySoft),
                        _BadgeResumen(
                            label: '${store.resueltos} Resueltos',
                            color: AppColors.low,
                            bg: AppColors.lowSoft),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Por categoría
              _ContenedorCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Por categoría',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 14),
                    ...categorias.entries.map((entry) {
                      final ratio =
                          store.total == 0 ? 0.0 : entry.value / store.total;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(iconoCategoria(entry.key),
                                        size: 16,
                                        color: AppColors.textSecondary),
                                    const SizedBox(width: 8),
                                    Text(entry.key,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500)),
                                  ],
                                ),
                                Text('${entry.value}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 7,
                                backgroundColor: AppColors.background,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Tendencia semanal
              const _GraficaTendenciaCard(
                titulo: 'Tendencia reciente',
                etiquetas: ['May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct'],
                valores: [4, 7, 5, 9, 6, 10],
              ),
            ],
          ),
        );
      },
    );
  }
}

// ----------------------------------------------------------------------------
// ALUMNO 5: PERFIL
// ----------------------------------------------------------------------------
class PantallaPerfilAlumno extends StatefulWidget {
  const PantallaPerfilAlumno({super.key});

  @override
  State<PantallaPerfilAlumno> createState() => _PantallaPerfilAlumnoState();
}

class _PantallaPerfilAlumnoState extends State<PantallaPerfilAlumno> {
  bool _notificaciones = true;
  bool _resumenCorreo = false;

  @override
  Widget build(BuildContext context) {
    final store = ReportesStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Perfil',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 18),

              // Card de usuario
              _ContenedorCard(
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.primarySoft,
                      child: Text(
                        'SL',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Sofía López',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          const Text('sofia.lopez@institucion.edu',
                              style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13)),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Alumna · 5to Semestre',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Métricas rápidas
              _ContenedorCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _MetricaPerfil(
                        valor: '${store.total}', label: 'Reportes'),
                    _MetricaPerfil(
                        valor: '${store.resueltos}', label: 'Resueltos'),
                    _MetricaPerfil(
                        valor: '${(store.tasaResolucion * 100).round()}%',
                        label: 'Efectividad'),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'PREFERENCIAS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),

              _ContenedorCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Notificaciones de estado'),
                      subtitle: const Text(
                          'Avisarme cuando actualicen mis reportes',
                          style: TextStyle(fontSize: 12)),
                      value: _notificaciones,
                      onChanged: (v) => setState(() => _notificaciones = v),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Resumen semanal'),
                      subtitle: const Text('Recibir correo cada lunes',
                          style: TextStyle(fontSize: 12)),
                      value: _resumenCorreo,
                      onChanged: (v) => setState(() => _resumenCorreo = v),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.lock_outline),
                      title: const Text('Cambiar contraseña'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {},
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text('Acerca de la app'),
                      trailing: const Text('v1.0',
                          style: TextStyle(color: AppColors.textSecondary)),
                      onTap: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.urgent,
                    side: const BorderSide(color: AppColors.urgent),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.logout),
                  label: const Text('Cerrar sesión',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const PantallaLogin()),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================================
// ============================================================================
//                      LADO DEL ADMINISTRADOR
// ============================================================================
// ============================================================================
class NavegacionAdmin extends StatefulWidget {
  const NavegacionAdmin({super.key});

  @override
  State<NavegacionAdmin> createState() => _NavegacionAdminState();
}

class _NavegacionAdminState extends State<NavegacionAdmin> {
  int _indice = 0;

  final List<Widget> _pantallas = const [
    PantallaInicioAdmin(),
    PantallaGestionReportesAdmin(),
    PantallaEstadisticasAdmin(),
    PantallaPerfilAdmin(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pantallas[_indice],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (i) => setState(() => _indice = i),
        backgroundColor: Colors.white,
        indicatorColor: AppColors.primarySoft,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard, color: AppColors.primary),
            label: 'Panel',
          ),
          NavigationDestination(
            icon: Icon(Icons.inbox_outlined),
            selectedIcon: Icon(Icons.inbox, color: AppColors.primary),
            label: 'Reportes',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics, color: AppColors.primary),
            label: 'Métricas',
          ),
          NavigationDestination(
            icon: Icon(Icons.admin_panel_settings_outlined),
            selectedIcon:
                Icon(Icons.admin_panel_settings, color: AppColors.primary),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------------------
// ADMIN 1: PANEL DE CONTROL
// ----------------------------------------------------------------------------
class PantallaInicioAdmin extends StatelessWidget {
  const PantallaInicioAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    final store = ReportesStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final urgentes = store.reportes
            .where((r) =>
                r.prioridad == PrioridadReporte.urgente &&
                r.estado != EstadoReporte.resuelto)
            .toList();
        final recientes = store.reportes.take(4).toList();

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Header Admin
              Row(
                children: [
                  const CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      'CM',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text('Panel de control',
                                style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Admin',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Text('Gestión de incidencias escolares',
                            style: TextStyle(
                                color: AppColors.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Cuadrícula 2x2 de KPIs
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.65,
                children: [
                  _AdminKpiCard(
                    titulo: 'Pendientes',
                    valor: '${store.pendientes}',
                    color: AppColors.high,
                    icono: Icons.schedule,
                  ),
                  _AdminKpiCard(
                    titulo: 'En proceso',
                    valor: '${store.enProceso}',
                    color: AppColors.primary,
                    icono: Icons.build_outlined,
                  ),
                  _AdminKpiCard(
                    titulo: 'Resueltos',
                    valor: '${store.resueltos}',
                    color: AppColors.low,
                    icono: Icons.check_circle_outline,
                  ),
                  _AdminKpiCard(
                    titulo: 'Urgentes',
                    valor: '${store.urgentesActivos}',
                    color: AppColors.urgent,
                    icono: Icons.priority_high,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Alerta urgente
              if (urgentes.isNotEmpty) ...[
                const Text(
                  'Atención urgente',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.urgent),
                ),
                const SizedBox(height: 10),
                ...urgentes.map(
                  (r) => InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _abrirDetalleAdmin(context, r),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.urgentSoft,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.urgent),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded,
                              color: AppColors.urgent, size: 30),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.titulo,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15)),
                                const SizedBox(height: 2),
                                Text('${r.ubicacion} · ${r.alumno} · ${r.fecha}',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right,
                              color: AppColors.urgent),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],

              // Recientes
              const Text(
                'Reportes recientes',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...recientes.map(
                (r) => _TarjetaPrioridad(
                  reporte: r,
                  mostrarAlumno: true,
                  onTap: () => _abrirDetalleAdmin(context, r),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ----------------------------------------------------------------------------
// ADMIN 2: GESTIÓN DE REPORTES
// ----------------------------------------------------------------------------
class PantallaGestionReportesAdmin extends StatefulWidget {
  const PantallaGestionReportesAdmin({super.key});

  @override
  State<PantallaGestionReportesAdmin> createState() =>
      _PantallaGestionReportesAdminState();
}

class _PantallaGestionReportesAdminState
    extends State<PantallaGestionReportesAdmin> {
  String _busqueda = '';
  EstadoReporte? _filtroEstado;

  @override
  Widget build(BuildContext context) {
    final store = ReportesStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final lista = store.reportes.where((r) {
          final okTexto = _busqueda.isEmpty ||
              r.titulo.toLowerCase().contains(_busqueda.toLowerCase()) ||
              r.alumno.toLowerCase().contains(_busqueda.toLowerCase()) ||
              r.ubicacion.toLowerCase().contains(_busqueda.toLowerCase());
          final okEstado = _filtroEstado == null || r.estado == _filtroEstado;
          return okTexto && okEstado;
        }).toList();

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Gestión de reportes',
                    style:
                        TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('Toca un reporte para actualizar su estado.',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 14)),
                const SizedBox(height: 16),
                TextField(
                  onChanged: (v) => setState(() => _busqueda = v),
                  decoration: InputDecoration(
                    hintText: 'Buscar reporte, alumno o ubicación',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _ChipFiltro(
                        label: 'Todos (${store.total})',
                        seleccionado: _filtroEstado == null,
                        onTap: () => setState(() => _filtroEstado = null),
                      ),
                      const SizedBox(width: 8),
                      _ChipFiltro(
                        label: 'Pendiente (${store.pendientes})',
                        seleccionado: _filtroEstado == EstadoReporte.pendiente,
                        onTap: () => setState(
                            () => _filtroEstado = EstadoReporte.pendiente),
                      ),
                      const SizedBox(width: 8),
                      _ChipFiltro(
                        label: 'En proceso (${store.enProceso})',
                        seleccionado: _filtroEstado == EstadoReporte.enProceso,
                        onTap: () => setState(
                            () => _filtroEstado = EstadoReporte.enProceso),
                      ),
                      const SizedBox(width: 8),
                      _ChipFiltro(
                        label: 'Resuelto (${store.resueltos})',
                        seleccionado: _filtroEstado == EstadoReporte.resuelto,
                        onTap: () => setState(
                            () => _filtroEstado = EstadoReporte.resuelto),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: lista.length,
                    itemBuilder: (context, index) {
                      final r = lista[index];
                      return _TarjetaReporteLista(
                        reporte: r,
                        mostrarAlumno: true,
                        onTap: () => _abrirDetalleAdmin(context, r),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ----------------------------------------------------------------------------
// ADMIN 3: DETALLE Y CAMBIO DE ESTADO DEL REPORTE
// ----------------------------------------------------------------------------
class PantallaDetalleReporteAdmin extends StatefulWidget {
  final ReporteEscolar reporte;
  const PantallaDetalleReporteAdmin({super.key, required this.reporte});

  @override
  State<PantallaDetalleReporteAdmin> createState() =>
      _PantallaDetalleReporteAdminState();
}

class _PantallaDetalleReporteAdminState
    extends State<PantallaDetalleReporteAdmin> {
  late EstadoReporte _estadoSeleccionado;
  late TextEditingController _notaCtrl;

  @override
  void initState() {
    super.initState();
    _estadoSeleccionado = widget.reporte.estado;
    _notaCtrl =
        TextEditingController(text: widget.reporte.respuestaAdmin ?? '');
  }

  @override
  void dispose() {
    _notaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.reporte;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Detalle · ${r.id}',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Evidencia fotográfica
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(iconoCategoria(r.categoria),
                    size: 48, color: AppColors.textSecondary),
                const SizedBox(height: 8),
                Text(
                  r.tieneFoto
                      ? 'Evidencia fotográfica adjunta'
                      : 'Sin fotografía',
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Título y etiquetas
          Row(
            children: [
              _BadgeResumen(
                label: textoPrioridad(r.prioridad),
                color: colorPrioridad(r.prioridad),
                bg: fondoPrioridad(r.prioridad),
              ),
              const SizedBox(width: 8),
              _BadgeResumen(
                label: r.categoria,
                color: AppColors.primary,
                bg: AppColors.primarySoft,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            r.titulo,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),

          // Metadatos
          _ContenedorCard(
            child: Column(
              children: [
                _FilaInfo(
                    icono: Icons.location_on_outlined,
                    titulo: 'Ubicación',
                    valor: r.ubicacion),
                const Divider(height: 20),
                _FilaInfo(
                    icono: Icons.person_outline,
                    titulo: 'Reportado por',
                    valor: r.alumno),
                const Divider(height: 20),
                _FilaInfo(
                    icono: Icons.access_time,
                    titulo: 'Fecha',
                    valor: r.fecha),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Descripción
          _ContenedorCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Descripción',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 8),
                Text(
                  r.descripcion,
                  style: const TextStyle(
                      color: AppColors.textPrimary, height: 1.45),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Selector de estado
          const Text('Actualizar estado',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 10),
          Row(
            children: EstadoReporte.values.map((estado) {
              final selected = _estadoSeleccionado == estado;
              final c = colorEstado(estado);
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _estadoSeleccionado = estado),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? fondoEstado(estado) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected ? c : AppColors.border,
                          width: selected ? 1.8 : 1,
                        ),
                      ),
                      child: Text(
                        textoEstado(estado),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: selected ? c : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Respuesta al alumno
          const Text('Respuesta o nota técnica',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 8),
          TextField(
            controller: _notaCtrl,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Ej. Personal de soporte asignado para revisión...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                ReportesStore.instance.actualizarReporte(
                  r.id,
                  _estadoSeleccionado,
                  _notaCtrl.text,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cambios guardados')),
                );
                Navigator.pop(context);
              },
              child: const Text('Guardar cambios',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------------------
// ADMIN 4: ESTADÍSTICAS Y MÉTRICAS
// ----------------------------------------------------------------------------
class PantallaEstadisticasAdmin extends StatelessWidget {
  const PantallaEstadisticasAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    final store = ReportesStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final pct = (store.tasaResolucion * 100).round();
        final categorias = store.conteoPorCategoria;

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Métricas escolares',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Desempeño y áreas con mayor demanda.',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _ContenedorCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Tasa de resolución',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                          const SizedBox(height: 6),
                          Text('$pct%',
                              style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.low)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: _ContenedorCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tiempo promedio',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                          SizedBox(height: 6),
                          Text('4.2 h',
                              style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const _GraficaTendenciaCard(
                titulo: 'Reportes por mes',
                etiquetas: ['May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct'],
                valores: [6, 8, 5, 11, 9, 10],
              ),
              const SizedBox(height: 16),
              _ContenedorCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Distribución por categoría',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 14),
                    ...categorias.entries.map((entry) {
                      final ratio =
                          store.total == 0 ? 0.0 : entry.value / store.total;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(entry.key,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w500)),
                                Text('${entry.value} reportes',
                                    style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 8,
                                backgroundColor: AppColors.background,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const _ContenedorCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ubicaciones con más incidencias',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(height: 12),
                    _FilaInfo(
                        icono: Icons.place_outlined,
                        titulo: 'Lab. B-204',
                        valor: '2 reportes'),
                    Divider(height: 20),
                    _FilaInfo(
                        icono: Icons.place_outlined,
                        titulo: 'Biblioteca',
                        valor: '2 reportes'),
                    Divider(height: 20),
                    _FilaInfo(
                        icono: Icons.place_outlined,
                        titulo: 'Salón A-102',
                        valor: '2 reportes'),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ----------------------------------------------------------------------------
// ADMIN 5: PERFIL ADMINISTRADOR
// ----------------------------------------------------------------------------
class PantallaPerfilAdmin extends StatefulWidget {
  const PantallaPerfilAdmin({super.key});

  @override
  State<PantallaPerfilAdmin> createState() => _PantallaPerfilAdminState();
}

class _PantallaPerfilAdminState extends State<PantallaPerfilAdmin> {
  bool _alertasUrgentes = true;

  @override
  Widget build(BuildContext context) {
    final store = ReportesStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Perfil administrador',
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
              const SizedBox(height: 18),
              _ContenedorCard(
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        'CM',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Carlos Mendoza',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          const Text('admin@institucion.edu',
                              style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13)),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Administrador general',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _ContenedorCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _MetricaPerfil(valor: '${store.total}', label: 'Totales'),
                    _MetricaPerfil(
                        valor: '${store.pendientes + store.enProceso}',
                        label: 'Activos'),
                    _MetricaPerfil(
                        valor: '${store.resueltos}', label: 'Resueltos'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'ADMINISTRACIÓN',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              _ContenedorCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Alertas de prioridad urgente'),
                      subtitle: const Text('Notificación inmediata en pantalla',
                          style: TextStyle(fontSize: 12)),
                      value: _alertasUrgentes,
                      onChanged: (v) => setState(() => _alertasUrgentes = v),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.category_outlined),
                      title: const Text('Gestionar categorías'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'Categorías activas: Computadoras, Limpieza, Mobiliario, Internet')),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.download_outlined),
                      title: const Text('Exportar resumen mensual'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Resumen exportado (simulación)')),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.lock_outline),
                      title: const Text('Cambiar contraseña'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.urgent,
                    side: const BorderSide(color: AppColors.urgent),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.logout),
                  label: const Text('Cerrar sesión',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const PantallaLogin()),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================================
// COMPONENTES REUTILIZABLES Y MODALES
// ============================================================================
void _abrirDetalleAdmin(BuildContext context, ReporteEscolar reporte) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => PantallaDetalleReporteAdmin(reporte: reporte),
    ),
  );
}

void _mostrarDetalleAlumno(BuildContext context, ReporteEscolar r) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _BadgeResumen(
                label: textoEstado(r.estado),
                color: colorEstado(r.estado),
                bg: fondoEstado(r.estado),
              ),
              Text(r.id,
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          Text(r.titulo,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('${r.categoria} · ${r.ubicacion} · ${r.fecha}',
              style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 14),
          Text(r.descripcion, style: const TextStyle(height: 1.4)),
          if (r.respuestaAdmin != null) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Respuesta del administrador:',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: AppColors.primary)),
                  const SizedBox(height: 4),
                  Text(r.respuestaAdmin!),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    ),
  );
}

class _ContenedorCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _ContenedorCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final Color color;

  const _MiniStatCard({
    required this.titulo,
    required this.valor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: _ContenedorCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 6),
            Text(valor,
                style: TextStyle(
                    color: color, fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _AdminKpiCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final Color color;
  final IconData icono;

  const _AdminKpiCard({
    required this.titulo,
    required this.valor,
    required this.color,
    required this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return _ContenedorCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(titulo,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 13)),
              Icon(icono, size: 18, color: color),
            ],
          ),
          Text(
            valor,
            style: TextStyle(
                color: color, fontSize: 26, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _TarjetaPrioridad extends StatelessWidget {
  final ReporteEscolar reporte;
  final bool mostrarAlumno;
  final VoidCallback onTap;

  const _TarjetaPrioridad({
    required this.reporte,
    this.mostrarAlumno = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pColor = colorPrioridad(reporte.prioridad);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 5,
                decoration: BoxDecoration(
                  color: pColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(14),
                    bottomLeft: Radius.circular(14),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            reporte.categoria,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: pColor,
                            ),
                          ),
                          _BadgeResumen(
                            label: textoEstado(reporte.estado),
                            color: colorEstado(reporte.estado),
                            bg: fondoEstado(reporte.estado),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        reporte.titulo,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        mostrarAlumno
                            ? '${reporte.alumno} · ${reporte.ubicacion} · ${reporte.fecha}'
                            : '${reporte.ubicacion} · ${reporte.fecha}',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TarjetaReporteLista extends StatelessWidget {
  final ReporteEscolar reporte;
  final bool mostrarAlumno;
  final VoidCallback onTap;

  const _TarjetaReporteLista({
    required this.reporte,
    this.mostrarAlumno = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: fondoPrioridad(reporte.prioridad),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                iconoCategoria(reporte.categoria),
                color: colorPrioridad(reporte.prioridad),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          reporte.titulo,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _BadgeResumen(
                        label: textoEstado(reporte.estado),
                        color: colorEstado(reporte.estado),
                        bg: fondoEstado(reporte.estado),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    mostrarAlumno
                        ? '${reporte.alumno} · ${reporte.ubicacion}'
                        : '${reporte.categoria} · ${reporte.ubicacion}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Prioridad: ${textoPrioridad(reporte.prioridad)}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: colorPrioridad(reporte.prioridad),
                        ),
                      ),
                      Text(
                        reporte.fecha,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 11),
                      ),
                    ],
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

class _ChipFiltro extends StatelessWidget {
  final String label;
  final bool seleccionado;
  final VoidCallback onTap;

  const _ChipFiltro({
    required this.label,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: seleccionado ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: seleccionado ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: seleccionado ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _BadgeResumen extends StatelessWidget {
  final String label;
  final Color color;
  final Color bg;

  const _BadgeResumen({
    required this.label,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _MetricaPerfil extends StatelessWidget {
  final String valor;
  final String label;

  const _MetricaPerfil({required this.valor, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(valor,
            style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.primary)),
        const SizedBox(height: 2),
        Text(label,
            style:
                const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _FilaInfo extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String valor;

  const _FilaInfo({
    required this.icono,
    required this.titulo,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icono, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Text(titulo, style: const TextStyle(color: AppColors.textSecondary)),
        const Spacer(),
        Text(valor, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _GraficaTendenciaCard extends StatelessWidget {
  final String titulo;
  final List<String> etiquetas;
  final List<int> valores;

  const _GraficaTendenciaCard({
    required this.titulo,
    required this.etiquetas,
    required this.valores,
  });

  @override
  Widget build(BuildContext context) {
    final maxVal = valores.reduce((a, b) => a > b ? a : b);

    return _ContenedorCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 18),
          SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(valores.length, (i) {
                final altura = (valores[i] / maxVal) * 90;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('${valores[i]}',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    Container(
                      width: 24,
                      height: altura,
                      decoration: BoxDecoration(
                        color: i == valores.length - 1
                            ? AppColors.primary
                            : const Color(0xFFBFDBFE),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(etiquetas[i],
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary)),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}