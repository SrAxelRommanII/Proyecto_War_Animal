import 'package:flutter/material.dart';
import '../data/animals_api_service.dart';

class EncyclopediaScreen extends StatefulWidget {
  const EncyclopediaScreen({super.key});

  @override
  State<EncyclopediaScreen> createState() => _EncyclopediaScreenState();
}

class _EncyclopediaScreenState extends State<EncyclopediaScreen> {
  static const Color _bgDark = Color(0xFF10131C);
  static const Color _cardDark = Color(0xFF181D2A);
  static const Color _accentAmber = Color(0xFFFFB800);

  List<AnimalEncyclopediaEntry> _allAnimals = [];
  List<AnimalEncyclopediaEntry> _filteredAnimals = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedFilter = 'TODOS';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final results = await AnimalsApiService.loadFullEncyclopedia();
    if (!mounted) return;
    setState(() {
      _allAnimals = results;
      _applyFilters();
      _isLoading = false;
    });
  }

  void _applyFilters() {
    _filteredAnimals = _allAnimals.where((animal) {
      final matchesSearch =
          animal.commonName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          animal.tacticalAlias.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          animal.scientificName.toLowerCase().contains(_searchQuery.toLowerCase());

      if (_selectedFilter == 'DESCUBIERTOS') {
        return matchesSearch && animal.discovered;
      } else if (_selectedFilter == 'MAMÍFEROS') {
        return matchesSearch && animal.category.toLowerCase() == 'mamífero';
      } else if (_selectedFilter == 'AVES') {
        return matchesSearch && animal.category.toLowerCase() == 'ave';
      }
      return matchesSearch;
    }).toList();
  }

  void _showAnimalDetail(AnimalEncyclopediaEntry animal) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: _accentAmber, width: 1.5),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 45,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _accentAmber.withOpacity(0.18),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: _accentAmber),
                              ),
                              child: Text(
                                'ALIADO: ${animal.tacticalAlias.toUpperCase()}',
                                style: const TextStyle(
                                  color: _accentAmber,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              animal.commonName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              animal.scientificName,
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 14,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      height: 190,
                      width: double.infinity,
                      color: _bgDark,
                      child: animal.imageUrl.isNotEmpty
                          ? Image.network(
                              animal.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.pets,
                                size: 64,
                                color: _accentAmber,
                              ),
                            )
                          : const Icon(
                              Icons.pets,
                              size: 64,
                              color: _accentAmber,
                            ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _buildInfoRow(Icons.category_outlined, 'Clasificación', animal.category),
                  const SizedBox(height: 10),
                  _buildInfoRow(Icons.terrain_outlined, 'Hábitat natural', animal.habitat),
                  const SizedBox(height: 10),
                  _buildInfoRow(Icons.restaurant_outlined, 'Alimentación', animal.diet),
                  const SizedBox(height: 18),
                  const Text(
                    'ARCHIVO ENCICLOPÉDICO (API)',
                    style: TextStyle(
                      color: _accentAmber,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    animal.summary,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _bgDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Icon(icon, color: _accentAmber, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDark,
      appBar: AppBar(
        backgroundColor: _cardDark,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'BESTIARIO Y ENCICLOPEDIA',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar desde API',
            onPressed: _loadData,
            icon: const Icon(Icons.sync, color: _accentAmber),
          ),
        ],
      ),
      body: Column(
        children: [
          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: TextField(
              style: const TextStyle(color: Colors.white),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                  _applyFilters();
                });
              },
              decoration: InputDecoration(
                hintText: 'Buscar especie o compañero (ej. Zorro, Lala)...',
                hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                prefixIcon: const Icon(Icons.search, color: _accentAmber),
                filled: true,
                fillColor: _cardDark,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Colors.white12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _accentAmber),
                ),
              ),
            ),
          ),
          // Filtros rápidos
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: ['TODOS', 'DESCUBIERTOS', 'MAMÍFEROS', 'AVES'].map((filter) {
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      filter,
                      style: TextStyle(
                        color: isSelected ? Colors.black : Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: _accentAmber,
                    backgroundColor: _cardDark,
                    side: BorderSide(
                      color: isSelected ? _accentAmber : Colors.white12,
                    ),
                    onSelected: (_) {
                      setState(() {
                        _selectedFilter = filter;
                        _applyFilters();
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          // Cuadrícula de animales
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: _accentAmber),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.74,
                    ),
                    itemCount: _filteredAnimals.length,
                    itemBuilder: (context, index) {
                      final animal = _filteredAnimals[index];
                      return GestureDetector(
                        onTap: () => _showAnimalDetail(animal),
                        child: Container(
                          decoration: BoxDecoration(
                            color: _cardDark,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: animal.discovered
                                  ? _accentAmber.withOpacity(0.65)
                                  : Colors.white12,
                              width: 1.3,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 5,
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(15),
                                  ),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Container(
                                        color: _bgDark,
                                        child: animal.imageUrl.isNotEmpty
                                            ? Image.network(
                                                animal.imageUrl,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    const Icon(
                                                  Icons.pets,
                                                  color: _accentAmber,
                                                  size: 40,
                                                ),
                                              )
                                            : const Icon(
                                                Icons.pets,
                                                color: _accentAmber,
                                                size: 40,
                                              ),
                                      ),
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.black87,
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(
                                              color: animal.discovered
                                                  ? _accentAmber
                                                  : Colors.white24,
                                            ),
                                          ),
                                          child: Text(
                                            animal.discovered ? 'ACTIVO' : 'BLOQUEADO',
                                            style: TextStyle(
                                              color: animal.discovered
                                                  ? _accentAmber
                                                  : Colors.white54,
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 4,
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        animal.commonName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        animal.tacticalAlias,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: _accentAmber,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Expanded(
                                        child: Text(
                                          animal.summary,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white60,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}