import 'package:supabase_flutter/supabase_flutter.dart';

typedef RegistroDB = Map<String, dynamic>;

class AnimalRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<RegistroDB>> obtenerAnimales() async {
    final response = await _client
        .from('animales_jugador')
        .select('*, especies_animales(nombre, clase_combate), jugadores(nombre_comandante)')
        .order('id', ascending: true);
    return List<RegistroDB>.from(response);
  }

  Future<List<RegistroDB>> obtenerEspecies() async {
    final response = await _client
        .from('especies_animales')
        .select('id, nombre, clase_combate')
        .order('id', ascending: true);
    return List<RegistroDB>.from(response);
  }

  Future<List<RegistroDB>> obtenerJugadores() async {
    final response = await _client
        .from('jugadores')
        .select('id, nombre_comandante')
        .order('nombre_comandante', ascending: true);
    return List<RegistroDB>.from(response);
  }

  Future<void> crearAnimal({
    required String jugadorId,
    required int especieId,
    required String apodo,
    required int nivel,
    required int saludActual,
    required bool esActivo,
  }) async {
    await _client.from('animales_jugador').insert({
      'jugador_id': jugadorId,
      'especie_id': especieId,
      'apodo': apodo,
      'nivel': nivel,
      'salud_actual': saludActual,
      'es_activo': esActivo,
    });
  }

  Future<void> actualizarAnimal({
    required int id,
    required String apodo,
    required int nivel,
    required int saludActual,
    required bool esActivo,
  }) async {
    await _client.from('animales_jugador').update({
      'apodo': apodo,
      'nivel': nivel,
      'salud_actual': saludActual,
      'es_activo': esActivo,
    }).eq('id', id);
  }

  Future<void> eliminarAnimal(int id) async {
    await _client.from('animales_jugador').delete().eq('id', id);
  }
}