import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const SistemaReportesApp());
}

class AppColors {
  static const Color primary = Color(0xFF1E3A8A);
  static const Color primaryLight = Color(0xFFDBEAFE);
  static const Color secondary = Color(0xFF0F766E);
  static const Color background = Color(0xFFF4F6FA);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE2E8F0);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);

  static const Color pendiente = Color(0xFFD97706);
  static const Color pendienteBg = Color(0xFFFEF3C7);
  static const Color enRevision = Color(0xFF2563EB);
  static const Color enRevisionBg = Color(0xFFDBEAFE);
  static const Color resuelto = Color(0xFF059669);
  static const Color resueltoBg = Color(0xFFD1FAE5);
  static const Color urgente = Color(0xFFDC2626);
  static const Color urgenteBg = Color(0xFFFEE2E2);
}

class SistemaReportesApp extends StatelessWidget {
  const SistemaReportesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistema de Reportes Escolares',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.surface,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          scrolledUnderElevation: 1,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
          ),
        ),
      ),
      home: const PantallaPrincipal(),
    );
  }
}

class ReporteEscolar {
  final String id;
  final String titulo;
  final String categoria;
  final String ubicacion;
  final String prioridad;
  final String descripcion;
  final String reportadoPor;
  final String estado;
  final DateTime fechaCreacion;

  const ReporteEscolar({
    required this.id,
    required this.titulo,
    required this.categoria,
    required this.ubicacion,
    required this.prioridad,
    required this.descripcion,
    required this.reportadoPor,
    required this.estado,
    required this.fechaCreacion,
  });

  factory ReporteEscolar.fromFirestore(DocumentSnapshot doc) {
    final rawData = doc.data();
    final data = rawData is Map<String, dynamic>
        ? rawData
        : <String, dynamic>{};
    final timestamp = data['fechaCreacion'];
    DateTime fecha = DateTime.now();
    if (timestamp is Timestamp) {
      fecha = timestamp.toDate();
    }

    return ReporteEscolar(
      id: doc.id,
      titulo: (data['titulo'] ?? 'Sin título').toString(),
      categoria: (data['categoria'] ?? 'General').toString(),
      ubicacion: (data['ubicacion'] ?? 'Sin ubicación').toString(),
      prioridad: (data['prioridad'] ?? 'Media').toString(),
      descripcion: (data['descripcion'] ?? '').toString(),
      reportadoPor: (data['reportadoPor'] ?? 'Personal Escolar').toString(),
      estado: (data['estado'] ?? 'Pendiente').toString(),
      fechaCreacion: fecha,
    );
  }
}

class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  int _indiceActual = 0;

  void _cambiarPestana(int nuevoIndice) {
    setState(() {
      _indiceActual = nuevoIndice;
    });
  }

  @override
  Widget build(BuildContext context) {
    final paginas = <Widget>[
      TabInicio(
        onNuevoReporte: () => _cambiarPestana(2),
        onVerTodos: () => _cambiarPestana(1),
      ),
      const TabReportes(),
      TabNuevoReporte(
        onReporteGuardado: () => _cambiarPestana(1),
      ),
      const TabPerfil(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _indiceActual,
        children: paginas,
      ),
      bottomNavigationBar: _BarraNavegacionCompacta(
        indiceActual: _indiceActual,
        onSeleccionar: _cambiarPestana,
      ),
    );
  }
}

class _BarraNavegacionCompacta extends StatelessWidget {
  final int indiceActual;
  final ValueChanged<int> onSeleccionar;

  const _BarraNavegacionCompacta({
    required this.indiceActual,
    required this.onSeleccionar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            children: [
              _ItemNavCompacto(
                icono: Icons.home_outlined,
                iconoActivo: Icons.home_rounded,
                etiqueta: 'Inicio',
                activo: indiceActual == 0,
                onTap: () => onSeleccionar(0),
              ),
              _ItemNavCompacto(
                icono: Icons.assignment_outlined,
                iconoActivo: Icons.assignment_rounded,
                etiqueta: 'Reportes',
                activo: indiceActual == 1,
                onTap: () => onSeleccionar(1),
              ),
              _ItemNavCompacto(
                icono: Icons.add_circle_outline_rounded,
                iconoActivo: Icons.add_circle_rounded,
                etiqueta: 'Nuevo',
                activo: indiceActual == 2,
                onTap: () => onSeleccionar(2),
              ),
              _ItemNavCompacto(
                icono: Icons.person_outline_rounded,
                iconoActivo: Icons.person_rounded,
                etiqueta: 'Perfil',
                activo: indiceActual == 3,
                onTap: () => onSeleccionar(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemNavCompacto extends StatelessWidget {
  final IconData icono;
  final IconData iconoActivo;
  final String etiqueta;
  final bool activo;
  final VoidCallback onTap;

  const _ItemNavCompacto({
    required this.icono,
    required this.iconoActivo,
    required this.etiqueta,
    required this.activo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = activo ? AppColors.primary : AppColors.textSecondary;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
              decoration: BoxDecoration(
                color: activo ? AppColors.primaryLight : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                activo ? iconoActivo : icono,
                size: 21,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              etiqueta,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: activo ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TabInicio extends StatelessWidget {
  final VoidCallback onNuevoReporte;
  final VoidCallback onVerTodos;

  const TabInicio({
    super.key,
    required this.onNuevoReporte,
    required this.onVerTodos,
  });

  @override
  Widget build(BuildContext context) {
    final streamReportes = FirebaseFirestore.instance
        .collection('reportes')
        .orderBy('fechaCreacion', descending: true)
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/logo_sre.png',
                width: 32,
                height: 32,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 32,
                  height: 32,
                  color: AppColors.primaryLight,
                  child: const Icon(
                    Icons.school_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sistema de Reportes',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Control e Incidencias Escolares',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: onNuevoReporte,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                minimumSize: const Size(0, 36),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text(
                'Reportar',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: streamReportes,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _VistaErrorFirestore(detalle: snapshot.error.toString());
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          final reportes = docs.map(ReporteEscolar.fromFirestore).toList();

          final total = reportes.length;
          final pendientes =
              reportes.where((r) => r.estado == 'Pendiente').length;
          final enRevision =
              reportes.where((r) => r.estado == 'En revisión').length;
          final resueltos =
              reportes.where((r) => r.estado == 'Resuelto').length;

          final recientes = reportes.take(4).toList();

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, Color(0xFF2563EB)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Panel Institucional SRE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            total == 0
                                ? 'No hay incidencias activas registradas hoy.'
                                : 'Tienes $pendientes reportes pendientes de atención.',
                            style: const TextStyle(
                              color: Color(0xFFE2E8F0),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: onNuevoReporte,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              minimumSize: const Size(0, 36),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Levantar nuevo reporte',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0x26FFFFFF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.verified_user_outlined,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _TarjetaResumen(
                      titulo: 'Total',
                      valor: '$total',
                      color: AppColors.primary,
                      fondo: AppColors.primaryLight,
                      icono: Icons.assignment_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TarjetaResumen(
                      titulo: 'Pendientes',
                      valor: '$pendientes',
                      color: AppColors.pendiente,
                      fondo: AppColors.pendienteBg,
                      icono: Icons.pending_actions_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _TarjetaResumen(
                      titulo: 'En revisión',
                      valor: '$enRevision',
                      color: AppColors.enRevision,
                      fondo: AppColors.enRevisionBg,
                      icono: Icons.rate_review_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TarjetaResumen(
                      titulo: 'Resueltos',
                      valor: '$resueltos',
                      color: AppColors.resuelto,
                      fondo: AppColors.resueltoBg,
                      icono: Icons.check_circle_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Reportes recientes',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: onVerTodos,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 32),
                    ),
                    child: const Text('Ver todos'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (recientes.isEmpty)
                _EstadoVacio(
                  mensaje: 'Aún no hay reportes registrados en la base de datos.',
                  textoBoton: 'Crear primer reporte',
                  onAccion: onNuevoReporte,
                )
              else
                ...recientes.map(
                  (reporte) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _TarjetaReporte(
                      reporte: reporte,
                      onTap: () => _mostrarDetalleReporte(context, reporte),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class TabReportes extends StatefulWidget {
  const TabReportes({super.key});

  @override
  State<TabReportes> createState() => _TabReportesState();
}

class _TabReportesState extends State<TabReportes> {
  final TextEditingController _busquedaCtrl = TextEditingController();
  String _filtroEstado = 'Todos';
  String _consulta = '';

  static const List<String> _estados = <String>[
    'Todos',
    'Pendiente',
    'En revisión',
    'Resuelto',
  ];

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final streamReportes = FirebaseFirestore.instance
        .collection('reportes')
        .orderBy('fechaCreacion', descending: true)
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: const Text('Historial de Reportes'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            child: TextField(
              controller: _busquedaCtrl,
              onChanged: (valor) {
                setState(() {
                  _consulta = valor.trim().toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Buscar por título, aula o categoría...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _consulta.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _busquedaCtrl.clear();
                          setState(() {
                            _consulta = '';
                          });
                        },
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _estados.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final estado = _estados[index];
                final seleccionado = _filtroEstado == estado;
                return ChoiceChip(
                  label: Text(estado),
                  selected: seleccionado,
                  onSelected: (_) {
                    setState(() {
                      _filtroEstado = estado;
                    });
                  },
                  selectedColor: AppColors.primaryLight,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        seleccionado ? FontWeight.w700 : FontWeight.w500,
                    color: seleccionado
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: streamReportes,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _VistaErrorFirestore(
                    detalle: snapshot.error.toString(),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final todos = (snapshot.data?.docs ?? [])
                    .map(ReporteEscolar.fromFirestore)
                    .toList();

                final filtrados = todos.where((r) {
                  final coincideEstado =
                      _filtroEstado == 'Todos' || r.estado == _filtroEstado;
                  final coincideTexto = _consulta.isEmpty ||
                      r.titulo.toLowerCase().contains(_consulta) ||
                      r.ubicacion.toLowerCase().contains(_consulta) ||
                      r.categoria.toLowerCase().contains(_consulta) ||
                      r.reportadoPor.toLowerCase().contains(_consulta);
                  return coincideEstado && coincideTexto;
                }).toList();

                if (filtrados.isEmpty) {
                  return const _EstadoVacio(
                    mensaje: 'No se encontraron reportes con ese filtro.',
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                  itemCount: filtrados.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final reporte = filtrados[index];
                    return _TarjetaReporte(
                      reporte: reporte,
                      onTap: () => _mostrarDetalleReporte(context, reporte),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class TabNuevoReporte extends StatefulWidget {
  final VoidCallback onReporteGuardado;

  const TabNuevoReporte({
    super.key,
    required this.onReporteGuardado,
  });

  @override
  State<TabNuevoReporte> createState() => _TabNuevoReporteState();
}

class _TabNuevoReporteState extends State<TabNuevoReporte> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _tituloCtrl = TextEditingController();
  final TextEditingController _ubicacionCtrl = TextEditingController();
  final TextEditingController _descripcionCtrl = TextEditingController();
  final TextEditingController _reportadoPorCtrl = TextEditingController();

  String _categoria = 'Infraestructura';
  String _prioridad = 'Media';
  bool _guardando = false;

  static const List<String> _categorias = <String>[
    'Infraestructura',
    'Convivencia y Disciplina',
    'Limpieza y Mantenimiento',
    'Tecnología y Aulas',
    'Seguridad Escolar',
    'Otro',
  ];

  static const List<String> _prioridades = <String>[
    'Baja',
    'Media',
    'Alta',
    'Urgente',
  ];

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _ubicacionCtrl.dispose();
    _descripcionCtrl.dispose();
    _reportadoPorCtrl.dispose();
    super.dispose();
  }

  Future<void> _enviarReporte() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _guardando = true;
    });

    try {
      await FirebaseFirestore.instance.collection('reportes').add({
        'titulo': _tituloCtrl.text.trim(),
        'categoria': _categoria,
        'ubicacion': _ubicacionCtrl.text.trim(),
        'prioridad': _prioridad,
        'descripcion': _descripcionCtrl.text.trim(),
        'reportadoPor': _reportadoPorCtrl.text.trim(),
        'estado': 'Pendiente',
        'fechaCreacion': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      _tituloCtrl.clear();
      _ubicacionCtrl.clear();
      _descripcionCtrl.clear();
      setState(() {
        _categoria = 'Infraestructura';
        _prioridad = 'Media';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reporte guardado correctamente en la nube.'),
          backgroundColor: AppColors.resuelto,
        ),
      );

      widget.onReporteGuardado();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo guardar el reporte: $e'),
          backgroundColor: AppColors.urgente,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: const Text('Nuevo Reporte Escolar'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Título de la incidencia',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _tituloCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Ej. Proyector sin señal en laboratorio',
                    ),
                    validator: (valor) {
                      if (valor == null || valor.trim().length < 4) {
                        return 'Escribe un título descriptivo de al menos 4 caracteres';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Categoría',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  InputDecorator(
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _categoria,
                        isExpanded: true,
                        items: _categorias
                            .map(
                              (cat) => DropdownMenuItem<String>(
                                value: cat,
                                child: Text(cat),
                              ),
                            )
                            .toList(),
                        onChanged: (valor) {
                          if (valor != null) {
                            setState(() {
                              _categoria = valor;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Aula o ubicación exacta',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _ubicacionCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Ej. Edificio B · Salón 204',
                    ),
                    validator: (valor) {
                      if (valor == null || valor.trim().isEmpty) {
                        return 'Indica el aula, patio o área del plantel';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Nivel de prioridad',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _prioridades.map((prio) {
                      final activo = _prioridad == prio;
                      return ChoiceChip(
                        label: Text(prio),
                        selected: activo,
                        onSelected: (_) {
                          setState(() {
                            _prioridad = prio;
                          });
                        },
                        selectedColor: AppColors.primaryLight,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              activo ? FontWeight.w700 : FontWeight.w500,
                          color: activo
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Reportado por',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _reportadoPorCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Nombre del docente, prefecto o alumno',
                    ),
                    validator: (valor) {
                      if (valor == null || valor.trim().isEmpty) {
                        return 'Ingresa el nombre de quien reporta';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Descripción detallada',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _descripcionCtrl,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText:
                          'Describe lo sucedido y si requiere atención inmediata...',
                    ),
                    validator: (valor) {
                      if (valor == null || valor.trim().length < 8) {
                        return 'Agrega una descripción breve de al menos 8 caracteres';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: _guardando ? null : _enviarReporte,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: _guardando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded, size: 18),
                label: Text(
                  _guardando ? 'Guardando reporte...' : 'Registrar reporte',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TabPerfil extends StatelessWidget {
  const TabPerfil({super.key});

  @override
  Widget build(BuildContext context) {
    final streamReportes =
        FirebaseFirestore.instance.collection('reportes').snapshots();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: const Text('Perfil Institucional'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: streamReportes,
        builder: (context, snapshot) {
          final docs = snapshot.data?.docs ?? [];
          final total = docs.length;
          final resueltos = docs.where((d) {
            final raw = d.data();
            return raw is Map<String, dynamic> && raw['estado'] == 'Resuelto';
          }).length;
          final activos = total - resueltos;

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/logo_sre.png',
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 72,
                          height: 72,
                          color: AppColors.primaryLight,
                          child: const Icon(
                            Icons.school_rounded,
                            size: 38,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Sistema de Reportes Escolares',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Coordinación Académica y Mantenimiento',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _MetricaPerfil(
                            valor: '$total',
                            label: 'Registrados',
                          ),
                        ),
                        Expanded(
                          child: _MetricaPerfil(
                            valor: '$activos',
                            label: 'Activos',
                          ),
                        ),
                        Expanded(
                          child: _MetricaPerfil(
                            valor: '$resueltos',
                            label: 'Resueltos',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Column(
                  children: [
                    _FilaInfo(
                      icono: Icons.apartment_rounded,
                      titulo: 'Plantel',
                      valor: 'Institución Educativa SRE',
                    ),
                    Divider(height: 20, color: AppColors.border),
                    _FilaInfo(
                      icono: Icons.badge_outlined,
                      titulo: 'Rol operativo',
                      valor: 'Administrador / Prefectura',
                    ),
                    Divider(height: 20, color: AppColors.border),
                    _FilaInfo(
                      icono: Icons.cloud_done_outlined,
                      titulo: 'Base de datos',
                      valor: 'Cloud Firestore conectado',
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TarjetaResumen extends StatelessWidget {
  final String titulo;
  final String valor;
  final Color color;
  final Color fondo;
  final IconData icono;

  const _TarjetaResumen({
    required this.titulo,
    required this.valor,
    required this.color,
    required this.fondo,
    required this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: fondo,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icono, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  valor,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaReporte extends StatelessWidget {
  final ReporteEscolar reporte;
  final VoidCallback onTap;

  const _TarjetaReporte({
    required this.reporte,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final estiloEstado = _obtenerEstiloEstado(reporte.estado);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: estiloEstado.$2,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    reporte.estado,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: estiloEstado.$1,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    reporte.categoria,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Text(
                  _formatearFecha(reporte.fechaCreacion),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              reporte.titulo,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              reporte.descripcion,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${reporte.ubicacion} · ${reporte.reportadoPor}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Text(
                  reporte.prioridad,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: reporte.prioridad == 'Urgente'
                        ? AppColors.urgente
                        : AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricaPerfil extends StatelessWidget {
  final String valor;
  final String label;

  const _MetricaPerfil({
    required this.valor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          valor,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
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
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icono, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                valor,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EstadoVacio extends StatelessWidget {
  final String mensaje;
  final String? textoBoton;
  final VoidCallback? onAccion;

  const _EstadoVacio({
    required this.mensaje,
    this.textoBoton,
    this.onAccion,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 32,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 8),
          Text(
            mensaje,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          if (textoBoton != null && onAccion != null) ...[
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onAccion,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: Text(textoBoton!),
            ),
          ],
        ],
      ),
    );
  }
}

class _VistaErrorFirestore extends StatelessWidget {
  final String detalle;

  const _VistaErrorFirestore({required this.detalle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 36,
                color: AppColors.pendiente,
              ),
              const SizedBox(height: 8),
              const Text(
                'No se pudo conectar con Firestore',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                detalle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

(Color, Color) _obtenerEstiloEstado(String estado) {
  switch (estado) {
    case 'Resuelto':
      return (AppColors.resuelto, AppColors.resueltoBg);
    case 'En revisión':
      return (AppColors.enRevision, AppColors.enRevisionBg);
    default:
      return (AppColors.pendiente, AppColors.pendienteBg);
  }
}

String _formatearFecha(DateTime fecha) {
  final dia = fecha.day.toString().padLeft(2, '0');
  final mes = fecha.month.toString().padLeft(2, '0');
  final hora = fecha.hour.toString().padLeft(2, '0');
  final minuto = fecha.minute.toString().padLeft(2, '0');
  return '$dia/$mes/${fecha.year} $hora:$minuto';
}

void _mostrarDetalleReporte(BuildContext context, ReporteEscolar reporte) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      reporte.titulo,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(sheetContext),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${reporte.categoria} · Prioridad ${reporte.prioridad}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                reporte.descripcion,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Ubicación: ${reporte.ubicacion}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                'Reportado por: ${reporte.reportadoPor}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Actualizar estado:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['Pendiente', 'En revisión', 'Resuelto'].map((estado) {
                  final esActual = reporte.estado == estado;
                  return ChoiceChip(
                    label: Text(estado),
                    selected: esActual,
                    onSelected: (_) async {
                      await FirebaseFirestore.instance
                          .collection('reportes')
                          .doc(reporte.id)
                          .update({'estado': estado});
                      if (sheetContext.mounted) {
                        Navigator.pop(sheetContext);
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await FirebaseFirestore.instance
                        .collection('reportes')
                        .doc(reporte.id)
                        .delete();
                    if (sheetContext.mounted) {
                      Navigator.pop(sheetContext);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.urgente,
                    side: const BorderSide(color: AppColors.urgente),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Eliminar reporte'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}