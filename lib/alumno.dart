// Flujo del ALUMNO según el diseño de Figma:
// Inicio · Mis reportes · Detalle · Estadísticas · Perfil · Nuevo reporte ·
// Reporte enviado · Notificaciones.
//
// Archivo independiente: va en lib/alumno.dart (no depende de main.dart).

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

part 'admin.dart';

// ---------------------------------------------------------------------------
// TOKENS DE DISEÑO (sacados de Figma)
// ---------------------------------------------------------------------------

class _C {
  static const primario = Color(0xFF2563EB);
  static const fondo = Color(0xFFF7F9FC);
  static const tarjeta = Colors.white;
  static const borde = Color(0xFFE6E6E6);
  static const bordeSuave = Color(0xFFE5E7EB);
  static const texto = Color(0xFF111827);
  static const textoSec = Color(0xFF6B7280);
  static const gris = Color(0xFFF3F4F6);
  static const azulBg = Color(0xFFEFF6FF);
  static const azulBorde = Color(0xFFDBEAFE);
  static const naranja = Color(0xFFC65D12);
  static const naranjaBg = Color(0xFFFFF7ED);
  static const verde = Color(0xFF059669);
  static const verdeBg = Color(0xFFECFDF5);
  static const rojo = Color(0xFFDC2626);
  static const rojoBg = Color(0xFFFEF2F2);
  static const media = Color(0xFFA16207);
  static const mediaBg = Color(0xFFFEFCE8);
}

TextStyle _t(double size, FontWeight w, Color c, {double? h}) =>
    TextStyle(fontSize: size, fontWeight: w, color: c, height: h);

const _w4 = FontWeight.w400;
const _w5 = FontWeight.w500;
const _w6 = FontWeight.w600;
const _w7 = FontWeight.w700;

BoxDecoration _cardDeco({Color color = _C.tarjeta, Color borde = _C.borde, double r = 12}) =>
    BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(r),
      border: Border.all(color: borde),
    );

const _categorias = ['Computadoras', 'Internet', 'Mobiliario', 'Limpieza'];
const _prioridades = ['Baja', 'Media', 'Alta', 'Urgente'];

const _meses = [
  'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto',
  'septiembre', 'octubre', 'noviembre', 'diciembre'
];
const _mesesCortos = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'
];

String _p2(int n) => n.toString().padLeft(2, '0');
String _fechaCorta(DateTime d) => '${d.day} ${_mesesCortos[d.month - 1]}';
String _fechaHora(DateTime d) => '${_fechaCorta(d)} · ${_p2(d.hour)}:${_p2(d.minute)}';

String _hace(DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return 'justo ahora';
  if (diff.inMinutes < 60) return 'hace ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'hace ${diff.inHours} h';
  return 'hace ${diff.inDays} d';
}

String _plural(int n, String uno, String varios) => '$n ${n == 1 ? uno : varios}';

String _iniciales(String nombre) {
  final p = nombre.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
  if (p.isEmpty) return '?';
  if (p.length == 1) return p.first.substring(0, 1).toUpperCase();
  return (p.first.substring(0, 1) + p[1].substring(0, 1)).toUpperCase();
}

(Color, Color) _estiloEstado(String e) {
  switch (e) {
    case 'En proceso':
      return (_C.primario, _C.azulBg);
    case 'Resuelto':
      return (_C.verde, _C.verdeBg);
    default:
      return (_C.naranja, _C.naranjaBg);
  }
}

(Color, Color) _estiloPrioridad(String p) {
  switch (p) {
    case 'Urgente':
      return (_C.rojo, _C.rojoBg);
    case 'Alta':
      return (_C.naranja, _C.naranjaBg);
    case 'Media':
      return (_C.media, _C.mediaBg);
    default:
      return (_C.textoSec, _C.gris);
  }
}

IconData _iconoCategoria(String c) {
  switch (c) {
    case 'Computadoras':
      return Icons.computer_outlined;
    case 'Internet':
      return Icons.wifi;
    case 'Mobiliario':
      return Icons.chair_alt_outlined;
    case 'Limpieza':
      return Icons.cleaning_services_outlined;
    default:
      return Icons.report_gmailerrorred_outlined;
  }
}

// ---------------------------------------------------------------------------
// MODELOS
// ---------------------------------------------------------------------------

class _Rep {
  final String id;
  final String folio;
  final String titulo;
  final String categoria;
  final String ubicacion;
  final String prioridad;
  final String descripcion;
  final String estado; // Pendiente | En proceso | Resuelto
  final DateTime fecha;
  final DateTime? fechaProceso;
  final DateTime? fechaResuelto;
  final Uint8List? foto;
  final List<Map<String, dynamic>> comentarios;
  final List<Map<String, dynamic>> notasInternas;
  final String autor;
  final String uidAutor;
  final String responsable;
  final String responsableUid;
  final DateTime? fechaEstimada;

  const _Rep({
    required this.id,
    required this.folio,
    required this.titulo,
    required this.categoria,
    required this.ubicacion,
    required this.prioridad,
    required this.descripcion,
    required this.estado,
    required this.fecha,
    this.fechaProceso,
    this.fechaResuelto,
    this.foto,
    this.comentarios = const [],
    this.notasInternas = const [],
    this.autor = '',
    this.uidAutor = '',
    this.responsable = '',
    this.responsableUid = '',
    this.fechaEstimada,
  });

  bool get activo => estado != 'Resuelto';
  bool get sinAsignar => responsableUid.isEmpty && responsable.isEmpty;

  factory _Rep.from(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final raw = (d['estado'] ?? 'Pendiente').toString();
    final estado = (raw == 'En revisión' || raw == 'En proceso')
        ? 'En proceso'
        : (raw == 'Resuelto' ? 'Resuelto' : 'Pendiente');
    Uint8List? foto;
    final b64 = d['fotoBase64'];
    if (b64 is String && b64.isNotEmpty) {
      try {
        foto = base64Decode(b64);
      } catch (_) {}
    }
    DateTime? ts(dynamic v) => v is Timestamp ? v.toDate() : null;
    final folioDoc = (d['folio'] ?? '').toString();
    return _Rep(
      id: doc.id,
      folio: folioDoc.isNotEmpty
          ? folioDoc
          : 'REP-${doc.id.substring(0, math.min(4, doc.id.length)).toUpperCase()}',
      titulo: (d['titulo'] ?? '').toString(),
      categoria: (d['categoria'] ?? 'Otro').toString(),
      ubicacion: (d['ubicacion'] ?? '').toString(),
      prioridad: (d['prioridad'] ?? 'Media').toString(),
      descripcion: (d['descripcion'] ?? '').toString(),
      estado: estado,
      fecha: ts(d['fechaCreacion']) ?? DateTime.now(),
      fechaProceso: ts(d['fechaProceso']),
      fechaResuelto: ts(d['fechaResuelto']),
      foto: foto,
      comentarios: ((d['comentarios'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList(),
      notasInternas: ((d['notasInternas'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList(),
      autor: (d['reportadoPor'] ?? '').toString(),
      uidAutor: (d['uidAutor'] ?? '').toString(),
      responsable: (d['responsable'] ?? '').toString(),
      responsableUid: (d['responsableUid'] ?? '').toString(),
      fechaEstimada: ts(d['fechaEstimada']),
    );
  }
}

List<_Rep> _repsDe(QuerySnapshot<Map<String, dynamic>>? snap) {
  final l = (snap?.docs ?? []).map(_Rep.from).toList();
  l.sort((a, b) => b.fecha.compareTo(a.fecha));
  return l;
}

// ---------------------------------------------------------------------------
// WIDGETS BASE
// ---------------------------------------------------------------------------

class _Pill extends StatelessWidget {
  final String texto;
  final Color fg;
  final Color bg;
  final double size;
  final double hPad;
  final double vPad;

  const _Pill(this.texto, this.fg, this.bg,
      {this.size = 10, this.hPad = 8, this.vPad = 4});

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
        child: Text(texto, style: _t(size, _w6, fg)),
      );
}

class _ChipEstado extends StatelessWidget {
  final String estado;
  const _ChipEstado(this.estado);
  @override
  Widget build(BuildContext context) {
    final (fg, bg) = _estiloEstado(estado);
    return _Pill(estado, fg, bg);
  }
}

class _EncabezadoTab extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  const _EncabezadoTab(this.titulo, this.subtitulo);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(titulo, style: _t(22, _w7, _C.texto)),
          const SizedBox(height: 4),
          Text(subtitulo, style: _t(12, _w4, _C.textoSec)),
        ]),
      );
}

class _EncabezadoVolver extends StatelessWidget {
  final String titulo;
  const _EncabezadoVolver(this.titulo);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Row(children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.of(context).maybePop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: _C.tarjeta,
                  shape: BoxShape.circle,
                  border: Border.all(color: _C.borde)),
              child: const Icon(Icons.arrow_back, size: 22, color: _C.texto),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(titulo, style: _t(22, _w7, _C.texto))),
        ]),
      );
}

class _BotonPrimario extends StatelessWidget {
  final String texto;
  final VoidCallback? onTap;
  final bool cargando;
  const _BotonPrimario(this.texto, {this.onTap, this.cargando = false});
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 48,
        width: double.infinity,
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _C.primario,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: cargando ? null : onTap,
          child: cargando
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text(texto, style: _t(16, _w5, Colors.white)),
        ),
      );
}

Widget _vacio(IconData icono, String titulo, String texto, {Widget? accion}) => Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(color: _C.azulBg, shape: BoxShape.circle),
            child: Icon(icono, size: 32, color: _C.primario),
          ),
          const SizedBox(height: 16),
          Text(titulo, style: _t(17, _w7, _C.texto), textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(texto,
              style: _t(13, _w4, _C.textoSec, h: 1.4), textAlign: TextAlign.center),
          if (accion != null) ...[const SizedBox(height: 18), accion],
        ]),
      ),
    );

// ---------------------------------------------------------------------------
// CONTENEDOR PRINCIPAL DEL ALUMNO (barra inferior + datos en vivo)
// ---------------------------------------------------------------------------

class AlumnoShell extends StatefulWidget {
  final String uid;
  final String nombre;
  final String correo;

  const AlumnoShell({
    super.key,
    required this.uid,
    required this.nombre,
    required this.correo,
  });

  @override
  State<AlumnoShell> createState() => _AlumnoShellState();
}

class _AlumnoShellState extends State<AlumnoShell> {
  int _tab = 0;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _repStream;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _notifStream;

  @override
  void initState() {
    super.initState();
    final db = FirebaseFirestore.instance;
    _repStream =
        db.collection('reportes').where('uidAutor', isEqualTo: widget.uid).snapshots();
    _notifStream = db
        .collection('notificaciones')
        .where('uidDestino', isEqualTo: widget.uid)
        .snapshots();
  }

  void _abrirReporte(_Rep r) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _PantallaDetalle(repId: r.id, nombre: widget.nombre),
    ));
  }

  void _nuevoReporte() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _PantallaNuevoReporte(
        uid: widget.uid,
        nombre: widget.nombre,
        onVerMisReportes: () => setState(() => _tab = 1),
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
              return _vacio(Icons.cloud_off_outlined, 'No se pudieron cargar tus reportes',
                  '${snap.error}');
            }
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final reps = _repsDe(snap.data);
            return IndexedStack(index: _tab, children: [
              _TabInicio(
                nombre: widget.nombre,
                reps: reps,
                notifStream: _notifStream,
                uid: widget.uid,
                onAbrir: _abrirReporte,
              ),
              _TabMisReportes(reps: reps, onAbrir: _abrirReporte, onNuevo: _nuevoReporte),
              _TabEstadisticas(reps: reps),
              _TabPerfil(uid: widget.uid, nombre: widget.nombre, correo: widget.correo),
            ]);
          },
        ),
      ),
      floatingActionButton: _tab <= 1
          ? FloatingActionButton.extended(
              onPressed: _nuevoReporte,
              backgroundColor: _C.primario,
              foregroundColor: Colors.white,
              elevation: 4,
              shape: const StadiumBorder(),
              icon: const Icon(Icons.add, size: 20),
              label: Text('Nuevo reporte', style: _t(14, _w6, Colors.white)),
            )
          : null,
      bottomNavigationBar: _BarraInferior(index: _tab, onTap: (i) => setState(() => _tab = i)),
    );
  }
}

class _BarraInferior extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final List<(IconData, String)>? items;
  const _BarraInferior({required this.index, required this.onTap, this.items});

  static const _itemsAlumno = [
    (Icons.home_outlined, 'Inicio'),
    (Icons.format_list_bulleted, 'Mis reportes'),
    (Icons.bar_chart_rounded, 'Estadísticas'),
    (Icons.person_outline, 'Perfil'),
  ];

  @override
  Widget build(BuildContext context) {
    final _items = items ?? _itemsAlumno;
    return Container(
      decoration: const BoxDecoration(
        color: _C.tarjeta,
        border: Border(top: BorderSide(color: _C.borde)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
          child: Row(children: [
            for (int i = 0; i < _items.length; i++)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onTap(i),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 40,
                      height: 32,
                      decoration: BoxDecoration(
                        color: i == index ? _C.azulBorde : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(_items[i].$1,
                          size: 20, color: i == index ? _C.primario : _C.textoSec),
                    ),
                    const SizedBox(height: 3),
                    Text(_items[i].$2,
                        style: _t(10, i == index ? _w6 : _w5,
                            i == index ? _C.primario : _C.textoSec)),
                  ]),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// INICIO
// ---------------------------------------------------------------------------

class _TabInicio extends StatelessWidget {
  final String nombre;
  final String uid;
  final List<_Rep> reps;
  final Stream<QuerySnapshot<Map<String, dynamic>>> notifStream;
  final void Function(_Rep) onAbrir;

  const _TabInicio({
    required this.nombre,
    required this.uid,
    required this.reps,
    required this.notifStream,
    required this.onAbrir,
  });

  @override
  Widget build(BuildContext context) {
    final pend = reps.where((r) => r.estado == 'Pendiente').length;
    final proc = reps.where((r) => r.estado == 'En proceso').length;
    final res = reps.where((r) => r.estado == 'Resuelto').length;
    final activos = reps.where((r) => r.estado != 'Resuelto').toList();
    final primerNombre = nombre.trim().split(RegExp(r'\s+')).first;

    return ListView(
      padding: const EdgeInsets.only(bottom: 90),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration:
                  const BoxDecoration(color: _C.azulBorde, shape: BoxShape.circle),
              child: Text(_iniciales(nombre), style: _t(15, _w7, _C.primario)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Hola, $primerNombre',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(21, _w7, _C.texto)),
                const SizedBox(height: 4),
                Text('Tu escuela, mejor cada día.', style: _t(12, _w4, _C.textoSec)),
              ]),
            ),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: notifStream,
              builder: (context, s) {
                final sinLeer =
                    (s.data?.docs ?? []).where((d) => d.data()['leida'] != true).length;
                return InkWell(
                  borderRadius: BorderRadius.circular(21),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => _PantallaNotificaciones(uid: uid, stream: notifStream))),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                        color: _C.tarjeta,
                        shape: BoxShape.circle,
                        border: Border.all(color: _C.borde)),
                    child: Stack(alignment: Alignment.center, children: [
                      const Icon(Icons.notifications_none, size: 22, color: _C.texto),
                      if (sinLeer > 0)
                        Positioned(
                          top: 10,
                          right: 11,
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
            Expanded(child: _Resumen('Pendientes', pend, _C.naranja)),
            const SizedBox(width: 8),
            Expanded(child: _Resumen('En proceso', proc, _C.primario)),
            const SizedBox(width: 8),
            Expanded(child: _Resumen('Resueltos', res, _C.verde)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Prioridad de atención', style: _t(17, _w7, _C.texto)),
            Text('${activos.length} activos', style: _t(11, _w4, _C.textoSec)),
          ]),
        ),
        if (activos.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: _vacio(
              Icons.check_circle_outline,
              reps.isEmpty ? 'Aún no has enviado reportes' : '¡Todo al día!',
              reps.isEmpty
                  ? 'Toca «Nuevo reporte» para avisar de un problema en tu escuela.'
                  : 'No tienes reportes activos en este momento.',
            ),
          )
        else
          for (final p in ['Urgente', 'Alta', 'Media', 'Baja'])
            if (activos.any((r) => r.prioridad == p))
              _GrupoPrioridad(
                prioridad: p,
                reps: activos.where((r) => r.prioridad == p).toList(),
                onAbrir: onAbrir,
              ),
      ],
    );
  }
}

class _Resumen extends StatelessWidget {
  final String titulo;
  final int valor;
  final Color color;
  const _Resumen(this.titulo, this.valor, this.color);
  @override
  Widget build(BuildContext context) => Container(
        height: 78,
        padding: const EdgeInsets.all(12),
        decoration: _cardDeco(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(titulo, style: _t(11, _w5, _C.textoSec)),
          const SizedBox(height: 6),
          Text('$valor', style: _t(25, _w7, color)),
        ]),
      );
}

class _GrupoPrioridad extends StatelessWidget {
  final String prioridad;
  final List<_Rep> reps;
  final void Function(_Rep) onAbrir;
  const _GrupoPrioridad(
      {required this.prioridad, required this.reps, required this.onAbrir});

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = _estiloPrioridad(prioridad);
    final porCategoria = <String, List<_Rep>>{};
    for (final r in reps) {
      porCategoria.putIfAbsent(r.categoria, () => []).add(r);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(prioridad, style: _t(12, _w7, fg)),
          Text(_plural(reps.length, 'reporte activo', 'reportes activos'),
              style: _t(10, _w4, _C.textoSec)),
        ]),
        const SizedBox(height: 6),
        for (final e in porCategoria.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _TarjetaCategoria(
                categoria: e.key, reps: e.value, color: fg, fondoApilado: bg, onAbrir: onAbrir),
          ),
      ]),
    );
  }
}

class _TarjetaCategoria extends StatefulWidget {
  final String categoria;
  final List<_Rep> reps;
  final Color color;
  final Color fondoApilado;
  final void Function(_Rep) onAbrir;
  const _TarjetaCategoria({
    required this.categoria,
    required this.reps,
    required this.color,
    required this.fondoApilado,
    required this.onAbrir,
  });
  @override
  State<_TarjetaCategoria> createState() => _TarjetaCategoriaState();
}

class _TarjetaCategoriaState extends State<_TarjetaCategoria> {
  bool _abierta = false;

  @override
  Widget build(BuildContext context) {
    final reps = widget.reps;
    final primero = reps.first;
    final multiple = reps.length > 1;

    final tarjeta = Container(
      decoration: _cardDeco(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(children: [
          Positioned(
            left: 0,
            top: 9,
            bottom: 9,
            child: Container(
              width: 4,
              decoration: BoxDecoration(
                  color: widget.color, borderRadius: BorderRadius.circular(3)),
            ),
          ),
          InkWell(
            onTap: () {
              if (multiple) {
                setState(() => _abierta = !_abierta);
              } else {
                widget.onAbrir(primero);
              }
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                      child: Text(widget.categoria, style: _t(14, _w7, _C.texto))),
                  if (multiple)
                    _Pill('${reps.length} reportes', _C.textoSec, _C.gris,
                        hPad: 7, vPad: 3),
                  const SizedBox(width: 8),
                  Icon(_abierta ? Icons.expand_less : Icons.expand_more,
                      size: 16, color: _C.textoSec),
                ]),
                const SizedBox(height: 7),
                if (!_abierta || !multiple) _filaReporte(primero, mostrarTitulo: true),
                if (_abierta && multiple)
                  for (int i = 0; i < reps.length; i++) ...[
                    if (i > 0) const Divider(height: 18, color: _C.bordeSuave),
                    InkWell(
                        onTap: () => widget.onAbrir(reps[i]),
                        child: _filaReporte(reps[i], mostrarTitulo: true)),
                  ],
              ]),
            ),
          ),
        ]),
      ),
    );

    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      alignment: Alignment.topCenter,
      child: (multiple && !_abierta)
          ? Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: 6,
                right: 6,
                top: 5,
                bottom: -5,
                child: Container(decoration: _cardDeco(color: widget.fondoApilado)),
              ),
              Padding(padding: const EdgeInsets.only(bottom: 5), child: tarjeta),
            ])
          : tarjeta,
    );
  }

  Widget _filaReporte(_Rep r, {required bool mostrarTitulo}) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(r.titulo, style: _t(14, _w6, _C.texto)),
        const SizedBox(height: 7),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Flexible(
            child: Text('${r.ubicacion.isEmpty ? 'Sin ubicación' : r.ubicacion} · ${_hace(r.fecha)}',
                maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(11, _w4, _C.textoSec)),
          ),
          const SizedBox(width: 8),
          _ChipEstado(r.estado),
        ]),
      ]);
}

// ---------------------------------------------------------------------------
// MIS REPORTES
// ---------------------------------------------------------------------------

class _TabMisReportes extends StatefulWidget {
  final List<_Rep> reps;
  final void Function(_Rep) onAbrir;
  final VoidCallback onNuevo;
  const _TabMisReportes({required this.reps, required this.onAbrir, required this.onNuevo});
  @override
  State<_TabMisReportes> createState() => _TabMisReportesState();
}

class _TabMisReportesState extends State<_TabMisReportes> {
  String _q = '';
  String _filtro = 'Todos';
  final Set<String> _abiertas = {};

  String _rango(List<_Rep> l) {
    final fs = l.map((e) => e.fecha).toList()..sort();
    final a = fs.first, b = fs.last;
    if (a.year == b.year && a.month == b.month && a.day == b.day) return _fechaCorta(a);
    if (a.month == b.month) return '${a.day}–${_fechaCorta(b)}';
    return '${_fechaCorta(a)}–${_fechaCorta(b)}';
  }

  @override
  Widget build(BuildContext context) {
    final q = _q.trim().toLowerCase();
    final filtrados = widget.reps.where((r) {
      if (_filtro != 'Todos' && r.estado != _filtro) return false;
      if (q.isEmpty) return true;
      return r.titulo.toLowerCase().contains(q) || r.ubicacion.toLowerCase().contains(q);
    }).toList();

    final grupos = <String, List<_Rep>>{};
    for (final r in filtrados) {
      grupos.putIfAbsent(r.categoria, () => []).add(r);
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _EncabezadoTab('Mis reportes', 'Sigue cada mejora que has reportado.'),
      Expanded(
        child: widget.reps.isEmpty
            ? _vacio(
                Icons.inbox_outlined,
                'Aún no tienes reportes',
                'Cuando envíes tu primer reporte aparecerá aquí con su seguimiento.',
                accion: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _C.primario),
                  onPressed: widget.onNuevo,
                  child: const Text('Crear mi primer reporte'),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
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
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: [
                      for (final f in ['Todos', 'Pendiente', 'En proceso', 'Resuelto']) ...[
                        GestureDetector(
                          onTap: () => setState(() => _filtro = f),
                          child: Container(
                            height: 34,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _filtro == f ? _C.primario : _C.tarjeta,
                              borderRadius: BorderRadius.circular(999),
                              border: _filtro == f ? null : Border.all(color: _C.borde),
                            ),
                            child: Text(f,
                                style: _t(12, _w6, _filtro == f ? Colors.white : _C.texto)),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                    ]),
                  ),
                  const SizedBox(height: 12),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text(
                        '${_plural(filtrados.length, 'reporte', 'reportes')} en ${_plural(grupos.length, 'categoría', 'categorías')}',
                        style: _t(12, _w6, _C.texto)),
                    Text('Más recientes', style: _t(10, _w4, _C.textoSec)),
                  ]),
                  const SizedBox(height: 12),
                  if (grupos.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 30),
                      child: _vacio(Icons.search_off, 'Sin resultados',
                          'Prueba con otro texto o cambia el filtro de estado.'),
                    ),
                  for (final e in grupos.entries) _tarjetaGrupo(e.key, e.value),
                ],
              ),
      ),
    ]);
  }

  Widget _tarjetaGrupo(String cat, List<_Rep> l) {
    final abierta = _abiertas.contains(cat);
    final conFoto = l.where((r) => r.foto != null).toList();
    final pend = l.where((r) => r.estado == 'Pendiente').length;
    final proc = l.where((r) => r.estado == 'En proceso').length;
    final res = l.where((r) => r.estado == 'Resuelto').length;
    final ubic = <String>[];
    for (final r in l) {
      if (r.ubicacion.isNotEmpty && !ubic.contains(r.ubicacion)) ubic.add(r.ubicacion);
    }
    final ubicTxt = ubic.take(2).join(' y ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: _cardDeco(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          InkWell(
            onTap: () {
              if (l.length == 1) {
                widget.onAbrir(l.first);
              } else {
                setState(() => abierta ? _abiertas.remove(cat) : _abiertas.add(cat));
              }
            },
            child: Column(children: [
              Row(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 52,
                    height: 52,
                    child: conFoto.isNotEmpty
                        ? Image.memory(conFoto.first.foto!, fit: BoxFit.cover)
                        : Container(
                            color: _C.azulBg,
                            child: Icon(_iconoCategoria(cat), color: _C.primario)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(cat, style: _t(13, _w7, _C.texto))),
                      Icon(abierta ? Icons.expand_less : Icons.expand_more,
                          size: 16, color: _C.textoSec),
                    ]),
                    const SizedBox(height: 5),
                    Text(l.first.titulo,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(12, _w5, _C.texto)),
                    const SizedBox(height: 5),
                    Text(
                        '${ubicTxt.isEmpty ? 'Sin ubicación' : ubicTxt} · ${_rango(l)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _t(10, _w4, _C.textoSec)),
                  ]),
                ),
              ]),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                _Pill(_plural(l.length, 'reporte', 'reportes'), _C.primario, _C.azulBg,
                    hPad: 7, vPad: 3),
                Wrap(spacing: 8, children: [
                  if (pend > 0)
                    Text(_plural(pend, 'pendiente', 'pendientes'),
                        style: _t(10, _w4, _C.naranja)),
                  if (proc > 0) Text('$proc en proceso', style: _t(10, _w4, _C.primario)),
                  if (res > 0)
                    Text(_plural(res, 'resuelto', 'resueltos'), style: _t(10, _w4, _C.verde)),
                ]),
              ]),
            ]),
          ),
          if (abierta)
            for (final r in l)
              InkWell(
                onTap: () => widget.onAbrir(r),
                child: Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.only(top: 10),
                  decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: _C.bordeSuave))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.titulo, style: _t(13, _w6, _C.texto)),
                    const SizedBox(height: 6),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Flexible(
                        child: Text(
                            '${r.ubicacion.isEmpty ? 'Sin ubicación' : r.ubicacion} · ${_hace(r.fecha)}',
                            overflow: TextOverflow.ellipsis,
                            style: _t(10, _w4, _C.textoSec)),
                      ),
                      _ChipEstado(r.estado),
                    ]),
                  ]),
                ),
              ),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// DETALLE DE REPORTE
// ---------------------------------------------------------------------------

class _PantallaDetalle extends StatelessWidget {
  final String repId;
  final String nombre;
  const _PantallaDetalle({required this.repId, required this.nombre});

  Future<void> _comentar(BuildContext context) async {
    final ctrl = TextEditingController();
    final texto = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Agregar comentario'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Escribe tu comentario'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
              child: const Text('Enviar')),
        ],
      ),
    );
    if (texto == null || texto.isEmpty) return;
    await FirebaseFirestore.instance.collection('reportes').doc(repId).update({
      'comentarios': FieldValue.arrayUnion([
        {'autor': nombre, 'texto': texto, 'fecha': Timestamp.now()}
      ])
    });
  }

  Future<void> _cancelar(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancelar reporte'),
        content: const Text('¿Seguro que quieres cancelar este reporte? Se eliminará.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _C.rojo),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Sí, cancelar')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await FirebaseFirestore.instance.collection('reportes').doc(repId).delete();
      if (context.mounted) Navigator.of(context).pop();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('No se pudo cancelar: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.fondo,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('reportes').doc(repId).snapshots(),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            if (!(snap.data?.exists ?? false)) {
              return Column(children: [
                const _EncabezadoVolver('Detalle de reporte'),
                Expanded(
                    child: _vacio(Icons.search_off, 'Reporte no disponible',
                        'Este reporte ya no existe.')),
              ]);
            }
            final r = _Rep.from(snap.data!);
            final (pfg, pbg) = _estiloPrioridad(r.prioridad);
            return Column(children: [
              const _EncabezadoVolver('Detalle de reporte'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        height: 140,
                        child: Stack(fit: StackFit.expand, children: [
                          r.foto != null
                              ? Image.memory(r.foto!, fit: BoxFit.cover)
                              : Container(
                                  color: _C.azulBg,
                                  child: Icon(_iconoCategoria(r.categoria),
                                      size: 48, color: _C.primario)),
                          Positioned(
                            left: 10,
                            top: 10,
                            child: _Pill('${r.folio} · ${r.fecha.day} ${_mesesCortos[r.fecha.month - 1]} ${r.fecha.year}',
                                _C.texto, Colors.white),
                          ),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(r.titulo, style: _t(20, _w7, _C.texto)),
                    const SizedBox(height: 10),
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      _Pill(r.categoria, _C.primario, _C.azulBg),
                      _Pill(r.prioridad, pfg, pbg),
                      _ChipEstado(r.estado),
                    ]),
                    const SizedBox(height: 10),
                    if (r.ubicacion.isNotEmpty)
                      Row(children: [
                        const Icon(Icons.location_on_outlined, size: 14, color: _C.textoSec),
                        const SizedBox(width: 6),
                        Expanded(
                            child: Text(r.ubicacion, style: _t(12, _w4, _C.textoSec))),
                      ]),
                    if (r.descripcion.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(r.descripcion, style: _t(12, _w4, _C.textoSec, h: 1.5)),
                    ],
                    const SizedBox(height: 10),
                    _LineaTiempo(r: r),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: _C.tarjeta,
                          side: const BorderSide(color: _C.borde),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => _comentar(context),
                        child: Text('Agregar comentario', style: _t(16, _w5, _C.primario)),
                      ),
                    ),
                    if (r.comentarios.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text('Comentarios', style: _t(13, _w7, _C.texto)),
                      const SizedBox(height: 8),
                      for (final c in r.comentarios)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: _cardDeco(),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('${c['autor'] ?? ''}',
                                          style: _t(11, _w6, _C.texto)),
                                      if (c['fecha'] is Timestamp)
                                        Text(_fechaHora((c['fecha'] as Timestamp).toDate()),
                                            style: _t(9, _w4, _C.textoSec)),
                                    ]),
                                const SizedBox(height: 4),
                                Text('${c['texto'] ?? ''}',
                                    style: _t(12, _w4, _C.textoSec, h: 1.4)),
                              ]),
                        ),
                    ],
                    if (r.estado == 'Pendiente')
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Center(
                          child: TextButton(
                            onPressed: () => _cancelar(context),
                            child: Text('Cancelar reporte', style: _t(12, _w6, _C.rojo)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

class _LineaTiempo extends StatelessWidget {
  final _Rep r;
  const _LineaTiempo({required this.r});

  @override
  Widget build(BuildContext context) {
    final resuelto = r.estado == 'Resuelto';
    final proceso = r.estado == 'En proceso';
    // 0 = hecho, 1 = actual, 2 = futuro
    final estados = [
      0,
      resuelto || proceso ? 0 : 1,
      resuelto ? 0 : (proceso ? 1 : 2),
      resuelto ? 0 : 2,
    ];
    final titulos = ['Enviado', 'Recibido', 'En proceso', 'Resuelto'];
    final subs = [
      _fechaHora(r.fecha),
      estados[1] == 1 ? 'En espera de revisión' : 'Revisado por el equipo',
      estados[2] == 0
          ? (r.fechaProceso != null ? _fechaHora(r.fechaProceso!) : 'Atendido')
          : (estados[2] == 1 ? 'Atendiendo tu reporte' : 'Pendiente de asignación'),
      estados[3] == 0
          ? (r.fechaResuelto != null ? _fechaHora(r.fechaResuelto!) : 'Resuelto')
          : 'Te avisaremos al finalizar',
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _cardDeco(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Seguimiento del reporte', style: _t(13, _w7, _C.texto)),
        const SizedBox(height: 8),
        for (int i = 0; i < 4; i++)
          SizedBox(
            height: 31,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                width: 18,
                child: Column(children: [
                  _nodo(estados[i]),
                  if (i < 3)
                    Container(
                        width: 2,
                        height: 15,
                        color: estados[i] == 0 ? _C.azulBorde : _C.bordeSuave),
                ]),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text(titulos[i],
                        style: _t(
                            12,
                            estados[i] == 1 ? _w7 : _w5,
                            estados[i] == 2
                                ? _C.textoSec
                                : (estados[i] == 1 ? _C.primario : _C.texto))),
                    Text(subs[i], style: _t(9, _w4, _C.textoSec)),
                  ]),
                ),
              ),
            ]),
          ),
      ]),
    );
  }

  Widget _nodo(int e) {
    if (e == 0) {
      return Container(
        width: 16,
        height: 16,
        decoration: const BoxDecoration(color: _C.primario, shape: BoxShape.circle),
        child: const Icon(Icons.check, size: 10, color: Colors.white),
      );
    }
    if (e == 1) {
      return Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: _C.primario, width: 1.5)),
        child: Center(
          child: Container(
              width: 6,
              height: 6,
              decoration:
                  const BoxDecoration(color: _C.primario, shape: BoxShape.circle)),
        ),
      );
    }
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
          color: _C.gris, shape: BoxShape.circle, border: Border.all(color: _C.bordeSuave)),
    );
  }
}

// ---------------------------------------------------------------------------
// ESTADÍSTICAS
// ---------------------------------------------------------------------------

class _TabEstadisticas extends StatefulWidget {
  final List<_Rep> reps;
  final String subtitulo;
  const _TabEstadisticas({required this.reps, this.subtitulo = 'Así avanzan tus reportes.'});
  @override
  State<_TabEstadisticas> createState() => _TabEstadisticasState();
}

class _TabEstadisticasState extends State<_TabEstadisticas> {
  int _periodo = 1; // 0 semana, 1 mes, 2 año

  @override
  Widget build(BuildContext context) {
    final ahora = DateTime.now();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    late DateTime ini, fin;
    late String titulo, tituloGrafica;
    switch (_periodo) {
      case 0:
        ini = hoy.subtract(Duration(days: hoy.weekday - 1));
        fin = ini.add(const Duration(days: 7));
        titulo = 'Semana del ${_fechaCorta(ini)}';
        tituloGrafica = 'Reportes por día';
        break;
      case 2:
        ini = DateTime(ahora.year, 1, 1);
        fin = DateTime(ahora.year + 1, 1, 1);
        titulo = '${ahora.year}';
        tituloGrafica = 'Reportes por mes';
        break;
      default:
        ini = DateTime(ahora.year, ahora.month, 1);
        fin = DateTime(ahora.year, ahora.month + 1, 1);
        final m = _meses[ahora.month - 1];
        titulo = '${m[0].toUpperCase()}${m.substring(1)} de ${ahora.year}';
        tituloGrafica = 'Reportes por semana';
    }

    final l = widget.reps.where((r) => !r.fecha.isBefore(ini) && r.fecha.isBefore(fin)).toList();
    final pend = l.where((r) => r.estado == 'Pendiente').length;
    final proc = l.where((r) => r.estado == 'En proceso').length;
    final res = l.where((r) => r.estado == 'Resuelto').length;

    final dur = l
        .where((r) => r.estado == 'Resuelto' && r.fechaResuelto != null)
        .map((r) => r.fechaResuelto!.difference(r.fecha).inMinutes / 1440.0)
        .toList();
    final prom = dur.isEmpty ? null : dur.reduce((a, b) => a + b) / dur.length;

    final porCat = <String, int>{};
    for (final r in l) {
      porCat[r.categoria] = (porCat[r.categoria] ?? 0) + 1;
    }
    final catOrdenadas = porCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final maxCat = catOrdenadas.isEmpty ? 1 : catOrdenadas.first.value;

    // Cubetas de la gráfica de línea
    final etiquetas = <String>[];
    final valores = <int>[];
    if (_periodo == 0) {
      for (int i = 0; i < 7; i++) {
        final d = ini.add(Duration(days: i));
        etiquetas.add(_fechaCorta(d));
        valores.add(l.where((r) => r.fecha.year == d.year && r.fecha.month == d.month && r.fecha.day == d.day).length);
      }
    } else if (_periodo == 2) {
      for (int m = 1; m <= 12; m++) {
        etiquetas.add(_mesesCortos[m - 1]);
        valores.add(l.where((r) => r.fecha.month == m).length);
      }
    } else {
      final dias = fin.difference(ini).inDays;
      for (int s = 0; s * 7 < dias; s++) {
        etiquetas.add(_fechaCorta(ini.add(Duration(days: s * 7))));
        valores.add(l.where((r) => (r.fecha.day - 1) ~/ 7 == s).length);
      }
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _EncabezadoTab('Estadísticas', widget.subtitulo),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Container(
              height: 36,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                  color: _C.gris, borderRadius: BorderRadius.circular(10)),
              child: Row(children: [
                for (int i = 0; i < 3; i++)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _periodo = i),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            color: _periodo == i ? _C.primario : Colors.transparent,
                            borderRadius: BorderRadius.circular(8)),
                        child: Text(['Semana', 'Mes', 'Año'][i],
                            style: _t(12, _w6, _periodo == i ? Colors.white : _C.textoSec)),
                      ),
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(titulo, style: _t(12, _w6, _C.texto)),
              Text('Al ${_fechaCorta(ahora)}', style: _t(10, _w4, _C.textoSec)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _Metrica('Total reportes', '${l.length}', _C.texto)),
              const SizedBox(width: 8),
              Expanded(child: _Metrica('Resueltos', '$res', _C.verde)),
              const SizedBox(width: 8),
              Expanded(
                  child: _Metrica(
                      'Solución prom.',
                      prom == null ? '—' : '${prom.toStringAsFixed(1).replaceAll('.', ',')} días',
                      _C.primario)),
            ]),
            const SizedBox(height: 12),
            _Panel(
              titulo: 'Reportes por categoría',
              hijo: catOrdenadas.isEmpty
                  ? Text('Sin reportes en este periodo.', style: _t(11, _w4, _C.textoSec))
                  : Column(children: [
                      for (final e in catOrdenadas)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(children: [
                            SizedBox(
                                width: 100,
                                child: Text(e.key,
                                    overflow: TextOverflow.ellipsis,
                                    style: _t(11, _w4, _C.textoSec))),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: e.value / maxCat,
                                  minHeight: 9,
                                  backgroundColor: _C.azulBg,
                                  valueColor: const AlwaysStoppedAnimation(_C.primario),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text('${e.value}', style: _t(11, _w6, _C.texto)),
                          ]),
                        ),
                    ]),
            ),
            const SizedBox(height: 12),
            _Panel(
              titulo: 'Estado de tus reportes',
              hijo: Row(children: [
                SizedBox(
                  width: 106,
                  height: 106,
                  child: Stack(alignment: Alignment.center, children: [
                    CustomPaint(
                        size: const Size(106, 106),
                        painter: _DonaPainter([pend, proc, res])),
                    Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('${l.length}', style: _t(23, _w7, _C.texto)),
                      Text('reportes', style: _t(9, _w4, _C.textoSec)),
                    ]),
                  ]),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(children: [
                    _leyenda('Pendiente', pend, l.length, _C.naranja),
                    const SizedBox(height: 14),
                    _leyenda('En proceso', proc, l.length, _C.primario),
                    const SizedBox(height: 14),
                    _leyenda('Resuelto', res, l.length, _C.verde),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            _Panel(
              titulo: tituloGrafica,
              derecha: Text('${l.length} en total', style: _t(10, _w4, _C.primario)),
              hijo: Column(children: [
                SizedBox(
                  height: 70,
                  width: double.infinity,
                  child: CustomPaint(painter: _LineaPainter(valores)),
                ),
                const SizedBox(height: 6),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(etiquetas.first, style: _t(10, _w4, _C.textoSec)),
                  if (etiquetas.length > 2)
                    Text(etiquetas[etiquetas.length ~/ 2], style: _t(10, _w4, _C.textoSec)),
                  Text(etiquetas.last, style: _t(10, _w4, _C.textoSec)),
                ]),
              ]),
            ),
          ],
        ),
      ),
    ]);
  }

  Widget _leyenda(String t, int n, int total, Color c) => Row(children: [
        Container(width: 7, height: 7, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 7),
        Expanded(child: Text(t, style: _t(11, _w4, _C.textoSec))),
        Text(total == 0 ? '0%' : '${(n * 100 / total).round()}%', style: _t(11, _w7, _C.texto)),
      ]);
}

class _Metrica extends StatelessWidget {
  final String titulo;
  final String valor;
  final Color color;
  const _Metrica(this.titulo, this.valor, this.color);
  @override
  Widget build(BuildContext context) => Container(
        height: 73,
        padding: const EdgeInsets.all(10),
        decoration: _cardDeco(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(titulo, style: _t(10, _w4, _C.textoSec)),
          const SizedBox(height: 7),
          FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(valor, style: _t(21, _w7, color))),
        ]),
      );
}

class _Panel extends StatelessWidget {
  final String titulo;
  final Widget hijo;
  final Widget? derecha;
  const _Panel({required this.titulo, required this.hijo, this.derecha});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: _cardDeco(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(titulo, style: _t(14, _w7, _C.texto)),
            if (derecha != null) derecha!,
          ]),
          const SizedBox(height: 12),
          hijo,
        ]),
      );
}

class _DonaPainter extends CustomPainter {
  final List<int> v; // pendiente, proceso, resuelto
  _DonaPainter(this.v);
  static const _colores = [_C.naranja, _C.primario, _C.verde];

  @override
  void paint(Canvas canvas, Size size) {
    const grosor = 14.0;
    final rect = Rect.fromLTWH(grosor / 2, grosor / 2, size.width - grosor, size.height - grosor);
    final total = v.fold<int>(0, (a, b) => a + b);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeCap = StrokeCap.butt;
    if (total == 0) {
      p.color = _C.gris;
      canvas.drawArc(rect, 0, math.pi * 2, false, p);
      return;
    }
    double inicio = -math.pi / 2;
    for (int i = 0; i < 3; i++) {
      if (v[i] == 0) continue;
      final barrido = math.pi * 2 * v[i] / total;
      p.color = _colores[i];
      canvas.drawArc(rect, inicio, barrido, false, p);
      inicio += barrido;
    }
  }

  @override
  bool shouldRepaint(covariant _DonaPainter old) => old.v.join() != v.join();
}

class _LineaPainter extends CustomPainter {
  final List<int> v;
  _LineaPainter(this.v);

  @override
  void paint(Canvas canvas, Size size) {
    final maxV = math.max(1, v.fold<int>(0, math.max));
    const topPad = 16.0;
    final base = size.height - 6;
    final alto = base - topPad;
    final grid = Paint()
      ..color = _C.bordeSuave
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, base), Offset(size.width, base), grid);

    final dx = v.length > 1 ? (size.width - 16) / (v.length - 1) : 0.0;
    final pts = <Offset>[
      for (int i = 0; i < v.length; i++)
        Offset(8 + dx * i, base - alto * v[i] / maxV)
    ];
    final linea = Paint()
      ..color = _C.primario
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final o in pts.skip(1)) {
      path.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(path, linea);

    final punto = Paint()..color = _C.primario;
    for (int i = 0; i < pts.length; i++) {
      canvas.drawCircle(pts[i], 3, punto);
      if (v.length <= 8 || v[i] == maxV) {
        final tp = TextPainter(
          text: TextSpan(text: '${v[i]}', style: _t(9, _w4, _C.primario)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(pts[i].dx - tp.width / 2, pts[i].dy - 15));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LineaPainter old) => old.v.join() != v.join();
}

// ---------------------------------------------------------------------------
// PERFIL
// ---------------------------------------------------------------------------

class _TabPerfil extends StatelessWidget {
  final String uid;
  final String nombre;
  final String correo;
  const _TabPerfil({required this.uid, required this.nombre, required this.correo});

  Future<void> _editar(BuildContext context, Map<String, dynamic> d) async {
    final nom = TextEditingController(text: (d['nombre'] ?? nombre).toString());
    final grupo = TextEditingController(text: (d['grupo'] ?? '').toString());
    final mat = TextEditingController(text: (d['matricula'] ?? '').toString());
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar perfil'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nom, decoration: const InputDecoration(labelText: 'Nombre')),
          TextField(
              controller: grupo,
              decoration: const InputDecoration(labelText: 'Grupo / Carrera')),
          TextField(controller: mat, decoration: const InputDecoration(labelText: 'Matrícula')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Guardar')),
        ],
      ),
    );
    if (ok != true) return;
    await FirebaseFirestore.instance.collection('usuarios').doc(uid).set({
      'nombre': nom.text.trim().isEmpty ? nombre : nom.text.trim(),
      'grupo': grupo.text.trim(),
      'matricula': mat.text.trim(),
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('usuarios').doc(uid).snapshots(),
      builder: (context, snap) {
        final d = snap.data?.data() ?? {};
        final nom = (d['nombre'] ?? nombre).toString();
        final grupo = (d['grupo'] ?? '').toString();
        final mat = (d['matricula'] ?? '').toString();
        final notif = d['notificacionesActivas'] != false;

        Widget fila(IconData i, String t, {Widget? der, VoidCallback? onTap, bool borde = true}) =>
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
                  if (der != null) der,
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
                      decoration: const BoxDecoration(
                          color: _C.azulBorde, shape: BoxShape.circle),
                      child: Text(_iniciales(nom), style: _t(26, _w7, _C.primario)),
                    ),
                    const SizedBox(height: 10),
                    Text(nom, textAlign: TextAlign.center, style: _t(20, _w7, _C.texto)),
                    const SizedBox(height: 10),
                    Text(correo, style: _t(12, _w4, _C.textoSec)),
                    const SizedBox(height: 10),
                    _Pill('Alumno', _C.primario, _C.azulBg, size: 11, hPad: 10),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.only(top: 12),
                      decoration: const BoxDecoration(
                          border: Border(top: BorderSide(color: _C.bordeSuave))),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Grupo / Carrera', style: _t(10, _w4, _C.textoSec)),
                            const SizedBox(height: 5),
                            Text(grupo.isEmpty ? '—' : grupo, style: _t(12, _w6, _C.texto)),
                          ]),
                        ),
                        const SizedBox(width: 16),
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Matrícula', style: _t(10, _w4, _C.textoSec)),
                          const SizedBox(height: 5),
                          Text(mat.isEmpty ? '—' : mat, style: _t(12, _w6, _C.texto)),
                        ]),
                      ]),
                    ),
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
                        borde: false,
                        onTap: () => _editar(context, d),
                        der: const Icon(Icons.chevron_right, size: 16, color: _C.textoSec)),
                    fila(Icons.notifications_none, 'Notificaciones',
                        der: Switch(
                          value: notif,
                          activeTrackColor: _C.primario,
                          onChanged: (v) => FirebaseFirestore.instance
                              .collection('usuarios')
                              .doc(uid)
                              .set({'notificacionesActivas': v}, SetOptions(merge: true)),
                        )),
                    fila(Icons.translate, 'Idioma',
                        der: Row(children: [
                          Text('Español', style: _t(11, _w4, _C.textoSec)),
                          const Icon(Icons.chevron_right, size: 16, color: _C.textoSec),
                        ])),
                    fila(Icons.help_outline, 'Ayuda',
                        onTap: () => showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Ayuda'),
                                content: const Text(
                                    'Crea un reporte con «Nuevo reporte», agrega una foto y sigue su avance en «Mis reportes». Recibirás avisos dentro de la app cuando cambie su estado.'),
                                actions: [
                                  TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('Entendido'))
                                ],
                              ),
                            ),
                        der: const Icon(Icons.chevron_right, size: 16, color: _C.textoSec)),
                  ]),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: _C.tarjeta,
                      side: const BorderSide(color: _C.borde),
                      shape:
                          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

// ---------------------------------------------------------------------------
// NUEVO REPORTE  +  REPORTE ENVIADO
// ---------------------------------------------------------------------------

class _PantallaNuevoReporte extends StatefulWidget {
  final String uid;
  final String nombre;
  final VoidCallback onVerMisReportes;
  const _PantallaNuevoReporte(
      {required this.uid, required this.nombre, required this.onVerMisReportes});
  @override
  State<_PantallaNuevoReporte> createState() => _PantallaNuevoReporteState();
}

class _PantallaNuevoReporteState extends State<_PantallaNuevoReporte> {
  final _titulo = TextEditingController();
  final _desc = TextEditingController();
  final _ubic = TextEditingController();
  List<String> _cats = List.of(_categorias);
  String _cat = _categorias.first;
  String _prio = 'Media';
  Uint8List? _foto;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    FirebaseFirestore.instance.collection('config').doc('categorias').get().then((d) {
      final l = ((d.data()?['lista'] as List?) ?? const []).map((e) => e.toString()).toList();
      if (l.isNotEmpty && mounted) {
        setState(() {
          _cats = l;
          if (!_cats.contains(_cat)) _cat = _cats.first;
        });
      }
    }).catchError((_) {});
  }

  @override
  void dispose() {
    _titulo.dispose();
    _desc.dispose();
    _ubic.dispose();
    super.dispose();
  }

  void _msg(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  Future<void> _elegirFoto() async {
    final src = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Tomar foto'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera)),
          ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Elegir de la galería'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
        ]),
      ),
    );
    if (src == null) return;
    try {
      // Se reduce y comprime aquí mismo para que quepa en un documento de Firestore (<1 MB).
      final x = await ImagePicker()
          .pickImage(source: src, maxWidth: 900, maxHeight: 900, imageQuality: 55);
      if (x == null) return;
      final bytes = await x.readAsBytes();
      if (bytes.length > 650 * 1024) {
        _msg('La foto es demasiado pesada. Prueba con otra.');
        return;
      }
      setState(() => _foto = bytes);
    } catch (e) {
      _msg('No se pudo abrir la foto: $e');
    }
  }

  Future<void> _enviar() async {
    if (_titulo.text.trim().isEmpty) {
      _msg('Escribe un título para el reporte.');
      return;
    }
    if (_ubic.text.trim().isEmpty) {
      _msg('Indica el salón o ubicación.');
      return;
    }
    setState(() => _enviando = true);
    final db = FirebaseFirestore.instance;
    try {
      String folio;
      try {
        folio = await db.runTransaction((tx) async {
          final ref = db.collection('contadores').doc('reportes');
          final s = await tx.get(ref);
          final n = ((s.data()?['n'] ?? 0) as num).toInt() + 1;
          tx.set(ref, {'n': n});
          return 'REP-${n.toString().padLeft(4, '0')}';
        });
      } catch (_) {
        folio = 'REP-${(DateTime.now().millisecondsSinceEpoch % 10000).toString().padLeft(4, '0')}';
      }

      await db.collection('reportes').add({
        'titulo': _titulo.text.trim(),
        'categoria': _cat,
        'ubicacion': _ubic.text.trim(),
        'prioridad': _prio,
        'descripcion': _desc.text.trim(),
        'reportadoPor': widget.nombre,
        'uidAutor': widget.uid,
        'estado': 'Pendiente',
        'folio': folio,
        'comentarios': <Map<String, dynamic>>[],
        if (_foto != null) 'fotoBase64': base64Encode(_foto!),
        'fechaCreacion': FieldValue.serverTimestamp(),
      });

      try {
        await db.collection('notificaciones').add({
          'uidDestino': widget.uid,
          'tipo': 'recibido',
          'titulo': 'Recibimos tu reporte',
          'mensaje': '«${_titulo.text.trim()}» se envió correctamente. Estamos por revisarlo.',
          'leida': false,
          'fecha': FieldValue.serverTimestamp(),
        });
      } catch (_) {}

      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => _PantallaEnviado(
          nombre: widget.nombre,
          folio: folio,
          titulo: _titulo.text.trim(),
          ubicacion: _ubic.text.trim(),
          prioridad: _prio,
          onVer: widget.onVerMisReportes,
        ),
      ));
    } catch (e) {
      if (mounted) {
        setState(() => _enviando = false);
        _msg('No se pudo enviar: $e');
      }
    }
  }

  Widget _campo(String etiqueta, TextEditingController c, String hint, {int lineas = 1}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(etiqueta, style: _t(13, _w6, _C.texto)),
          const SizedBox(height: 6),
          TextField(
            controller: c,
            minLines: lineas,
            maxLines: lineas == 1 ? 1 : 5,
            style: _t(13, _w4, _C.texto),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: _t(13, _w4, _C.textoSec),
              filled: true,
              fillColor: _C.tarjeta,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _C.borde)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _C.primario)),
            ),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.fondo,
      body: SafeArea(
        child: Column(children: [
          const _EncabezadoVolver('Nuevo reporte'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                GestureDetector(
                  onTap: _elegirFoto,
                  child: Container(
                    height: _foto == null ? 90 : 160,
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: _C.tarjeta,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _C.borde),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _foto == null
                        ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                  color: _C.azulBorde, shape: BoxShape.circle),
                              child: const Icon(Icons.photo_camera_outlined,
                                  size: 18, color: _C.primario),
                            ),
                            const SizedBox(height: 8),
                            Text('Adjuntar fotografía', style: _t(14, _w6, _C.texto)),
                          ])
                        : Stack(fit: StackFit.expand, children: [
                            Image.memory(_foto!, fit: BoxFit.cover),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: InkWell(
                                onTap: () => setState(() => _foto = null),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                      color: Colors.white, shape: BoxShape.circle),
                                  child: const Icon(Icons.close, size: 16),
                                ),
                              ),
                            ),
                          ]),
                  ),
                ),
                Text('Categoría', style: _t(13, _w6, _C.texto)),
                const SizedBox(height: 7),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final c in _cats)
                    GestureDetector(
                      onTap: () => setState(() => _cat = c),
                      child: Container(
                        height: 34,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _cat == c ? _C.azulBorde : _C.tarjeta,
                          borderRadius: BorderRadius.circular(999),
                          border: _cat == c ? null : Border.all(color: _C.borde),
                        ),
                        child: Text(c,
                            style: _t(11, _cat == c ? _w6 : _w5,
                                _cat == c ? _C.primario : _C.texto)),
                      ),
                    ),
                ]),
                const SizedBox(height: 12),
                _campo('Título', _titulo, 'Proyector no enciende'),
                _campo('Descripción', _desc, 'Describe el problema con más detalle', lineas: 3),
                _campo('Salón / Ubicación', _ubic, 'Edificio B, salón 204'),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Prioridad', style: _t(13, _w6, _C.texto)),
                  Text('¿Qué tan urgente es?', style: _t(10, _w4, _C.textoSec)),
                ]),
                const SizedBox(height: 7),
                Row(children: [
                  for (int i = 0; i < _prioridades.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(child: _selectorPrioridad(_prioridades[i])),
                  ],
                ]),
                const SizedBox(height: 16),
                _BotonPrimario('Enviar reporte', onTap: _enviar, cargando: _enviando),
                const SizedBox(height: 12),
                Center(
                    child: Text('Tu reporte se enviará al equipo de atención escolar.',
                        style: _t(10, _w4, _C.textoSec))),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _selectorPrioridad(String p) {
    final sel = _prio == p;
    final (fg, bg) = _estiloPrioridad(p);
    return GestureDetector(
      onTap: () => setState(() => _prio = p),
      child: Container(
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: sel ? bg : _C.tarjeta,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: sel ? fg : _C.borde),
        ),
        child: Text(p, style: _t(12, _w6, fg)),
      ),
    );
  }
}

class _PantallaEnviado extends StatelessWidget {
  final String nombre;
  final String folio;
  final String titulo;
  final String ubicacion;
  final String prioridad;
  final VoidCallback onVer;
  const _PantallaEnviado({
    required this.nombre,
    required this.folio,
    required this.titulo,
    required this.ubicacion,
    required this.prioridad,
    required this.onVer,
  });

  @override
  Widget build(BuildContext context) {
    final primer = nombre.trim().split(RegExp(r'\s+')).first;
    return Scaffold(
      backgroundColor: _C.fondo,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 76, 24, 32),
          child: Column(children: [
            Container(
              width: 112,
              height: 112,
              decoration: const BoxDecoration(color: _C.verdeBg, shape: BoxShape.circle),
              child: Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration:
                      const BoxDecoration(color: _C.verde, shape: BoxShape.circle),
                  child: const Icon(Icons.check, size: 36, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('¡Reporte enviado!', style: _t(24, _w7, _C.texto)),
            const SizedBox(height: 12),
            Text(
                'Gracias, $primer. Tu reporte ayuda a mejorar nuestra escuela. Te avisaremos cuando haya novedades.',
                textAlign: TextAlign.center,
                style: _t(14, _w4, _C.textoSec, h: 1.5)),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: _cardDeco(),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Número de reporte', style: _t(11, _w4, _C.textoSec)),
                  Text(folio, style: _t(12, _w7, _C.primario)),
                ]),
                const SizedBox(height: 8),
                Text(titulo, style: _t(14, _w6, _C.texto)),
                const SizedBox(height: 8),
                Text('$ubicacion · Prioridad ${prioridad.toLowerCase()}',
                    style: _t(12, _w4, _C.textoSec)),
              ]),
            ),
            const SizedBox(height: 24),
            _BotonPrimario('Ver mis reportes', onTap: () {
              onVer();
              Navigator.of(context).popUntil((r) => r.isFirst);
            }),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// NOTIFICACIONES (dentro de la app, guardadas en Firestore)
// ---------------------------------------------------------------------------

class _PantallaNotificaciones extends StatelessWidget {
  final String uid;
  final Stream<QuerySnapshot<Map<String, dynamic>>> stream;
  const _PantallaNotificaciones({required this.uid, required this.stream});

  (IconData, Color, Color) _icono(String tipo) {
    switch (tipo) {
      case 'proceso':
        return (Icons.build_outlined, _C.primario, _C.azulBg);
      case 'asignado':
        return (Icons.engineering_outlined, _C.primario, _C.azulBg);
      case 'resuelto':
        return (Icons.check_circle_outline, _C.verde, _C.verdeBg);
      default:
        return (Icons.assignment_turned_in_outlined, _C.primario, _C.azulBg);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.fondo,
      body: SafeArea(
        child: Column(children: [
          const _EncabezadoVolver('Notificaciones'),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: stream,
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final docs = snap.data!.docs.toList();
                DateTime f(QueryDocumentSnapshot<Map<String, dynamic>> d) {
                  final v = d.data()['fecha'];
                  return v is Timestamp ? v.toDate() : DateTime.now();
                }

                docs.sort((a, b) => f(b).compareTo(f(a)));
                if (docs.isEmpty) {
                  return _vacio(Icons.notifications_none, 'Sin notificaciones',
                      'Aquí verás los avisos sobre el avance de tus reportes.');
                }
                final sinLeer = docs.where((d) => d.data()['leida'] != true).toList();
                final ahora = DateTime.now();
                final hoy = DateTime(ahora.year, ahora.month, ahora.day);
                final semana = hoy.subtract(const Duration(days: 6));
                final gHoy = docs.where((d) => !f(d).isBefore(hoy)).toList();
                final gSem =
                    docs.where((d) => f(d).isBefore(hoy) && !f(d).isBefore(semana)).toList();
                final gAnt = docs.where((d) => f(d).isBefore(semana)).toList();

                Widget tarjeta(QueryDocumentSnapshot<Map<String, dynamic>> d) {
                  final m = d.data();
                  final nueva = m['leida'] != true;
                  final (ic, fg, bg) = _icono((m['tipo'] ?? '').toString());
                  final fecha = f(d);
                  final reciente = !fecha.isBefore(hoy);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: nueva ? () => d.reference.update({'leida': true}) : null,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: _cardDeco(
                            color: nueva ? _C.azulBg : _C.tarjeta,
                            borde: nueva ? _C.azulBorde : _C.borde),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                                color: bg, borderRadius: BorderRadius.circular(10)),
                            child: Icon(ic, size: 18, color: fg),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Expanded(
                                    child: Text('${m['titulo'] ?? ''}',
                                        style: _t(13, _w6, _C.texto))),
                                if (nueva)
                                  Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                          color: _C.primario, shape: BoxShape.circle)),
                              ]),
                              const SizedBox(height: 6),
                              Text('${m['mensaje'] ?? ''}',
                                  style: _t(12, _w4, _C.textoSec, h: 1.45)),
                              const SizedBox(height: 6),
                              Text(reciente ? _hace(fecha) : _fechaHora(fecha),
                                  style: _t(10, _w4, _C.textoSec)),
                            ]),
                          ),
                        ]),
                      ),
                    ),
                  );
                }

                Widget grupo(String t, List<QueryDocumentSnapshot<Map<String, dynamic>>> l) =>
                    l.isEmpty
                        ? const SizedBox.shrink()
                        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: Text(t, style: _t(12, _w6, _C.textoSec)),
                            ),
                            for (final d in l) tarjeta(d),
                          ]);

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text('${sinLeer.length} sin leer', style: _t(12, _w6, _C.texto)),
                        if (sinLeer.isNotEmpty)
                          GestureDetector(
                            onTap: () async {
                              final batch = FirebaseFirestore.instance.batch();
                              for (final d in sinLeer) {
                                batch.update(d.reference, {'leida': true});
                              }
                              await batch.commit();
                            },
                            child: Text('Marcar como leídas', style: _t(11, _w6, _C.primario)),
                          ),
                      ]),
                    ),
                    grupo('Hoy', gHoy),
                    grupo('Esta semana', gSem),
                    grupo('Anteriores', gAnt),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(children: [
                        const Icon(Icons.notifications_none, size: 16, color: _C.textoSec),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Text('Puedes ajustar tus notificaciones desde Perfil.',
                                style: _t(11, _w4, _C.textoSec))),
                      ]),
                    ),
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