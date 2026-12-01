import 'dart:convert';
import 'package:http/http.dart' as http;

class AnimalEncyclopediaEntry {
  final String id;
  final String commonName;
  final String tacticalAlias;
  final String scientificName;
  final String category;
  final String habitat;
  final String diet;
  final String summary;
  final String imageUrl;
  final bool discovered;

  const AnimalEncyclopediaEntry({
    required this.id,
    required this.commonName,
    required this.tacticalAlias,
    required this.scientificName,
    required this.category,
    required this.habitat,
    required this.diet,
    required this.summary,
    required this.imageUrl,
    this.discovered = true,
  });

  AnimalEncyclopediaEntry copyWith({
    String? summary,
    String? imageUrl,
  }) {
    return AnimalEncyclopediaEntry(
      id: id,
      commonName: commonName,
      tacticalAlias: tacticalAlias,
      scientificName: scientificName,
      category: category,
      habitat: habitat,
      diet: diet,
      summary: summary ?? this.summary,
      imageUrl: imageUrl ?? this.imageUrl,
      discovered: discovered,
    );
  }
}

class AnimalsApiService {
  static const String _wikiBaseUrl =
      'https://es.wikipedia.org/api/rest_v1/page/summary';

  /// Base local vinculada a los compañeros y fauna del juego.
  /// Se enriquece en tiempo real con la API de Wikipedia en Español.
  static final List<AnimalEncyclopediaEntry> _baseCatalog = [
    const AnimalEncyclopediaEntry(
      id: 'fox',
      commonName: 'Zorro rojo',
      tacticalAlias: 'Sky / Kitsune',
      scientificName: 'Vulpes vulpes',
      category: 'Mamífero',
      habitat: 'Bosques templados, praderas y zonas periurbanas',
      diet: 'Omnívoro (pequeños mamíferos, aves, insectos y frutos)',
      summary:
          'Cánido ágil de gran inteligencia y oído agudo. Destaca por su capacidad de adaptación a distintos entornos y su sigilo nocturno.',
      imageUrl: '',
      discovered: true,
    ),
    const AnimalEncyclopediaEntry(
      id: 'bear',
      commonName: 'Oso pardo',
      tacticalAlias: 'Lala (Tanque)',
      scientificName: 'Ursus arctos',
      category: 'Mamífero',
      habitat: 'Bosques densos y zonas montañosas del hemisferio norte',
      diet: 'Omnívoro (raíces, bayas, peces y pequeños vertebrados)',
      summary:
          'Uno de los carnívoros terrestres más grandes y resistentes. Posee una fuerza física extraordinaria y un olfato altamente desarrollado.',
      imageUrl: '',
      discovered: true,
    ),
    const AnimalEncyclopediaEntry(
      id: 'wolf',
      commonName: 'Lobo gris',
      tacticalAlias: 'Sombra (Rastreador)',
      scientificName: 'Canis lupus',
      category: 'Mamífero',
      habitat: 'Tundra, taiga, bosques y estepas',
      diet: 'Carnívoro (caza cooperativa en manada)',
      summary:
          'Depredador social altamente organizado que se comunica mediante vocalizaciones y lenguaje corporal para coordinar recorridos largos.',
      imageUrl: '',
      discovered: true,
    ),
    const AnimalEncyclopediaEntry(
      id: 'lion',
      commonName: 'León',
      tacticalAlias: 'Comandante Alfa',
      scientificName: 'Panthera leo',
      category: 'Mamífero',
      habitat: 'Sabanas y llanuras abiertas de África',
      diet: 'Carnívoro',
      summary:
          'Gran félido social que vive en manadas estructuradas. Reconocido por su potencia en distancias cortas y su rugido territorial.',
      imageUrl: '',
      discovered: true,
    ),
    const AnimalEncyclopediaEntry(
      id: 'eagle',
      commonName: 'Águila real',
      tacticalAlias: 'Vigía Aéreo',
      scientificName: 'Aquila chrysaetos',
      category: 'Ave',
      habitat: 'Zonas montañosas, acantilados y estepas',
      diet: 'Carnívoro',
      summary:
          'Ave rapaz de visión excepcional capaz de detectar presas a kilómetros de distancia mientras planea a gran altitud.',
      imageUrl: '',
      discovered: false,
    ),
  ];

  /// Consulta la API en español para un animal específico y combina sus datos.
  static Future<AnimalEncyclopediaEntry> fetchEnrichedAnimal(
    AnimalEncyclopediaEntry base,
  ) async {
    try {
      final encodedTitle = Uri.encodeComponent(base.commonName);
      final uri = Uri.parse('$_wikiBaseUrl/$encodedTitle');

      final response = await http.get(
        uri,
        headers: {
          'User-Agent': 'WarAnimalsRPG/1.0 (Educational Project)',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final String? extract = data['extract'];
        final String? thumb = data['thumbnail']?['source'];

        return base.copyWith(
          summary: (extract != null && extract.isNotEmpty)
              ? extract
              : base.summary,
          imageUrl: thumb ?? base.imageUrl,
        );
      }
    } catch (_) {
      // Si no hay conexión o tarda demasiado, devuelve los datos locales sin fallar.
    }
    return base;
  }

  /// Carga toda la enciclopedia enriquecida con la API.
  static Future<List<AnimalEncyclopediaEntry>> loadFullEncyclopedia() async {
    final futures = _baseCatalog.map((animal) => fetchEnrichedAnimal(animal));
    return Future.wait(futures);
  }
}