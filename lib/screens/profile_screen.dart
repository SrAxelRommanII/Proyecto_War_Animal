import 'dart:math' as math;
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  final String commanderName;

  const ProfileScreen({
    super.key,
    this.commanderName = 'Comandante Alfa',
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color _bgDark = Color(0xFF10131C);
  static const Color _cardDark = Color(0xFF181D2A);
  static const Color _accentAmber = Color(0xFFFFB800);

  // Ángulo de la brújula en grados (0° = Norte)
  double _compassHeading = 0.0;

  String _getCardinalDirection(double heading) {
    final normalized = (heading % 360 + 360) % 360;
    if (normalized >= 337.5 || normalized < 22.5) return 'N';
    if (normalized >= 22.5 && normalized < 67.5) return 'NE';
    if (normalized >= 67.5 && normalized < 112.5) return 'E';
    if (normalized >= 112.5 && normalized < 157.5) return 'SE';
    if (normalized >= 157.5 && normalized < 202.5) return 'S';
    if (normalized >= 202.5 && normalized < 247.5) return 'SO';
    if (normalized >= 247.5 && normalized < 292.5) return 'O';
    return 'NO';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDark,
      appBar: AppBar(
        backgroundColor: _cardDark,
        elevation: 0,
        centerTitle: true,
        leading: const Icon(Icons.explore, color: _accentAmber),
        title: const Text(
          'PERFIL DE COMANDANTE',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Calibrar Norte',
            onPressed: () => setState(() => _compassHeading = 0),
            icon: const Icon(Icons.my_location, color: _accentAmber),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            // Nombre y rumbo actual
            Text(
              widget.commanderName.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'RUMBO ACTUAL: ${_compassHeading.round()}° ${_getCardinalDirection(_compassHeading)}',
              style: const TextStyle(
                color: _accentAmber,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),

            // Avatar con Brújula funcional en el contorno
            GestureDetector(
              onHorizontalDragUpdate: (details) {
                setState(() {
                  _compassHeading = (_compassHeading + details.delta.dx) % 360;
                  if (_compassHeading < 0) _compassHeading += 360;
                });
              },
              child: SizedBox(
                width: 230,
                height: 230,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Anillo exterior giratorio con N, S, E, O
                    Transform.rotate(
                      angle: -_compassHeading * (math.pi / 180),
                      child: Container(
                        width: 215,
                        height: 215,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _cardDark,
                          border: Border.all(
                            color: _accentAmber.withOpacity(0.75),
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _accentAmber.withOpacity(0.18),
                              blurRadius: 18,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Stack(
                          children: const [
                            Align(
                              alignment: Alignment.topCenter,
                              child: Padding(
                                padding: EdgeInsets.only(top: 6),
                                child: Text(
                                  'N',
                                  style: TextStyle(
                                    color: _accentAmber,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: Padding(
                                padding: EdgeInsets.only(bottom: 6),
                                child: Text(
                                  'S',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Padding(
                                padding: EdgeInsets.only(right: 8),
                                child: Text(
                                  'E',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding: EdgeInsets.only(left: 8),
                                child: Text(
                                  'O',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Indicador fijo superior
                    const Positioned(
                      top: 0,
                      child: Icon(
                        Icons.arrow_drop_down,
                        color: _accentAmber,
                        size: 28,
                      ),
                    ),
                    // Avatar central del Comandante
                    Container(
                      width: 142,
                      height: 142,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _bgDark,
                        border: Border.all(color: _accentAmber, width: 2.5),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/logo.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.person,
                            size: 72,
                            color: _accentAmber,
                          ),
                        ),
                      ),
                    ),
                    // Insignia de Nivel inferior (ej. 15)
                    Positioned(
                      bottom: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _accentAmber,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: _bgDark, width: 2),
                        ),
                        child: const Text(
                          'NV. 15',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Desliza sobre la brújula para probar la orientación',
              style: TextStyle(color: Colors.white38, fontSize: 11),
            ),
            const SizedBox(height: 20),

            // Estadísticas de exploración
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              decoration: BoxDecoration(
                color: _cardDark,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatColumn(Icons.directions_walk, '14.8 km', 'Caminados'),
                  _buildVerticalDivider(),
                  _buildStatColumn(Icons.pets, '4 / 5', 'Descubiertos'),
                  _buildVerticalDivider(),
                  _buildStatColumn(Icons.radar, '3.2 km', 'Rastreo GPS'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Monedas Tácticas
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _cardDark,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _accentAmber.withOpacity(0.45)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: _accentAmber,
                    ),
                    child: const Center(
                      child: Text(
                        'W',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '2,500',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'WarCoins disponibles',
                        style: TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Insignias / Medallas
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'INSIGNIAS DE CAMPO',
                style: TextStyle(
                  color: _accentAmber,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildBadgeItem(Icons.eco, 'Protector', true),
                _buildBadgeItem(Icons.explore, 'Explorador', true),
                _buildBadgeItem(Icons.shield, 'Comandante', false),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: _accentAmber, size: 24),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(height: 38, width: 1, color: Colors.white12);
  }

  Widget _buildBadgeItem(IconData icon, String title, bool unlocked) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: _cardDark,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: unlocked ? _accentAmber : Colors.white12,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: unlocked ? _accentAmber : Colors.white24,
              size: 30,
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                color: unlocked ? Colors.white : Colors.white38,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}