// Flujo del ADMINISTRADOR (y del Personal con vista reducida).
// Es parte de alumno.dart (comparte colores y widgets): va en lib/admin.dart.
part of 'alumno.dart';

// ---------------------------------------------------------------------------
// WIDGETS COMPARTIDOS DEL ADMIN
// ---------------------------------------------------------------------------

class _Avatar extends StatelessWidget {
  final String nombre;
  final double size;
  const _Avatar(this.nombre, {this.size = 20});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: _C.azulBorde, shape: BoxShape.circle),
        child: Text(_iniciales(nombre), style: _t(size * 0.3 + 2, _w7, _C.primario)),
      );
}

class _ChipPrioridad extends StatelessWidget {
  final String prioridad;
  final bool seleccionado;
  final VoidCallback? onTap;
  const _ChipPrioridad(this.prioridad, {this.seleccionado = false, this.onTap});
  @override
  Widget build(BuildContext context) {
    final (fg, bg) = _estiloPrioridad(prioridad);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: seleccionado ? Border.all(color: fg, width: 1.5) : null,
        ),
        child: Text(prioridad, style: _t(10, _w6, fg)),
      ),
    );
  }
}

class _ChipEstadoSel extends StatelessWidget {
  final String estado;
  final bool seleccionado;
  final VoidCallback? onTap;
  const _ChipEstadoSel(this.estado, {this.seleccionado = false, this.onTap});
  @override
  Widget build(BuildContext context) {
    final (fg, bg) = _estiloEstado(estado);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          border: seleccionado ? Border.all(color: _C.primario, width: 1.5) : null,
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (seleccionado) ...[
            const SizedBox(width: 2),
            const Icon(Icons.check, size: 12, color: _C.primario),
            const SizedBox(width: 2),
          ],
          _Pill(estado, fg, bg),
        ]),
      ),
    );
  }
}

/// Notificación dentro de la app para el alumno autor del reporte.
Future<void> _avisarAlumno(_Rep r, String tipo, String titulo, String mensaje) async {
  if (r.uidAutor.isEmpty) return;
  try {
    await FirebaseFirestore.instance.collection('notificaciones').add({
      'uidDestino': r.uidAutor,
      'tipo': tipo,
      'titulo': titulo,
      'mensaje': mensaje,
      'leida': false,
      'fecha': FieldValue.serverTimestamp(),
    });
  } catch (_) {}
}

/// Cambia el estado de un reporte y avisa al alumno.
Future<void> _aplicarEstado(_Rep r, String estado) async {
  if (estado == r.estado) return;
  final datos = <String, dynamic>{'estado': estado};
  if (estado == 'En proceso') datos['fechaProceso'] = FieldValue.serverTimestamp();
  if (estado == 'Resuelto') datos['fechaResuelto'] = FieldValue.serverTimestamp();
  await FirebaseFirestore.instance.collection('reportes').doc(r.id).update(datos);
  if (estado == 'En proceso') {
    await _avisarAlumno(r, 'proceso', 'Tu reporte está en proceso',
        'El equipo revisa «${r.titulo}» en ${r.ubicacion}.');
  } else if (estado == 'Resuelto') {
    await _avisarAlumno(r, 'resuelto', '¡Un problema menos!', 'Se resolvió «${r.titulo}» en ${r.ubicacion}.');
  }
}

// ---------------------------------------------------------------------------
// CONTENEDOR DEL ADMINISTRADOR / PERSONAL
// ---------------------------------------------------------------------------

class AdminShell extends StatefulWidget {
  final String uid;
  final String nombre;
  final String correo;
  final bool esPersonal;

  const AdminShell({
    super.key,
    required this.uid,
    required this.nombre,
    required this.correo,
    this.esPersonal = false,
  });

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _tab = 0;
  String _filtroInicial = 'Todos';
  int _versionFiltro = 0;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _repStream;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _notifStream;

  static const _items = [
    (Icons.home_outlined, 'Panel'),
    (Icons.format_list_bulleted, 'Reportes'),
    (Icons.bar_chart_rounded, 'Estadísticas'),
    (Icons.person_outline, 'Perfil'),
  ];

  @override
  void initState() {
    super.initState();
    final db = FirebaseFirestore.instance;
    _repStream = db.collection('reportes').snapshots();
    _notifStream =
        db.collection('notificaciones').where('uidDestino', isEqualTo: widget.uid).snapshots();
  }

  void _abrir(_Rep r, List<_Rep> todos) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _AdminDetalle(
        repId: r.id,
        adminNombre: widget.nombre,
        todos: todos,
        esPersonal: widget.esPersonal,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.fondo,
      body: SafeArea(
        bottom: false,
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _repStream,
          builder: (context, snap) {
            if (snap.hasError) {
              return _vacio(Icons.cloud_off_outlined, 'No se pudieron cargar los reportes',
                  '${snap.error}');
            }
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            var todos = _repsDe(snap.data);
            if (widget.esPersonal) {
              todos = todos.where((r) => r.responsableUid == widget.uid).toList();
            }
            return IndexedStack(index: _tab, children: [
              _AdminPanel(
                nombre: widget.nombre,
                uid: widget.uid,
                reps: todos,
                notifStream: _notifStream,
                esPersonal: widget.esPersonal,
                onAbrir: (r) => _abrir(r, todos),
                onAtenderTodos: () => setState(() {
                  _filtroInicial = 'Pendiente';
                  _versionFiltro++;
                  _tab = 1;
                }),
              ),
              _AdminReportes(
                key: ValueKey('rep$_versionFiltro'),
                reps: todos,
                filtroInicial: _filtroInicial,
                adminNombre: widget.nombre,
                esPersonal: widget.esPersonal,
                onAbrir: (r) => _abrir(r, todos),
              ),
              _TabEstadisticas(
                  reps: todos,
                  subtitulo: widget.esPersonal
                      ? 'Resumen de tus reportes asignados.'
                      : 'Resumen de todos los reportes.'),
              _AdminPerfil(
                uid: widget.uid,
                nombre: widget.nombre,
                correo: widget.correo,
                esPersonal: widget.esPersonal,
              ),
            ]);
          },
        ),
      ),
      bottomNavigationBar: _BarraInferior(
        index: _tab,
        items: _items,
        onTap: (i) => setState(() => _tab = i),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PANEL
// ---------------------------------------------------------------------------

class _AdminPanel extends StatelessWidget {
  final String nombre;
  final String uid;
  final List<_Rep> reps;
  final bool esPersonal;
  final Stream<QuerySnapshot<Map<String, dynamic>>> notifStream;
  final void Function(_Rep) onAbrir;
  final VoidCallback onAtenderTodos;

  const _AdminPanel({
    required this.nombre,
    required this.uid,
    required this.reps,
    required this.esPersonal,
    required this.notifStream,
    required this.onAbrir,
    required this.onAtenderTodos,
  });

  @override
  Widget build(BuildContext context) {
    final pend = reps.where((r) => r.estado == 'Pendiente').length;
    final proc = reps.where((r) => r.estado == 'En proceso').length;
    final res = reps.where((r) => r.estado == 'Resuelto').length;
    final activos = reps.where((r) => r.activo).toList();
    final sinAsignar = activos.where((r) => r.sinAsignar).toList();

    // Lo urgente: activos Urgente/Alta agrupados por categoría (el grupo más grande primero)
    final urgentes = activos.where((r) => r.prioridad == 'Urgente' || r.prioridad == 'Alta').toList();
    final porCat = <String, List<_Rep>>{};
    for (final r in urgentes) {
      porCat.putIfAbsent(r.categoria, () => []).add(r);
    }
    final grupos = porCat.entries.toList()..sort((a, b) => b.value.length.compareTo(a.value.length));
    final nUrg = urgentes.where((r) => r.prioridad == 'Urgente').length;
    final nAlta = urgentes.where((r) => r.prioridad == 'Alta').length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                  color: _C.tarjeta,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _C.borde)),
              child: const Icon(Icons.menu, size: 18, color: _C.texto),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(esPersonal ? 'Mi panel' : 'Panel administrador',
                    style: _t(20, _w7, _C.texto)),
                const SizedBox(height: 2),
                Text('${activos.length} reportes activos', style: _t(12, _w5, _C.textoSec)),
              ]),
            ),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: notifStream,
              builder: (context, s) {
                final sinLeer =
                    (s.data?.docs ?? []).where((d) => d.data()['leida'] != true).length;
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => _PantallaNotificaciones(uid: uid, stream: notifStream))),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: _C.tarjeta,
                        shape: BoxShape.circle,
                        border: Border.all(color: _C.borde)),
                    child: Stack(alignment: Alignment.center, children: [
                      const Icon(Icons.notifications_none, size: 22, color: _C.texto),
                      if (sinLeer > 0)
                        Positioned(
                          top: 9,
                          right: 10,
                          child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                  color: _C.primario, shape: BoxShape.circle)),
                        ),
                    ]),
                  ),
                );
              },
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(children: [
            Expanded(child: _statAdmin('Pendientes', pend)),
            const SizedBox(width: 12),
            Expanded(child: _statAdmin('En proceso', proc)),
            const SizedBox(width: 12),
            Expanded(child: _statAdmin('Resueltos', res)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Requiere atención ahora', style: _t(17, _w7, _C.texto)),
            Text('${sinAsignar.length} sin asignar', style: _t(11, _w4, _C.textoSec)),
          ]),
        ),
        if (grupos.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: _cardDeco(),
              child: Row(children: [
                const Icon(Icons.check_circle_outline, color: _C.verde),
                const SizedBox(width: 10),
                Expanded(
                    child: Text('Nada urgente por ahora.', style: _t(13, _w5, _C.texto))),
              ]),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Urgente', style: _t(12, _w7, _C.rojo)),
                Text('${_plural(nUrg, 'urgente', 'urgentes')} · $nAlta alta',
                    style: _t(10, _w4, _C.textoSec)),
              ]),
              const SizedBox(height: 6),
              _TarjetaCategoria(
                categoria: grupos.first.key,
                reps: grupos.first.value,
                color: _C.rojo,
                fondoApilado: _C.rojoBg,
                onAbrir: onAbrir,
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 40,
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: _C.tarjeta,
                    side: const BorderSide(color: _C.borde),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: onAtenderTodos,
                  child: Text('Atender todos', style: _t(16, _w5, _C.primario)),
                ),
              ),
            ]),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Reportes recientes', style: _t(16, _w7, _C.texto)),
            Text('Más recientes', style: _t(10, _w4, _C.textoSec)),
          ]),
        ),
        if (reps.isEmpty)
          _vacio(Icons.inbox_outlined, 'Aún no hay reportes',
              'Cuando los alumnos envíen reportes, aparecerán aquí.'),
        for (final r in reps.take(6))
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onAbrir(r),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: _cardDeco(),
                child: Row(children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: _estiloEstado(r.estado).$2,
                        borderRadius: BorderRadius.circular(10)),
                    child: Icon(
                        r.estado == 'Pendiente'
                            ? Icons.error_outline
                            : (r.estado == 'En proceso' ? Icons.settings_outlined : Icons.check_circle_outline),
                        size: 20,
                        color: _estiloEstado(r.estado).$1),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r.titulo, style: _t(14, _w7, _C.texto)),
                      const SizedBox(height: 4),
                      Text('${r.ubicacion.isEmpty ? 'Sin ubicación' : r.ubicacion} · ${_hace(r.fecha)}',
                          style: _t(12, _w4, _C.textoSec)),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  _ChipEstado(r.estado),
                ]),
              ),
            ),
          ),
      ],
    );
  }

  Widget _statAdmin(String t, int n) => Container(
        height: 88,
        padding: const EdgeInsets.all(12),
        decoration: _cardDeco(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t, style: _t(12, _w6, _C.textoSec)),
          const SizedBox(height: 8),
          Text('$n', style: _t(24, _w7, _C.texto)),
        ]),
      );
}

// ---------------------------------------------------------------------------
// REPORTES (lista / agrupada / selección múltiple / filtros)
// ---------------------------------------------------------------------------

class _AdminReportes extends StatefulWidget {
  final List<_Rep> reps;
  final String filtroInicial;
  final String adminNombre;
  final bool esPersonal;
  final void Function(_Rep) onAbrir;
  const _AdminReportes({
    super.key,
    required this.reps,
    required this.filtroInicial,
    required this.adminNombre,
    required this.esPersonal,
    required this.onAbrir,
  });
  @override
  State<_AdminReportes> createState() => _AdminReportesState();
}

class _AdminReportesState extends State<_AdminReportes> {
  String _q = '';
  late String _estado = widget.filtroInicial;
  String? _prio;
  String? _cat;
  String _resp = 'Todos'; // Todos | Sin asignar | Asignados
  bool _agrupada = false;
  bool _seleccion = false;
  final Set<String> _sel = {};
  final Set<String> _abiertas = {};

  List<_Rep> get _filtrados {
    final q = _q.trim().toLowerCase();
    return widget.reps.where((r) {
      if (_estado != 'Todos' && r.estado != _estado) return false;
      if (_prio != null && r.prioridad != _prio) return false;
      if (_cat != null && r.categoria != _cat) return false;
      if (_resp == 'Sin asignar' && !r.sinAsignar) return false;
      if (_resp == 'Asignados' && r.sinAsignar) return false;
      if (q.isEmpty) return true;
      return r.titulo.toLowerCase().contains(q) ||
          r.ubicacion.toLowerCase().contains(q) ||
          r.autor.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _filtros() async {
    String? prio = _prio, cat = _cat;
    String resp = _resp;
    final cats = widget.reps.map((r) => r.categoria).toSet().toList()..sort();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _C.tarjeta,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setM) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(
                child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                        color: _C.bordeSuave, borderRadius: BorderRadius.circular(999)))),
            const SizedBox(height: 14),
            Text('Filtros', style: _t(20, _w7, _C.texto)),
            const SizedBox(height: 16),
            Text('Prioridad', style: _t(12, _w6, _C.texto)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final p in _prioridades)
                _ChipPrioridad(p,
                    seleccionado: prio == p, onTap: () => setM(() => prio = prio == p ? null : p)),
            ]),
            const SizedBox(height: 16),
            Text('Categoría', style: _t(12, _w6, _C.texto)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final c in cats)
                GestureDetector(
                  onTap: () => setM(() => cat = cat == c ? null : c),
                  child: Container(
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: cat == c ? _C.azulBorde : _C.tarjeta,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: cat == c ? _C.primario : _C.borde),
                    ),
                    child: Text(c, style: _t(11, _w5, cat == c ? _C.primario : _C.texto)),
                  ),
                ),
            ]),
            const SizedBox(height: 16),
            Text('Responsable', style: _t(12, _w6, _C.texto)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              for (final r in ['Todos', 'Sin asignar', 'Asignados'])
                GestureDetector(
                  onTap: () => setM(() => resp = r),
                  child: Container(
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: resp == r ? _C.azulBorde : _C.tarjeta,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: resp == r ? _C.primario : _C.borde),
                    ),
                    child: Text(r, style: _t(11, _w5, resp == r ? _C.primario : _C.texto)),
                  ),
                ),
            ]),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    prio = null;
                    cat = null;
                    resp = 'Todos';
                    Navigator.pop(ctx, true);
                  },
                  child: const Text('Limpiar'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _C.primario),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Aplicar'),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
    if (ok == true) {
      setState(() {
        _prio = prio;
        _cat = cat;
        _resp = resp;
      });
    }
  }

  void _salirSeleccion() => setState(() {
        _seleccion = false;
        _sel.clear();
      });

  Future<void> _estadoEnLote() async {
    final elegidos = widget.reps.where((r) => _sel.contains(r.id)).toList();
    String? nuevo;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: _C.tarjeta,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setM) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Cambiar estado', style: _t(20, _w7, _C.texto)),
            const SizedBox(height: 4),
            Text(_plural(elegidos.length, 'reporte seleccionado', 'reportes seleccionados'),
                style: _t(12, _w4, _C.textoSec)),
            const SizedBox(height: 16),
            for (final e in ['Pendiente', 'En proceso', 'Resuelto'])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setM(() => nuevo = e),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: _cardDeco(
                        color: nuevo == e ? _C.azulBg : _C.tarjeta,
                        borde: nuevo == e ? _C.primario : _C.borde),
                    child: Row(children: [
                      _ChipEstado(e),
                      const Spacer(),
                      Icon(nuevo == e ? Icons.radio_button_checked : Icons.radio_button_off,
                          color: nuevo == e ? _C.primario : _C.bordeSuave),
                    ]),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            _BotonPrimario('Aplicar a ${elegidos.length}',
                onTap: nuevo == null ? null : () => Navigator.pop(ctx, true)),
          ]),
        ),
      ),
    );
    if (ok == true && nuevo != null) {
      for (final r in elegidos) {
        await _aplicarEstado(r, nuevo!);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Estado actualizado en ${elegidos.length} reportes.')));
        _salirSeleccion();
      }
    }
  }

  Future<void> _asignarEnLote() async {
    final elegidos = widget.reps.where((r) => _sel.contains(r.id)).toList();
    final hecho = await _mostrarAsignar(context, elegidos, widget.reps);
    if (hecho == true) _salirSeleccion();
  }

  @override
  Widget build(BuildContext context) {
    final lista = _filtrados;
    final activos = lista.where((r) => r.activo).length;

    return Stack(children: [
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const _EncabezadoTab('Reportes', 'Gestiona las mejoras de tu escuela.'),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(16, 4, 16, _seleccion ? 120 : 24),
            children: [
              Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: _cardDeco(),
                child: Row(children: [
                  const Icon(Icons.search, size: 18, color: _C.textoSec),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _q = v),
                      style: _t(13, _w4, _C.texto),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        isCollapsed: true,
                        hintText: 'Buscar por título o ubicación',
                        hintStyle: _t(13, _w4, _C.textoSec),
                      ),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  for (final f in ['Todos', 'Pendiente', 'En proceso', 'Resuelto']) ...[
                    GestureDetector(
                      onTap: () => setState(() => _estado = f),
                      child: Container(
                        height: 34,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _estado == f ? _C.primario : _C.tarjeta,
                          borderRadius: BorderRadius.circular(999),
                          border: _estado == f ? null : Border.all(color: _C.borde),
                        ),
                        child: Text(f,
                            style: _t(12, _w6, _estado == f ? Colors.white : _C.texto)),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                ]),
              ),
              const SizedBox(height: 10),
              Row(children: [
                _chipFiltro(_prio ?? 'Prioridad', _prio != null),
                const SizedBox(width: 6),
                _chipFiltro(_cat ?? 'Categoría', _cat != null),
                const SizedBox(width: 6),
                _chipFiltro(_resp == 'Todos' ? 'Responsable' : _resp, _resp != 'Todos'),
                const Spacer(),
                GestureDetector(
                  onTap: _filtros,
                  child: Row(children: [
                    const Icon(Icons.tune, size: 14, color: _C.primario),
                    const SizedBox(width: 4),
                    Text('Filtros', style: _t(11, _w6, _C.primario)),
                  ]),
                ),
              ]),
              const SizedBox(height: 12),
              Container(
                height: 34,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                    color: _C.gris, borderRadius: BorderRadius.circular(10)),
                child: Row(children: [
                  _vista('Lista', Icons.view_list_outlined, !_agrupada, () => setState(() => _agrupada = false)),
                  _vista('Agrupada por categoría', Icons.layers_outlined, _agrupada,
                      () => setState(() => _agrupada = true)),
                ]),
              ),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('${_plural(lista.length, 'reporte', 'reportes')} · ${_plural(activos, 'activo', 'activos')}',
                    style: _t(12, _w6, _C.texto)),
                GestureDetector(
                  onTap: () => _seleccion ? _salirSeleccion() : setState(() => _seleccion = true),
                  child: Text(_seleccion ? 'Cancelar' : 'Seleccionar',
                      style: _t(11, _w6, _C.primario)),
                ),
              ]),
              const SizedBox(height: 12),
              if (lista.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 30),
                  child: _vacio(Icons.search_off, 'Sin resultados',
                      'Prueba con otro texto o ajusta los filtros.'),
                ),
              if (!_agrupada)
                for (final r in lista)
                  Padding(padding: const EdgeInsets.only(bottom: 10), child: _tarjeta(r))
              else
                ..._grupos(lista),
            ],
          ),
        ),
      ]),
      if (_seleccion)
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            decoration: const BoxDecoration(
              color: _C.fondo,
              border: Border(top: BorderSide(color: _C.bordeSuave)),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(_plural(_sel.length, 'seleccionado', 'seleccionados'),
                    style: _t(12, _w6, _C.texto)),
                GestureDetector(
                  onTap: () => setState(() {
                    if (_sel.length == lista.length) {
                      _sel.clear();
                    } else {
                      _sel.addAll(lista.map((e) => e.id));
                    }
                  }),
                  child: Text(_sel.length == lista.length ? 'Quitar todos' : 'Seleccionar todos',
                      style: _t(11, _w6, _C.primario)),
                ),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                if (!widget.esPersonal) ...[
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                            backgroundColor: _C.primario,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: _sel.isEmpty ? null : _asignarEnLote,
                        child: Text('Asignar', style: _t(13, _w6, Colors.white)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          backgroundColor: _C.tarjeta,
                          side: const BorderSide(color: _C.borde),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      onPressed: _sel.isEmpty ? null : _estadoEnLote,
                      child: Text('Cambiar estado', style: _t(13, _w6, _C.primario)),
                    ),
                  ),
                ),
              ]),
            ]),
          ),
        ),
    ]);
  }

  Widget _chipFiltro(String t, bool activo) => GestureDetector(
        onTap: _filtros,
        child: Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: activo ? _C.azulBorde : _C.tarjeta,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: activo ? _C.primario : _C.borde),
          ),
          child: Row(children: [
            Text(t, style: _t(11, _w5, activo ? _C.primario : _C.textoSec)),
            Icon(Icons.expand_more, size: 14, color: activo ? _C.primario : _C.textoSec),
          ]),
        ),
      );

  Widget _vista(String t, IconData i, bool sel, VoidCallback onTap) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
                color: sel ? _C.tarjeta : Colors.transparent,
                borderRadius: BorderRadius.circular(8)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(i, size: 14, color: sel ? _C.primario : _C.textoSec),
              const SizedBox(width: 6),
              Flexible(
                  child: Text(t,
                      overflow: TextOverflow.ellipsis,
                      style: _t(11, _w6, sel ? _C.primario : _C.textoSec))),
            ]),
          ),
        ),
      );

  List<Widget> _grupos(List<_Rep> lista) {
    final porCat = <String, List<_Rep>>{};
    for (final r in lista) {
      porCat.putIfAbsent(r.categoria, () => []).add(r);
    }
    return [
      for (final e in porCat.entries)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            decoration: _cardDeco(),
            child: Column(children: [
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(
                    () => _abiertas.contains(e.key) ? _abiertas.remove(e.key) : _abiertas.add(e.key)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                          color: _C.azulBg, borderRadius: BorderRadius.circular(10)),
                      child: Icon(_iconoCategoria(e.key), size: 18, color: _C.primario),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(e.key, style: _t(14, _w7, _C.texto)),
                        const SizedBox(height: 3),
                        Text(
                            '${e.value.where((r) => r.estado == 'Pendiente').length} pendientes · ${e.value.where((r) => r.sinAsignar && r.activo).length} sin asignar',
                            style: _t(10, _w4, _C.textoSec)),
                      ]),
                    ),
                    _Pill(_plural(e.value.length, 'reporte', 'reportes'), _C.primario, _C.azulBg,
                        hPad: 7, vPad: 3),
                    const SizedBox(width: 6),
                    Icon(_abiertas.contains(e.key) ? Icons.expand_less : Icons.expand_more,
                        size: 16, color: _C.textoSec),
                  ]),
                ),
              ),
              if (_abiertas.contains(e.key))
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                  child: Column(children: [
                    for (final r in e.value)
                      Padding(padding: const EdgeInsets.only(top: 8), child: _tarjeta(r)),
                  ]),
                ),
            ]),
          ),
        ),
    ];
  }

  Widget _tarjeta(_Rep r) {
    final marcado = _sel.contains(r.id);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        if (_seleccion) {
          setState(() => marcado ? _sel.remove(r.id) : _sel.add(r.id));
        } else {
          widget.onAbrir(r);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: _cardDeco(
            color: marcado ? _C.azulBg : _C.tarjeta, borde: marcado ? _C.primario : _C.borde),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            if (_seleccion) ...[
              Icon(marcado ? Icons.check_circle : Icons.radio_button_unchecked,
                  size: 20, color: marcado ? _C.primario : _C.bordeSuave),
              const SizedBox(width: 8),
            ],
            Expanded(child: Text(r.titulo, style: _t(14, _w7, _C.texto, h: 1.4))),
            if (!_seleccion) const Icon(Icons.chevron_right, size: 16, color: _C.textoSec),
          ]),
          const SizedBox(height: 7),
          Text('${r.autor.isEmpty ? 'Alumno' : r.autor} · ${_hace(r.fecha)}',
              style: _t(11, _w4, _C.textoSec)),
          const SizedBox(height: 7),
          Row(children: [
            Expanded(child: Text(r.categoria, style: _t(11, _w4, _C.textoSec))),
            _ChipPrioridad(r.prioridad),
            const SizedBox(width: 6),
            _ChipEstado(r.estado),
          ]),
          const SizedBox(height: 7),
          Row(children: [
            const Icon(Icons.location_on_outlined, size: 13, color: _C.textoSec),
            const SizedBox(width: 5),
            Expanded(
                child: Text(r.ubicacion.isEmpty ? 'Sin ubicación' : r.ubicacion,
                    style: _t(11, _w4, _C.textoSec))),
          ]),
          const SizedBox(height: 7),
          Container(
            padding: const EdgeInsets.only(top: 6),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: _C.bordeSuave))),
            child: Row(children: [
              r.sinAsignar
                  ? const Icon(Icons.person_outline, size: 16, color: _C.textoSec)
                  : _Avatar(r.responsable, size: 20),
              const SizedBox(width: 6),
              Expanded(
                  child: Text(r.sinAsignar ? 'Sin asignar' : r.responsable,
                      style: _t(11, _w4, _C.textoSec))),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// HOJA «ASIGNAR REPORTE» (uno o varios)
// ---------------------------------------------------------------------------

Future<bool?> _mostrarAsignar(BuildContext context, List<_Rep> reps, List<_Rep> todos) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: _C.tarjeta,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => _HojaAsignar(reps: reps, todos: todos),
  );
}

class _HojaAsignar extends StatefulWidget {
  final List<_Rep> reps;
  final List<_Rep> todos;
  const _HojaAsignar({required this.reps, required this.todos});
  @override
  State<_HojaAsignar> createState() => _HojaAsignarState();
}

class _HojaAsignarState extends State<_HojaAsignar> {
  late final Future<QuerySnapshot<Map<String, dynamic>>> _personal;
  String? _uid;
  String _nombre = '';
  DateTime _fecha = DateTime.now().add(const Duration(days: 1));
  final _nota = TextEditingController();
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _personal = FirebaseFirestore.instance
        .collection('usuarios')
        .where('rol', isEqualTo: 'Personal')
        .get();
    if (widget.reps.length == 1 && widget.reps.first.responsableUid.isNotEmpty) {
      _uid = widget.reps.first.responsableUid;
      _nombre = widget.reps.first.responsable;
    }
  }

  @override
  void dispose() {
    _nota.dispose();
    super.dispose();
  }

  Future<void> _confirmar() async {
    if (_uid == null) return;
    setState(() => _guardando = true);
    final db = FirebaseFirestore.instance;
    try {
      final batch = db.batch();
      for (final r in widget.reps) {
        batch.update(db.collection('reportes').doc(r.id), {
          'responsable': _nombre,
          'responsableUid': _uid,
          'fechaEstimada': Timestamp.fromDate(_fecha),
          if (_nota.text.trim().isNotEmpty) 'notaAsignacion': _nota.text.trim(),
        });
      }
      await batch.commit();
      for (final r in widget.reps) {
        await _avisarAlumno(r, 'asignado', 'Seguimos trabajando',
            'Tu reporte «${r.titulo}» ya fue asignado a $_nombre.');
      }
      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(widget.reps.length == 1
              ? 'Asignado a $_nombre.'
              : '${widget.reps.length} reportes asignados a $_nombre.')));
    } catch (e) {
      if (mounted) {
        setState(() => _guardando = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('No se pudo asignar: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final subt = widget.reps.length == 1
        ? '${widget.reps.first.titulo} · ${widget.reps.first.folio}'
        : _plural(widget.reps.length, 'reporte seleccionado', 'reportes seleccionados');
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(
              child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                      color: _C.bordeSuave, borderRadius: BorderRadius.circular(999)))),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Asignar reporte', style: _t(20, _w7, _C.texto)),
                const SizedBox(height: 4),
                Text(subt, style: _t(12, _w4, _C.textoSec)),
              ]),
            ),
            IconButton(
                onPressed: () => Navigator.pop(context, false),
                icon: const Icon(Icons.close, color: _C.textoSec)),
          ]),
          const SizedBox(height: 16),
          Text('Seleccionar responsable', style: _t(12, _w6, _C.texto)),
          const SizedBox(height: 8),
          FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
            future: _personal,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                    padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
              }
              final docs = snap.data?.docs ?? [];
              if (docs.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: _cardDeco(color: _C.naranjaBg, borde: _C.naranjaBg),
                  child: Text(
                      'Aún no hay personal registrado. Ve a Perfil → Gestionar personal y cambia el rol de alguien a «Personal».',
                      style: _t(12, _w4, _C.naranja, h: 1.4)),
                );
              }
              return Column(children: [
                for (final d in docs)
                  Builder(builder: (_) {
                    final m = d.data();
                    final nom = (m['nombre'] ?? m['correo'] ?? 'Personal').toString();
                    final esp = (m['especialidad'] ?? 'Personal').toString();
                    final nAct = widget.todos
                        .where((r) => r.responsableUid == d.id && r.activo)
                        .length;
                    final sel = _uid == d.id;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => setState(() {
                          _uid = d.id;
                          _nombre = nom;
                        }),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: _cardDeco(
                              color: sel ? _C.azulBg : _C.tarjeta,
                              borde: sel ? _C.primario : _C.borde),
                          child: Row(children: [
                            _Avatar(nom, size: 38),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(nom, style: _t(13, _w6, _C.texto)),
                                const SizedBox(height: 3),
                                Text('$esp · ${_plural(nAct, 'activo', 'activos')}',
                                    style: _t(11, _w4, _C.textoSec)),
                              ]),
                            ),
                            Icon(sel ? Icons.radio_button_checked : Icons.radio_button_off,
                                color: sel ? _C.primario : _C.bordeSuave),
                          ]),
                        ),
                      ),
                    );
                  }),
              ]);
            },
          ),
          const SizedBox(height: 12),
          Text('Fecha estimada de solución', style: _t(12, _w6, _C.texto)),
          const SizedBox(height: 6),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _fecha,
                firstDate: DateTime.now().subtract(const Duration(days: 1)),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (d != null) setState(() => _fecha = d);
            },
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10), border: Border.all(color: _C.borde)),
              child: Row(children: [
                const Icon(Icons.calendar_month_outlined, size: 18, color: _C.textoSec),
                const SizedBox(width: 8),
                Expanded(
                    child: Text('${_fecha.day} ${_mesesCortos[_fecha.month - 1]} ${_fecha.year}',
                        style: _t(13, _w4, _C.texto))),
                const Icon(Icons.expand_more, size: 16, color: _C.textoSec),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Text('Nota opcional', style: _t(12, _w6, _C.texto)),
          const SizedBox(height: 6),
          TextField(
            controller: _nota,
            maxLines: 2,
            style: _t(12, _w4, _C.texto),
            decoration: InputDecoration(
              hintText: 'Añadir indicaciones para el responsable…',
              hintStyle: _t(12, _w4, _C.textoSec),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _C.borde)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _C.borde)),
            ),
          ),
          const SizedBox(height: 10),
          Text('Asignar no cambia el estado del reporte.', style: _t(11, _w4, _C.textoSec)),
          const SizedBox(height: 14),
          _BotonPrimario('Confirmar asignación',
              onTap: _uid == null ? null : _confirmar, cargando: _guardando),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// DETALLE DE REPORTE (ADMIN)
// ---------------------------------------------------------------------------

class _AdminDetalle extends StatefulWidget {
  final String repId;
  final String adminNombre;
  final List<_Rep> todos;
  final bool esPersonal;
  const _AdminDetalle({
    required this.repId,
    required this.adminNombre,
    required this.todos,
    required this.esPersonal,
  });
  @override
  State<_AdminDetalle> createState() => _AdminDetalleState();
}

class _AdminDetalleState extends State<_AdminDetalle> {
  String? _estado;
  String? _prio;
  bool _guardando = false;
  final _nota = TextEditingController();
  final _mensaje = TextEditingController();

  DocumentReference<Map<String, dynamic>> get _ref =>
      FirebaseFirestore.instance.collection('reportes').doc(widget.repId);

  @override
  void dispose() {
    _nota.dispose();
    _mensaje.dispose();
    super.dispose();
  }

  void _msg(String t) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  Future<void> _guardar(_Rep r, {String? forzarEstado}) async {
    setState(() => _guardando = true);
    try {
      final nuevoEstado = forzarEstado ?? _estado ?? r.estado;
      final nuevaPrio = _prio ?? r.prioridad;
      if (nuevaPrio != r.prioridad) await _ref.update({'prioridad': nuevaPrio});
      await _aplicarEstado(r, nuevoEstado);
      if (mounted) {
        setState(() {
          _estado = null;
          _prio = null;
          _guardando = false;
        });
        _msg('Cambios guardados.');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _guardando = false);
        _msg('No se pudo guardar: $e');
      }
    }
  }

  Future<void> _enviarNota() async {
    final t = _nota.text.trim();
    if (t.isEmpty) return;
    await _ref.update({
      'notasInternas': FieldValue.arrayUnion([
        {'autor': widget.adminNombre, 'texto': t, 'fecha': Timestamp.now()}
      ])
    });
    _nota.clear();
  }

  Future<void> _enviarMensaje(_Rep r) async {
    final t = _mensaje.text.trim();
    if (t.isEmpty) return;
    await _ref.update({
      'comentarios': FieldValue.arrayUnion([
        {'autor': 'Administración', 'texto': t, 'fecha': Timestamp.now()}
      ])
    });
    await _avisarAlumno(r, 'recibido', 'Nuevo mensaje', 'Administración respondió en «${r.titulo}»: $t');
    _mensaje.clear();
  }

  Widget _campoEnvio(TextEditingController c, String hint, VoidCallback onSend) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8), border: Border.all(color: _C.bordeSuave)),
        child: Row(children: [
          Expanded(
            child: TextField(
              controller: c,
              style: _t(12, _w4, _C.texto),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: hint,
                hintStyle: _t(12, _w4, _C.textoSec),
              ),
            ),
          ),
          IconButton(
              onPressed: onSend,
              icon: const Icon(Icons.send_outlined, size: 18, color: _C.primario)),
        ]),
      );

  Widget _seccion(String titulo, IconData icono, {required List<Widget> hijos, String? sub}) =>
      Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: _cardDeco(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icono, size: 16, color: _C.primario),
            const SizedBox(width: 6),
            Text(titulo, style: _t(14, _w7, _C.texto)),
          ]),
          if (sub != null) ...[
            const SizedBox(height: 6),
            Text(sub, style: _t(11, _w4, _C.textoSec)),
          ],
          const SizedBox(height: 10),
          ...hijos,
        ]),
      );

  Widget _burbuja(Map<String, dynamic> m, {required bool azul}) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: azul ? _C.azulBg : _C.gris, borderRadius: BorderRadius.circular(8)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
              '${m['autor'] ?? ''}${m['fecha'] is Timestamp ? ' · ${_fechaHora((m['fecha'] as Timestamp).toDate())}' : ''}',
              style: _t(11, _w6, azul ? _C.primario : _C.texto)),
          const SizedBox(height: 5),
          Text('${m['texto'] ?? ''}', style: _t(12, _w4, _C.texto, h: 1.4)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.fondo,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: _ref.snapshots(),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            if (!(snap.data?.exists ?? false)) {
              return Column(children: [
                const _EncabezadoVolver('Detalle de reporte'),
                Expanded(
                    child: _vacio(Icons.search_off, 'Reporte no disponible', 'Este reporte ya no existe.')),
              ]);
            }
            final r = _Rep.from(snap.data!);
            final estado = _estado ?? r.estado;
            final prio = _prio ?? r.prioridad;
            final hayCambios = estado != r.estado || prio != r.prioridad;
            final (pfg, pbg) = _estiloPrioridad(r.prioridad);

            return Column(children: [
              const _EncabezadoVolver('Detalle de reporte'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        height: 130,
                        child: Stack(fit: StackFit.expand, children: [
                          r.foto != null
                              ? Image.memory(r.foto!, fit: BoxFit.cover)
                              : Container(
                                  color: _C.azulBg,
                                  child: Icon(_iconoCategoria(r.categoria), size: 44, color: _C.primario)),
                          Positioned(
                            left: 10,
                            top: 10,
                            child: _Pill('${r.folio} · ${_fechaHora(r.fecha)}', _C.texto, Colors.white),
                          ),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(r.titulo, style: _t(20, _w7, _C.texto, h: 1.4)),
                    const SizedBox(height: 8),
                    Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      Container(
                        height: 30,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            color: _C.tarjeta,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: _C.borde)),
                        child: Text(r.categoria, style: _t(11, _w5, _C.textoSec)),
                      ),
                      _Pill(r.prioridad, pfg, pbg),
                      _ChipEstado(r.estado),
                    ]),
                    const SizedBox(height: 8),
                    if (r.ubicacion.isNotEmpty)
                      Row(children: [
                        const Icon(Icons.location_on_outlined, size: 14, color: _C.textoSec),
                        const SizedBox(width: 6),
                        Expanded(child: Text(r.ubicacion, style: _t(12, _w4, _C.textoSec))),
                      ]),
                    if (r.descripcion.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(r.descripcion, style: _t(12, _w4, _C.textoSec, h: 1.4)),
                    ],
                    const SizedBox(height: 12),
                    // Asignación
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: widget.esPersonal
                          ? null
                          : () => _mostrarAsignar(context, [r], widget.todos),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: _cardDeco(),
                        child: Row(children: [
                          Icon(r.sinAsignar ? Icons.person_add_alt_1_outlined : Icons.person_outline,
                              size: 24, color: _C.primario),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(r.sinAsignar ? 'Asignar a' : 'Asignado a',
                                  style: _t(10, _w4, _C.textoSec)),
                              const SizedBox(height: 2),
                              Text(
                                  r.sinAsignar
                                      ? 'Sin asignar'
                                      : '${r.responsable}${r.fechaEstimada != null ? ' · para el ${_fechaCorta(r.fechaEstimada!)}' : ''}',
                                  style: _t(13, _w6, _C.texto)),
                            ]),
                          ),
                          if (!widget.esPersonal)
                            const Icon(Icons.expand_more, size: 16, color: _C.textoSec),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Gestión
                    _seccion('Gestión del reporte', Icons.tune, hijos: [
                      Text('Estado', style: _t(11, _w6, _C.textoSec)),
                      const SizedBox(height: 6),
                      Wrap(spacing: 8, runSpacing: 6, children: [
                        for (final e in ['Pendiente', 'En proceso', 'Resuelto'])
                          _ChipEstadoSel(e,
                              seleccionado: estado == e, onTap: () => setState(() => _estado = e)),
                      ]),
                      const SizedBox(height: 12),
                      Text('Prioridad', style: _t(11, _w6, _C.textoSec)),
                      const SizedBox(height: 6),
                      Wrap(spacing: 8, runSpacing: 6, children: [
                        for (final p in ['Urgente', 'Alta', 'Media', 'Baja'])
                          _ChipPrioridad(p,
                              seleccionado: prio == p, onTap: () => setState(() => _prio = p)),
                      ]),
                    ]),
                    // Datos del alumno
                    FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                      future: r.uidAutor.isEmpty
                          ? null
                          : FirebaseFirestore.instance.collection('usuarios').doc(r.uidAutor).get(),
                      builder: (context, s) {
                        final u = s.data?.data() ?? {};
                        final nom = r.autor.isNotEmpty ? r.autor : (u['nombre'] ?? 'Alumno').toString();
                        final grupo = (u['grupo'] ?? '').toString();
                        final mat = (u['matricula'] ?? '').toString();
                        return Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: _cardDeco(),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              _Avatar(nom, size: 36),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(nom, style: _t(13, _w6, _C.texto)),
                                  const SizedBox(height: 3),
                                  Text(grupo.isEmpty ? 'Alumno' : grupo, style: _t(11, _w4, _C.textoSec)),
                                ]),
                              ),
                            ]),
                            if ((u['correo'] ?? '').toString().isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Text('${u['correo']}', style: _t(12, _w4, _C.textoSec)),
                            ],
                            if (mat.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text('Matrícula · $mat', style: _t(11, _w4, _C.textoSec)),
                            ],
                          ]),
                        );
                      },
                    ),
                    // Historial
                    _LineaTiempo(r: r),
                    const SizedBox(height: 12),
                    // Notas internas
                    _seccion('Comentarios internos', Icons.lock_outline,
                        sub: 'Solo visibles para administración y personal.',
                        hijos: [
                          for (final n in r.notasInternas) _burbuja(n, azul: false),
                          _campoEnvio(_nota, 'Escribir nota interna…', _enviarNota),
                        ]),
                    // Mensajes a la alumna
                    _seccion('Mensajes al alumno', Icons.chat_bubble_outline, hijos: [
                      for (final c in r.comentarios)
                        _burbuja(c, azul: (c['autor'] ?? '') == 'Administración'),
                      _campoEnvio(_mensaje, 'Escribir mensaje…', () => _enviarMensaje(r)),
                    ]),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                decoration: const BoxDecoration(
                  color: _C.fondo,
                  border: Border(top: BorderSide(color: _C.bordeSuave)),
                ),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  SizedBox(
                    height: 44,
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: _C.primario,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      onPressed: (_guardando || !hayCambios) ? null : () => _guardar(r),
                      child: _guardando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Text('Guardar cambios', style: _t(13, _w6, Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 44,
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          backgroundColor: _C.tarjeta,
                          side: const BorderSide(color: _C.borde),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      onPressed: (_guardando || r.estado == 'Resuelto')
                          ? null
                          : () => _guardar(r, forzarEstado: 'Resuelto'),
                      child: Text('Marcar como resuelto', style: _t(13, _w6, _C.primario)),
                    ),
                  ),
                ]),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PERFIL DEL ADMIN  +  GESTIONAR PERSONAL  +  GESTIONAR CATEGORÍAS
// ---------------------------------------------------------------------------

class _AdminPerfil extends StatelessWidget {
  final String uid;
  final String nombre;
  final String correo;
  final bool esPersonal;
  const _AdminPerfil(
      {required this.uid, required this.nombre, required this.correo, required this.esPersonal});

  Future<void> _editar(BuildContext context, Map<String, dynamic> d) async {
    final nom = TextEditingController(text: (d['nombre'] ?? nombre).toString());
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar perfil'),
        content: TextField(controller: nom, decoration: const InputDecoration(labelText: 'Nombre')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Guardar')),
        ],
      ),
    );
    if (ok != true || nom.text.trim().isEmpty) return;
    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(uid)
        .set({'nombre': nom.text.trim()}, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('usuarios').doc(uid).snapshots(),
      builder: (context, snap) {
        final d = snap.data?.data() ?? {};
        final nom = (d['nombre'] ?? nombre).toString();
        final notif = d['notificacionesActivas'] != false;

        Widget fila(IconData i, String t,
                {Widget? der, VoidCallback? onTap, bool borde = true}) =>
            InkWell(
              onTap: onTap,
              child: Container(
                height: 54,
                decoration: BoxDecoration(
                    border: borde ? const Border(top: BorderSide(color: _C.bordeSuave)) : null),
                child: Row(children: [
                  Icon(i, size: 20, color: _C.primario),
                  const SizedBox(width: 12),
                  Expanded(child: Text(t, style: _t(14, _w5, _C.texto))),
                  der ?? const Icon(Icons.chevron_right, size: 16, color: _C.textoSec),
                ]),
              ),
            );

        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const _EncabezadoTab('Mi perfil', 'Tu información y preferencias.'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: _cardDeco(r: 16),
                  child: Column(children: [
                    Container(
                      width: 76,
                      height: 76,
                      alignment: Alignment.center,
                      decoration:
                          const BoxDecoration(color: _C.azulBorde, shape: BoxShape.circle),
                      child: Text(_iniciales(nom), style: _t(26, _w7, _C.primario)),
                    ),
                    const SizedBox(height: 10),
                    Text(nom, textAlign: TextAlign.center, style: _t(20, _w7, _C.texto)),
                    const SizedBox(height: 10),
                    Text(correo, style: _t(12, _w4, _C.textoSec)),
                    const SizedBox(height: 10),
                    _Pill(esPersonal ? 'Personal de atención' : 'Administrador escolar',
                        _C.primario, _C.azulBg,
                        size: 11, hPad: 10),
                  ]),
                ),
                const SizedBox(height: 20),
                Text('CUENTA Y PREFERENCIAS', style: _t(12, _w6, _C.textoSec)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: _cardDeco(),
                  child: Column(children: [
                    fila(Icons.edit_outlined, 'Editar perfil',
                        borde: false, onTap: () => _editar(context, d)),
                    fila(Icons.notifications_none, 'Notificaciones',
                        der: Switch(
                          value: notif,
                          activeTrackColor: _C.primario,
                          onChanged: (v) => FirebaseFirestore.instance
                              .collection('usuarios')
                              .doc(uid)
                              .set({'notificacionesActivas': v}, SetOptions(merge: true)),
                        )),
                    if (!esPersonal)
                      fila(Icons.groups_outlined, 'Gestionar personal',
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => _GestionarPersonal(miUid: uid)))),
                    if (!esPersonal)
                      fila(Icons.sell_outlined, 'Gestionar categorías',
                          onTap: () => Navigator.of(context)
                              .push(MaterialPageRoute(builder: (_) => const _GestionarCategorias()))),
                    fila(Icons.help_outline, 'Ayuda',
                        onTap: () => showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Ayuda'),
                                content: const Text(
                                    'Revisa los reportes en «Reportes», asígnalos al personal, cambia su estado y responde al alumno desde el detalle.'),
                                actions: [
                                  TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('Entendido'))
                                ],
                              ),
                            )),
                  ]),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: _C.tarjeta,
                      side: const BorderSide(color: _C.borde),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => FirebaseAuth.instance.signOut(),
                    icon: const Icon(Icons.logout, size: 18, color: _C.rojo),
                    label: Text('Cerrar sesión', style: _t(14, _w6, _C.rojo)),
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                    child: Text('Reportes escolares · Versión 1.0',
                        style: _t(10, _w4, _C.textoSec))),
              ],
            ),
          ),
        ]);
      },
    );
  }
}

class _GestionarPersonal extends StatelessWidget {
  final String miUid;
  const _GestionarPersonal({required this.miUid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.fondo,
      body: SafeArea(
        child: Column(children: [
          const _EncabezadoVolver('Gestionar personal'),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                  'Cambia el rol de cada usuario. «Personal» aparece al asignar reportes.',
                  style: _t(12, _w4, _C.textoSec)),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance.collection('usuarios').snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snap.data!.docs.toList()
                  ..sort((a, b) => (a.data()['nombre'] ?? '')
                      .toString()
                      .toLowerCase()
                      .compareTo((b.data()['nombre'] ?? '').toString().toLowerCase()));
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    for (final d in docs)
                      Builder(builder: (_) {
                        final m = d.data();
                        final nom = (m['nombre'] ?? m['correo'] ?? 'Usuario').toString();
                        final rolActual = (m['rol'] ?? 'Alumno').toString();
                        final roles = ['Alumno', 'Personal', 'Administrador'];
                        final valor = roles.contains(rolActual) ? rolActual : null;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: _cardDeco(),
                          child: Row(children: [
                            _Avatar(nom, size: 38),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(nom, style: _t(13, _w6, _C.texto)),
                                const SizedBox(height: 2),
                                Text('${m['correo'] ?? ''}',
                                    overflow: TextOverflow.ellipsis,
                                    style: _t(11, _w4, _C.textoSec)),
                              ]),
                            ),
                            DropdownButton<String>(
                              value: valor,
                              hint: Text(rolActual, style: _t(12, _w5, _C.textoSec)),
                              underline: const SizedBox.shrink(),
                              style: _t(12, _w6, _C.primario),
                              items: [
                                for (final r in roles) DropdownMenuItem(value: r, child: Text(r)),
                              ],
                              onChanged: d.id == miUid
                                  ? null
                                  : (v) {
                                      if (v != null) d.reference.update({'rol': v});
                                    },
                            ),
                          ]),
                        );
                      }),
                  ],
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}

class _GestionarCategorias extends StatefulWidget {
  const _GestionarCategorias();
  @override
  State<_GestionarCategorias> createState() => _GestionarCategoriasState();
}

class _GestionarCategoriasState extends State<_GestionarCategorias> {
  List<String>? _lista;
  final _nueva = TextEditingController();

  DocumentReference<Map<String, dynamic>> get _ref =>
      FirebaseFirestore.instance.collection('config').doc('categorias');

  @override
  void initState() {
    super.initState();
    _ref.get().then((d) {
      final l = ((d.data()?['lista'] as List?) ?? const []).map((e) => e.toString()).toList();
      if (mounted) setState(() => _lista = l.isEmpty ? List.of(_categorias) : l);
    }).catchError((_) {
      if (mounted) setState(() => _lista = List.of(_categorias));
    });
  }

  @override
  void dispose() {
    _nueva.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    try {
      await _ref.set({'lista': _lista});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('No se pudo guardar: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = _lista;
    return Scaffold(
      backgroundColor: _C.fondo,
      body: SafeArea(
        child: Column(children: [
          const _EncabezadoVolver('Categorías'),
          Expanded(
            child: l == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      Text('Son las opciones que ven los alumnos al crear un reporte.',
                          style: _t(12, _w4, _C.textoSec)),
                      const SizedBox(height: 12),
                      for (final c in l)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
                          decoration: _cardDeco(),
                          child: Row(children: [
                            Icon(_iconoCategoria(c), size: 18, color: _C.primario),
                            const SizedBox(width: 10),
                            Expanded(child: Text(c, style: _t(13, _w5, _C.texto))),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20, color: _C.rojo),
                              onPressed: l.length <= 1
                                  ? null
                                  : () {
                                      setState(() => l.remove(c));
                                      _guardar();
                                    },
                            ),
                          ]),
                        ),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(
                          child: TextField(
                            controller: _nueva,
                            decoration: InputDecoration(
                              hintText: 'Nueva categoría',
                              filled: true,
                              fillColor: _C.tarjeta,
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: _C.borde)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          style: FilledButton.styleFrom(
                              backgroundColor: _C.primario, minimumSize: const Size(56, 48)),
                          onPressed: () {
                            final t = _nueva.text.trim();
                            if (t.isEmpty || l.contains(t)) return;
                            setState(() => l.add(t));
                            _nueva.clear();
                            _guardar();
                          },
                          child: const Icon(Icons.add),
                        ),
                      ]),
                    ],
                  ),
          ),
        ]),
      ),
    );
  }
}