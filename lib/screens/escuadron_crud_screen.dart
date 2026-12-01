import 'package:flutter/material.dart';
import '../data/animal_repository.dart';

class EscuadronCrudScreen extends StatefulWidget {
  const EscuadronCrudScreen({super.key});

  @override
  State<EscuadronCrudScreen> createState() => _EscuadronCrudScreenState();
}

class _EscuadronCrudScreenState extends State<EscuadronCrudScreen> {
  final AnimalRepository _repo = AnimalRepository();

  List<RegistroDB> _animales = [];
  List<RegistroDB> _especies = [];
  List<RegistroDB> _jugadores = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarTodo();
  }

  void _mostrarMensaje(String texto, {bool esError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: esError ? Colors.redAccent : Colors.green.shade700,
      ),
    );
  }

  Future<void> _cargarTodo() async {
    setState(() => _cargando = true);
    try {
      final resultados = await Future.wait([
        _repo.obtenerAnimales(),
        _repo.obtenerEspecies(),
        _repo.obtenerJugadores(),
      ]);
      if (!mounted) return;
      setState(() {
        _animales = resultados[0];
        _especies = resultados[1];
        _jugadores = resultados[2];
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _cargando = false);
      _mostrarMensaje('Error al consultar Supabase: $e', esError: true);
    }
  }

  Future<void> _eliminarAnimal(int id, String apodo) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF181824),
        title: const Text('Liberar unidad'),
        content: Text('¿Eliminar a "$apodo" del escuadrón?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await _repo.eliminarAnimal(id);
      _mostrarMensaje('Unidad "$apodo" eliminada correctamente.');
      await _cargarTodo();
    } catch (e) {
      _mostrarMensaje('Error al eliminar unidad: $e', esError: true);
    }
  }

  void _abrirFormulario({RegistroDB? animalExistente}) {
    final formKey = GlobalKey<FormState>();
    final esEdicion = animalExistente != null;

    final apodoCtrl = TextEditingController(
      text: esEdicion ? animalExistente['apodo'] : '',
    );
    final nivelCtrl = TextEditingController(
      text: esEdicion ? animalExistente['nivel'].toString() : '1',
    );
    final saludCtrl = TextEditingController(
      text: esEdicion ? animalExistente['salud_actual'].toString() : '100',
    );

    String? jugadorSeleccionado = esEdicion
        ? animalExistente['jugador_id']
        : (_jugadores.isNotEmpty ? _jugadores.first['id'] : null);
    int? especieSeleccionada = esEdicion
        ? animalExistente['especie_id']
        : (_especies.isNotEmpty ? _especies.first['id'] : null);
    bool esActivo = esEdicion ? (animalExistente['es_activo'] ?? false) : false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF181824),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    esEdicion ? 'Editar Unidad' : 'Reclutar Nueva Unidad',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (!esEdicion) ...[
                    DropdownButtonFormField<String>(
                      initialValue: jugadorSeleccionado,
                      decoration: const InputDecoration(labelText: 'Comandante'),
                      items: _jugadores
                          .map((j) => DropdownMenuItem<String>(
                                value: j['id'],
                                child: Text(j['nombre_comandante']),
                              ))
                          .toList(),
                      validator: (v) =>
                          v == null ? 'Selecciona un comandante' : null,
                      onChanged: (val) =>
                          setModalState(() => jugadorSeleccionado = val),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<int>(
                      initialValue: especieSeleccionada,
                      decoration: const InputDecoration(labelText: 'Especie'),
                      items: _especies
                          .map((e) => DropdownMenuItem<int>(
                                value: e['id'],
                                child: Text(
                                    '${e['nombre']} (${e['clase_combate']})'),
                              ))
                          .toList(),
                      validator: (v) =>
                          v == null ? 'Selecciona una especie' : null,
                      onChanged: (val) =>
                          setModalState(() => especieSeleccionada = val),
                    ),
                    const SizedBox(height: 10),
                  ],
                  TextFormField(
                    controller: apodoCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Apodo de unidad'),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'El apodo no puede estar vacío';
                      }
                      if (val.trim().length < 2) {
                        return 'Mínimo 2 caracteres';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: nivelCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Nivel'),
                          validator: (val) {
                            final n = int.tryParse(val ?? '');
                            if (n == null || n < 1 || n > 100) {
                              return 'Nivel entre 1 y 100';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: saludCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Salud'),
                          validator: (val) {
                            final s = int.tryParse(val ?? '');
                            if (s == null || s < 1 || s > 9999) {
                              return 'Salud mayor a 0';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Unidad activa en cuartel'),
                    activeThumbColor: Colors.amber,
                    value: esActivo,
                    onChanged: (val) => setModalState(() => esActivo = val),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;

                      final apodo = apodoCtrl.text.trim();
                      final nivel = int.parse(nivelCtrl.text.trim());
                      final salud = int.parse(saludCtrl.text.trim());

                      Navigator.pop(ctx);
                      try {
                        if (esEdicion) {
                          await _repo.actualizarAnimal(
                            id: animalExistente['id'],
                            apodo: apodo,
                            nivel: nivel,
                            saludActual: salud,
                            esActivo: esActivo,
                          );
                          _mostrarMensaje('Unidad "$apodo" actualizada.');
                        } else {
                          await _repo.crearAnimal(
                            jugadorId: jugadorSeleccionado!,
                            especieId: especieSeleccionada!,
                            apodo: apodo,
                            nivel: nivel,
                            saludActual: salud,
                            esActivo: esActivo,
                          );
                          _mostrarMensaje('Unidad "$apodo" registrada.');
                        }
                        await _cargarTodo();
                      } catch (e) {
                        _mostrarMensaje(
                          'Error al guardar en Supabase: $e',
                          esError: true,
                        );
                      }
                    },
                    child: Text(
                      esEdicion ? 'Guardar Cambios' : 'Registrar Unidad',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escuadrón War Animals'),
        backgroundColor: const Color(0xFF14141F),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.amber),
            onPressed: _cargarTodo,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.amber,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('Reclutar',
            style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => _abrirFormulario(),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : _animales.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.pets, size: 64, color: Colors.white38),
                      SizedBox(height: 12),
                      Text(
                        'No hay unidades registradas en el escuadrón',
                        style: TextStyle(fontSize: 16, color: Colors.white70),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _animales.length,
                  itemBuilder: (context, index) {
                    final item = _animales[index];
                    final especie = item['especies_animales'] ?? {};
                    final jugador = item['jugadores'] ?? {};
                    final bool activo = item['es_activo'] ?? false;

                    return Card(
                      color: const Color(0xFF181824),
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              activo ? Colors.amber : Colors.grey.shade800,
                          child: Text(
                            'Nv.${item['nivel']}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: activo ? Colors.black : Colors.white,
                            ),
                          ),
                        ),
                        title: Text(
                          item['apodo'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${especie['nombre'] ?? 'Especie'} • HP: ${item['salud_actual']}\nComandante: ${jugador['nombre_comandante'] ?? ''}',
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon:
                                  const Icon(Icons.edit, color: Colors.amber),
                              onPressed: () =>
                                  _abrirFormulario(animalExistente: item),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.redAccent),
                              onPressed: () =>
                                  _eliminarAnimal(item['id'], item['apodo']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}