import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:record/record.dart';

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
      home: const AuthGate(),
    );
  }
}

// ---------------------------------------------------------------------------
// MODELOS
// ---------------------------------------------------------------------------

class PerfilUsuario {
  final String uid;
  final String nombre;
  final String correo;
  final String rol;

  const PerfilUsuario({
    required this.uid,
    required this.nombre,
    required this.correo,
    required this.rol,
  });

  /// Solo Administrador y Prefecto pueden cambiar estado o eliminar reportes.
  bool get puedeGestionar => rol == 'Administrador' || rol == 'Prefecto';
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
    final data =
        rawData is Map<String, dynamic> ? rawData : <String, dynamic>{};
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

class ElementoJson {
  final String id;
  final String valorOriginal;
  final String valorModificado;
  final String palabraAgregada;
  final String fecha;

  const ElementoJson({
    required this.id,
    required this.valorOriginal,
    required this.valorModificado,
    required this.palabraAgregada,
    required this.fecha,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'valorOriginal': valorOriginal,
        'valorModificado': valorModificado,
        'palabraAgregada': palabraAgregada,
        'fecha': fecha,
      };

  factory ElementoJson.fromJson(Map<String, dynamic> json) {
    return ElementoJson(
      id: (json['id'] ?? '').toString(),
      valorOriginal: (json['valorOriginal'] ?? '').toString(),
      valorModificado: (json['valorModificado'] ?? '').toString(),
      palabraAgregada: (json['palabraAgregada'] ?? 'lol').toString(),
      fecha: (json['fecha'] ?? '').toString(),
    );
  }
}

// ---------------------------------------------------------------------------
// AUTENTICACIÓN
// ---------------------------------------------------------------------------

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        if (user == null) {
          return const PantallaAuth();
        }
        return _ContenedorSesion(key: ValueKey(user.uid), user: user);
      },
    );
  }
}

class _ContenedorSesion extends StatefulWidget {
  final User user;

  const _ContenedorSesion({super.key, required this.user});

  @override
  State<_ContenedorSesion> createState() => _ContenedorSesionState();
}

class _ContenedorSesionState extends State<_ContenedorSesion> {
  late final Stream<DocumentSnapshot<Map<String, dynamic>>> _streamUsuario;

  @override
  void initState() {
    super.initState();
    _streamUsuario = FirebaseFirestore.instance
        .collection('usuarios')
        .doc(widget.user.uid)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _streamUsuario,
      builder: (context, snapshot) {
        final data = snapshot.data?.data();
        final correo = widget.user.email ?? '';
        final nombreRespaldo = (widget.user.displayName != null &&
                widget.user.displayName!.trim().isNotEmpty)
            ? widget.user.displayName!
            : (correo.contains('@') ? correo.split('@').first : 'Usuario');

        final perfil = PerfilUsuario(
          uid: widget.user.uid,
          nombre: (data?['nombre'] ?? nombreRespaldo).toString(),
          correo: correo,
          rol: (data?['rol'] ?? 'Docente').toString(),
        );

        return PantallaPrincipal(perfil: perfil);
      },
    );
  }
}

String _mensajeErrorAuth(FirebaseAuthException e) {
  switch (e.code) {
    case 'invalid-email':
      return 'El correo no tiene un formato válido.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Correo o contraseña incorrectos.';
    case 'user-disabled':
      return 'Esta cuenta fue deshabilitada.';
    case 'email-already-in-use':
      return 'Ya existe una cuenta con ese correo.';
    case 'weak-password':
      return 'La contraseña es muy débil. Usa al menos 6 caracteres.';
    case 'network-request-failed':
      return 'Sin conexión a internet. Intenta de nuevo.';
    case 'too-many-requests':
      return 'Demasiados intentos. Espera unos minutos e intenta de nuevo.';
    case 'operation-not-allowed':
      return 'El acceso con correo y contraseña no está activado en Firebase.';
    case 'keychain-error':
      return 'iOS bloqueó el acceso al llavero. Reinstala la app e intenta de nuevo.';
    default:
      return 'No se pudo completar la acción (${e.code}).';
  }
}

class PantallaAuth extends StatefulWidget {
  const PantallaAuth({super.key});

  @override
  State<PantallaAuth> createState() => _PantallaAuthState();
}

class _PantallaAuthState extends State<PantallaAuth> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nombreCtrl = TextEditingController();
  final TextEditingController _correoCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  final TextEditingController _pass2Ctrl = TextEditingController();

  bool _modoRegistro = false;
  bool _cargando = false;
  bool _ocultarPass = true;

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _correoCtrl.dispose();
    _passCtrl.dispose();
    _pass2Ctrl.dispose();
    super.dispose();
  }

  void _mostrarMensaje(String texto, {bool error = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: error ? AppColors.urgente : AppColors.resuelto,
      ),
    );
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _cargando = true;
    });

    try {
      final auth = FirebaseAuth.instance;
      final correo = _correoCtrl.text.trim();

      if (_modoRegistro) {
        final nombre = _nombreCtrl.text.trim();
        final cred = await auth.createUserWithEmailAndPassword(
          email: correo,
          password: _passCtrl.text,
        );
        await cred.user?.updateDisplayName(nombre);

        try {
          await FirebaseFirestore.instance
              .collection('usuarios')
              .doc(cred.user!.uid)
              .set({
            'nombre': nombre,
            'correo': correo,
            'rol': 'Docente',
            'fechaCreacion': FieldValue.serverTimestamp(),
          });
        } catch (_) {
          // Si falla, la app usa el nombre de la cuenta y el rol Docente.
        }
      } else {
        await auth.signInWithEmailAndPassword(
          email: correo,
          password: _passCtrl.text,
        );
      }
    } on FirebaseAuthException catch (e) {
      _mostrarMensaje(_mensajeErrorAuth(e));
    } catch (e) {
      _mostrarMensaje('Ocurrió un error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  Future<void> _recuperarContrasena() async {
    final correo = _correoCtrl.text.trim();
    if (correo.isEmpty || !correo.contains('@')) {
      _mostrarMensaje('Escribe tu correo arriba y vuelve a tocar el enlace.');
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: correo);
      _mostrarMensaje(
        'Te enviamos un correo para restablecer tu contraseña.',
        error: false,
      );
    } on FirebaseAuthException catch (e) {
      _mostrarMensaje(_mensajeErrorAuth(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final registro = _modoRegistro;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.asset(
                        'assets/images/logo_sre.png',
                        width: 76,
                        height: 76,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(
                          width: 76,
                          height: 76,
                          color: AppColors.primaryLight,
                          child: const Icon(
                            Icons.school_rounded,
                            size: 40,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Sistema de Reportes',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Control e Incidencias Escolares',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            registro ? 'Crear cuenta' : 'Iniciar sesión',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          if (registro) ...[
                            TextFormField(
                              controller: _nombreCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Nombre completo',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                              validator: (valor) {
                                if (valor == null || valor.trim().length < 3) {
                                  return 'Escribe tu nombre completo';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextFormField(
                            controller: _correoCtrl,
                            keyboardType: TextInputType.emailAddress,
                            autocorrect: false,
                            decoration: const InputDecoration(
                              labelText: 'Correo electrónico',
                              prefixIcon: Icon(Icons.mail_outline_rounded),
                            ),
                            validator: (valor) {
                              final v = valor?.trim() ?? '';
                              if (v.isEmpty ||
                                  !v.contains('@') ||
                                  !v.contains('.')) {
                                return 'Escribe un correo válido';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _passCtrl,
                            obscureText: _ocultarPass,
                            decoration: InputDecoration(
                              labelText: 'Contraseña',
                              prefixIcon:
                                  const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _ocultarPass
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _ocultarPass = !_ocultarPass;
                                  });
                                },
                              ),
                            ),
                            validator: (valor) {
                              if (valor == null || valor.length < 6) {
                                return 'Mínimo 6 caracteres';
                              }
                              return null;
                            },
                          ),
                          if (registro) ...[
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _pass2Ctrl,
                              obscureText: _ocultarPass,
                              decoration: const InputDecoration(
                                labelText: 'Confirmar contraseña',
                                prefixIcon: Icon(Icons.lock_outline_rounded),
                              ),
                              validator: (valor) {
                                if (valor != _passCtrl.text) {
                                  return 'Las contraseñas no coinciden';
                                }
                                return null;
                              },
                            ),
                          ],
                          if (!registro)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed:
                                    _cargando ? null : _recuperarContrasena,
                                child: const Text(
                                  '¿Olvidaste tu contraseña?',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            )
                          else
                            const SizedBox(height: 8),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: FilledButton(
                              onPressed: _cargando ? null : _enviar,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _cargando
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      registro ? 'Crear cuenta' : 'Entrar',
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
                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: _cargando
                          ? null
                          : () {
                              setState(() {
                                _modoRegistro = !_modoRegistro;
                                _formKey.currentState?.reset();
                              });
                            },
                      child: Text(
                        registro
                            ? '¿Ya tienes cuenta? Inicia sesión'
                            : '¿No tienes cuenta? Regístrate',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PANTALLA PRINCIPAL + PÍLDORA RELOJ PERSISTENTE + BARRA FLOTANTE
// ---------------------------------------------------------------------------

class PantallaPrincipal extends StatefulWidget {
  final PerfilUsuario perfil;

  const PantallaPrincipal({super.key, required this.perfil});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal>
    with SingleTickerProviderStateMixin {
  static const int _indiceGrito = 4;

  int _indiceActual = 0;
  late final AnimationController _relojCtrl;
  double _ultimoProgreso = 0.0;

  // Solo la píldora escucha este contador, así no se reconstruyen las
  // demás pestañas cada vez que da una vuelta.
  final ValueNotifier<int> _vueltas = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _relojCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )
      ..addListener(() {
        final actual = _relojCtrl.value;
        if (actual < _ultimoProgreso) {
          _vueltas.value++;
        }
        _ultimoProgreso = actual;
      })
      ..repeat();
  }

  @override
  void dispose() {
    _relojCtrl.dispose();
    _vueltas.dispose();
    super.dispose();
  }

  void _cambiarPestana(int nuevoIndice) {
    setState(() {
      _indiceActual = nuevoIndice;
    });
  }

  @override
  Widget build(BuildContext context) {
    final perfil = widget.perfil;

    final paginas = <Widget>[
      TabInicio(
        perfil: perfil,
        onNuevoReporte: () => _cambiarPestana(2),
        onVerTodos: () => _cambiarPestana(1),
      ),
      TabReportes(perfil: perfil),
      TabNuevoReporte(
        perfil: perfil,
        onReporteGuardado: () => _cambiarPestana(1),
      ),
      const TabJsonCrud(),
      TabGrito(activo: _indiceActual == _indiceGrito),
      TabPerfil(perfil: perfil),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _indiceActual,
        children: paginas,
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ColoredBox(
            color: AppColors.background,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Align(
                alignment: Alignment.centerRight,
                child: _PildoraManecillaReloj(
                  animacion: _relojCtrl,
                  vueltas: _vueltas,
                ),
              ),
            ),
          ),
          _BarraNavegacionFlotante(
            indiceActual: _indiceActual,
            onSeleccionar: _cambiarPestana,
          ),
        ],
      ),
    );
  }
}

/// Píldora persistente con manecilla giratoria y contador de vueltas.
class _PildoraManecillaReloj extends StatelessWidget {
  final Animation<double> animacion;
  final ValueListenable<int> vueltas;

  const _PildoraManecillaReloj({
    required this.animacion,
    required this.vueltas,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 1.5),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: animacion,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: animacion.value * 2 * math.pi,
                        child: child,
                      );
                    },
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        margin: const EdgeInsets.only(top: 2),
                        width: 2.2,
                        height: 9,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 4.5,
                    height: 4.5,
                    decoration: const BoxDecoration(
                      color: AppColors.urgente,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          ValueListenableBuilder<int>(
            valueListenable: vueltas,
            builder: (context, valor, _) {
              return Text(
                'Vueltas: $valor',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _BarraNavegacionFlotante extends StatelessWidget {
  final int indiceActual;
  final ValueChanged<int> onSeleccionar;

  const _BarraNavegacionFlotante({
    required this.indiceActual,
    required this.onSeleccionar,
  });

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).padding.bottom;
    final margenInferior = inset > 0 ? inset * 0.3 : 12.0;

    return ColoredBox(
      color: AppColors.background,
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 6, 12, margenInferior + 2),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A0F172A),
                blurRadius: 18,
                offset: Offset(0, 6),
              ),
            ],
          ),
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
                icono: Icons.data_object_outlined,
                iconoActivo: Icons.data_object_rounded,
                etiqueta: 'JSON',
                activo: indiceActual == 3,
                onTap: () => onSeleccionar(3),
              ),
              _ItemNavCompacto(
                icono: Icons.mic_none_rounded,
                iconoActivo: Icons.mic_rounded,
                etiqueta: 'Grito',
                activo: indiceActual == 4,
                onTap: () => onSeleccionar(4),
              ),
              _ItemNavCompacto(
                icono: Icons.person_outline_rounded,
                iconoActivo: Icons.person_rounded,
                etiqueta: 'Perfil',
                activo: indiceActual == 5,
                onTap: () => onSeleccionar(5),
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
        borderRadius: BorderRadius.circular(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: activo ? AppColors.primaryLight : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                activo ? iconoActivo : icono,
                size: 20,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              etiqueta,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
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

// ---------------------------------------------------------------------------
// TAB INICIO
// ---------------------------------------------------------------------------

class TabInicio extends StatelessWidget {
  final PerfilUsuario perfil;
  final VoidCallback onNuevoReporte;
  final VoidCallback onVerTodos;

  const TabInicio({
    super.key,
    required this.perfil,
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                          Text(
                            'Hola, ${perfil.nombre}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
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
                  mensaje:
                      'Aún no hay reportes registrados en la base de datos.',
                  textoBoton: 'Crear primer reporte',
                  onAccion: onNuevoReporte,
                )
              else
                ...recientes.map(
                  (reporte) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _TarjetaReporte(
                      reporte: reporte,
                      onTap: () =>
                          _mostrarDetalleReporte(context, reporte, perfil),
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

// ---------------------------------------------------------------------------
// TAB REPORTES
// ---------------------------------------------------------------------------

class TabReportes extends StatefulWidget {
  final PerfilUsuario perfil;

  const TabReportes({super.key, required this.perfil});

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
                      onTap: () => _mostrarDetalleReporte(
                        context,
                        reporte,
                        widget.perfil,
                      ),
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

// ---------------------------------------------------------------------------
// TAB NUEVO REPORTE
// ---------------------------------------------------------------------------

class TabNuevoReporte extends StatefulWidget {
  final PerfilUsuario perfil;
  final VoidCallback onReporteGuardado;

  const TabNuevoReporte({
    super.key,
    required this.perfil,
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
  late final TextEditingController _reportadoPorCtrl;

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
  void initState() {
    super.initState();
    _reportadoPorCtrl = TextEditingController(text: widget.perfil.nombre);
  }

  @override
  void didUpdateWidget(covariant TabNuevoReporte oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Si el nombre llega después desde Firestore y el campo no fue editado,
    // lo actualizamos.
    if (oldWidget.perfil.nombre != widget.perfil.nombre &&
        (_reportadoPorCtrl.text.isEmpty ||
            _reportadoPorCtrl.text == oldWidget.perfil.nombre)) {
      _reportadoPorCtrl.text = widget.perfil.nombre;
    }
  }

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
        'uidAutor': widget.perfil.uid,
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

// ---------------------------------------------------------------------------
// TAB CRUD CON JSON
// ---------------------------------------------------------------------------

class TabJsonCrud extends StatefulWidget {
  const TabJsonCrud({super.key});

  @override
  State<TabJsonCrud> createState() => _TabJsonCrudState();
}

class _TabJsonCrudState extends State<TabJsonCrud> {
  final TextEditingController _valorCtrl = TextEditingController();
  final TextEditingController _sufijoCtrl = TextEditingController(text: 'lol');

  String _almacenJson = '[]';
  String? _ultimoValorDevuelto;
  String? _ultimoJsonDevuelto;

  @override
  void dispose() {
    _valorCtrl.dispose();
    _sufijoCtrl.dispose();
    super.dispose();
  }

  List<ElementoJson> _leerListaJson() {
    final decoded = jsonDecode(_almacenJson);
    if (decoded is! List) return <ElementoJson>[];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(ElementoJson.fromJson)
        .toList();
  }

  void _guardarListaJson(List<ElementoJson> items) {
    _almacenJson = jsonEncode(items.map((e) => e.toJson()).toList());
  }

  String _transformarConPalabraFinal(String texto, String palabra) {
    final base = texto.trim();
    final sufijo = palabra.trim().isEmpty ? 'lol' : palabra.trim();
    return '$base $sufijo';
  }

  void _agregarRegistro() {
    final original = _valorCtrl.text.trim();
    if (original.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Escribe un valor antes de agregarlo al JSON.'),
          backgroundColor: AppColors.urgente,
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    final sufijo =
        _sufijoCtrl.text.trim().isEmpty ? 'lol' : _sufijoCtrl.text.trim();
    final modificado = _transformarConPalabraFinal(original, sufijo);

    final nuevo = ElementoJson(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      valorOriginal: original,
      valorModificado: modificado,
      palabraAgregada: sufijo,
      fecha: _formatearFecha(DateTime.now()),
    );

    final lista = _leerListaJson()..insert(0, nuevo);

    setState(() {
      _guardarListaJson(lista);
      _ultimoValorDevuelto = nuevo.valorModificado;
      _ultimoJsonDevuelto =
          const JsonEncoder.withIndent('  ').convert(nuevo.toJson());
      _valorCtrl.clear();
    });
  }

  Future<void> _editarRegistro(ElementoJson item) async {
    final editValorCtrl = TextEditingController(text: item.valorOriginal);
    final editSufijoCtrl = TextEditingController(text: item.palabraAgregada);

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Editar registro JSON'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: editValorCtrl,
                decoration: const InputDecoration(
                  labelText: 'Valor base',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: editSufijoCtrl,
                decoration: const InputDecoration(
                  labelText: 'Palabra al final',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );

    if (confirmado == true && editValorCtrl.text.trim().isNotEmpty) {
      final nuevoOriginal = editValorCtrl.text.trim();
      final nuevoSufijo = editSufijoCtrl.text.trim().isEmpty
          ? 'lol'
          : editSufijoCtrl.text.trim();
      final actualizado = ElementoJson(
        id: item.id,
        valorOriginal: nuevoOriginal,
        valorModificado:
            _transformarConPalabraFinal(nuevoOriginal, nuevoSufijo),
        palabraAgregada: nuevoSufijo,
        fecha: _formatearFecha(DateTime.now()),
      );

      final lista = _leerListaJson().map((e) {
        return e.id == item.id ? actualizado : e;
      }).toList();

      if (mounted) {
        setState(() {
          _guardarListaJson(lista);
          _ultimoValorDevuelto = actualizado.valorModificado;
          _ultimoJsonDevuelto = const JsonEncoder.withIndent('  ')
              .convert(actualizado.toJson());
        });
      }
    }

    editValorCtrl.dispose();
    editSufijoCtrl.dispose();
  }

  void _eliminarRegistro(String id) {
    final lista = _leerListaJson()..removeWhere((e) => e.id == id);
    setState(() {
      _guardarListaJson(lista);
    });
  }

  @override
  Widget build(BuildContext context) {
    final registros = _leerListaJson();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: const Text('CRUD con JSON'),
      ),
      body: ListView(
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
                  'Agregar valor al JSON',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _valorCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Valor a enviar',
                    hintText: 'Ej. Hola mundo',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _sufijoCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Palabra agregada al final',
                    hintText: 'lol',
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton.icon(
                    onPressed: _agregarRegistro,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.data_object_rounded, size: 18),
                    label: const Text(
                      'Agregar y devolver JSON',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_ultimoJsonDevuelto != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.resueltoBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.resuelto),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Valor devuelto modificado:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.resuelto,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.copy_rounded,
                          size: 18,
                          color: AppColors.resuelto,
                        ),
                        tooltip: 'Copiar JSON',
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: _ultimoJsonDevuelto!),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('JSON copiado al portapapeles.'),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  Text(
                    _ultimoValorDevuelto ?? '',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SelectableText(
                      _ultimoJsonDevuelto!,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'Registros almacenados en JSON (${registros.length})',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          if (registros.isEmpty)
            const _EstadoVacio(
              mensaje:
                  'Aún no hay objetos en el JSON. Agrega un valor arriba para ver el resultado modificado.',
            )
          else
            ...registros.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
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
                          Expanded(
                            child: Text(
                              item.valorModificado,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 20,
                              color: AppColors.enRevision,
                            ),
                            onPressed: () => _editarRegistro(item),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: AppColors.urgente,
                            ),
                            onPressed: () => _eliminarRegistro(item.id),
                          ),
                        ],
                      ),
                      Text(
                        'Original: "${item.valorOriginal}" · Sufijo: "${item.palabraAgregada}"',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        jsonEncode(item.toJson()),
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// TAB SENSOR DE GRITO (MICRÓFONO)
// ---------------------------------------------------------------------------

class TabGrito extends StatefulWidget {
  /// true cuando esta pestaña es la visible. Al salir de ella se apaga el
  /// micrófono automáticamente.
  final bool activo;

  const TabGrito({super.key, required this.activo});

  @override
  State<TabGrito> createState() => _TabGritoState();
}

class _TabGritoState extends State<TabGrito> {
  // Rango de volumen que se mapea a 0..1 (en dBFS: 0 es el máximo posible).
  static const double _dbMin = -50.0;
  static const double _dbMax = -5.0;

  final AudioRecorder _grabador = AudioRecorder();
  StreamSubscription<Uint8List>? _suscripcion;
  Timer? _timerAviso;

  bool _escuchando = false;
  bool _iniciando = false;
  String? _error;

  double _nivel = 0.0; // 0..1 suavizado
  double _db = -100.0;
  double _umbral = 0.7; // sube el valor = hay que gritar más fuerte
  int _gritos = 0;
  bool _gritoActivo = false;
  DateTime _ultimoGrito = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void didUpdateWidget(covariant TabGrito oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activo && !widget.activo && _escuchando) {
      _detener();
    }
  }

  @override
  void dispose() {
    _timerAviso?.cancel();
    _suscripcion?.cancel();
    _grabador.dispose();
    super.dispose();
  }

  Future<void> _iniciar() async {
    if (_escuchando || _iniciando) return;

    setState(() {
      _iniciando = true;
      _error = null;
    });

    try {
      final permitido = await _grabador.hasPermission();
      if (!permitido) {
        if (!mounted) return;
        setState(() {
          _iniciando = false;
          _error =
              'No hay permiso de micrófono. Actívalo en Ajustes > SRE > Micrófono.';
        });
        return;
      }

      final flujo = await _grabador.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
        ),
      );

      _suscripcion = flujo.listen(
        _procesarAudio,
        onError: (Object e) {
          if (!mounted) return;
          setState(() {
            _error = 'Error del micrófono: $e';
          });
        },
      );

      if (!mounted) {
        await _detener();
        return;
      }

      setState(() {
        _escuchando = true;
        _iniciando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _iniciando = false;
        _escuchando = false;
        _error = 'No se pudo activar el micrófono: $e';
      });
    }
  }

  Future<void> _detener() async {
    await _suscripcion?.cancel();
    _suscripcion = null;
    try {
      await _grabador.stop();
    } catch (_) {
      // Ignorado: ya estaba detenido.
    }
    if (!mounted) return;
    setState(() {
      _escuchando = false;
      _nivel = 0.0;
      _db = -100.0;
      _gritoActivo = false;
    });
  }

  void _procesarAudio(Uint8List bytes) {
    final muestras = bytes.length ~/ 2;
    if (muestras == 0) return;

    final datos = ByteData.sublistView(bytes);
    double suma = 0.0;
    for (var i = 0; i < muestras; i++) {
      final v = datos.getInt16(i * 2, Endian.little) / 32768.0;
      suma += v * v;
    }

    final rms = math.sqrt(suma / muestras);
    final db = rms <= 0.00001 ? -100.0 : 20 * (math.log(rms) / math.ln10);
    final nuevo =
        ((db - _dbMin) / (_dbMax - _dbMin)).clamp(0.0, 1.0).toDouble();

    // Sube rápido y baja suave, para que la bola se vea fluida.
    final suavizado = nuevo > _nivel ? nuevo : (_nivel * 0.88 + nuevo * 0.12);

    final ahora = DateTime.now();
    var gritoNuevo = false;
    if (suavizado >= _umbral &&
        ahora.difference(_ultimoGrito).inMilliseconds > 800) {
      _ultimoGrito = ahora;
      gritoNuevo = true;
    }

    if (!mounted) return;

    setState(() {
      _db = db;
      _nivel = suavizado;
      if (gritoNuevo) {
        _gritos++;
        _gritoActivo = true;
      }
    });

    if (gritoNuevo) {
      HapticFeedback.heavyImpact();
      _timerAviso?.cancel();
      _timerAviso = Timer(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        setState(() {
          _gritoActivo = false;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorBola = Color.lerp(
          AppColors.enRevision,
          AppColors.urgente,
          _nivel,
        ) ??
        AppColors.enRevision;
    final tamanoBola = 44.0 + 40.0 * _nivel + (_gritoActivo ? 14.0 : 0.0);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: const Text('Sensor de grito'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        children: [
          Container(
            height: 280,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _gritoActivo ? AppColors.urgente : AppColors.border,
                width: _gritoActivo ? 2 : 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Stack(
                children: [
                  // Línea del umbral de grito.
                  Align(
                    alignment: Alignment(0, 1 - 2 * _umbral),
                    child: const SizedBox(
                      width: double.infinity,
                      height: 2,
                      child: ColoredBox(color: AppColors.urgenteBg),
                    ),
                  ),
                  const Positioned(
                    left: 10,
                    top: 8,
                    child: Text(
                      'Grita para mover la bola',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 10,
                    top: 8,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 150),
                      opacity: _gritoActivo ? 1 : 0,
                      child: const Text(
                        '¡GRITO DETECTADO!',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.urgente,
                        ),
                      ),
                    ),
                  ),
                  // Bola que sube con el volumen.
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: AnimatedAlign(
                      duration: const Duration(milliseconds: 90),
                      curve: Curves.easeOut,
                      alignment: Alignment(0, 1 - 2 * _nivel),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 90),
                        width: tamanoBola,
                        height: tamanoBola,
                        decoration: BoxDecoration(
                          color: colorBola,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: colorBola.withAlpha(
                                _gritoActivo ? 150 : 70,
                              ),
                              blurRadius: _gritoActivo ? 28 : 12,
                              spreadRadius: _gritoActivo ? 6 : 1,
                            ),
                          ],
                        ),
                        child: Icon(
                          _escuchando ? Icons.mic_rounded : Icons.mic_off_rounded,
                          color: Colors.white,
                          size: tamanoBola * 0.45,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _TarjetaResumen(
                  titulo: 'Volumen',
                  valor: _escuchando ? '${_db.round()} dB' : '--',
                  color: AppColors.enRevision,
                  fondo: AppColors.enRevisionBg,
                  icono: Icons.graphic_eq_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _TarjetaResumen(
                  titulo: 'Gritos',
                  valor: '$_gritos',
                  color: AppColors.urgente,
                  fondo: AppColors.urgenteBg,
                  icono: Icons.campaign_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
                  'Umbral de grito',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Slider(
                  value: _umbral,
                  min: 0.3,
                  max: 0.95,
                  onChanged: (valor) {
                    setState(() {
                      _umbral = valor;
                    });
                  },
                ),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Más sensible',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      'Hay que gritar más',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.urgenteBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _error!,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.urgente,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: _iniciando
                  ? null
                  : (_escuchando ? _detener : _iniciar),
              style: FilledButton.styleFrom(
                backgroundColor:
                    _escuchando ? AppColors.urgente : AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: Icon(
                _escuchando ? Icons.stop_rounded : Icons.mic_rounded,
                size: 20,
              ),
              label: Text(
                _iniciando
                    ? 'Activando...'
                    : (_escuchando ? 'Detener micrófono' : 'Activar micrófono'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          if (_gritos > 0)
            TextButton(
              onPressed: () {
                setState(() {
                  _gritos = 0;
                });
              },
              child: const Text('Reiniciar contador'),
            ),
          const SizedBox(height: 4),
          const Text(
            'El micrófono solo se usa mientras está activado y se apaga solo '
            'al cambiar de pestaña. El audio no se guarda ni se envía.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// TAB PERFIL
// ---------------------------------------------------------------------------

class TabPerfil extends StatelessWidget {
  final PerfilUsuario perfil;

  const TabPerfil({super.key, required this.perfil});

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
                        errorBuilder: (context, error, stackTrace) =>
                            Container(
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
                    Text(
                      perfil.nombre,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      perfil.correo,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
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
                child: Column(
                  children: [
                    const _FilaInfo(
                      icono: Icons.apartment_rounded,
                      titulo: 'Plantel',
                      valor: 'Institución Educativa SRE',
                    ),
                    const Divider(height: 20, color: AppColors.border),
                    _FilaInfo(
                      icono: Icons.badge_outlined,
                      titulo: 'Rol operativo',
                      valor: perfil.rol,
                    ),
                    const Divider(height: 20, color: AppColors.border),
                    const _FilaInfo(
                      icono: Icons.cloud_done_outlined,
                      titulo: 'Base de datos',
                      valor: 'Cloud Firestore conectado',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: () => FirebaseAuth.instance.signOut(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.urgente,
                    side: const BorderSide(color: AppColors.urgente),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: const Text(
                    'Cerrar sesión',
                    style: TextStyle(fontWeight: FontWeight.w700),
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

// ---------------------------------------------------------------------------
// WIDGETS AUXILIARES
// ---------------------------------------------------------------------------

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

void _mostrarDetalleReporte(
  BuildContext context,
  ReporteEscolar reporte,
  PerfilUsuario perfil,
) {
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
              Text(
                'Estado: ${reporte.estado}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              if (perfil.puedeGestionar) ...[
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
                  children:
                      ['Pendiente', 'En revisión', 'Resuelto'].map((estado) {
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
            ],
          ),
        ),
      );
    },
  );
}