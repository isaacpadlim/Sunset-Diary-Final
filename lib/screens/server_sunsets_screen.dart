import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'edit_server_sunset_screen.dart';

class ServerSunsetsScreen extends StatefulWidget {
  const ServerSunsetsScreen({super.key});

  @override
  State<ServerSunsetsScreen> createState() =>
      _ServerSunsetsScreenState();
}

class _ServerSunsetsScreenState extends State<ServerSunsetsScreen> {
  final ApiService _api = ApiService();
  late Future<List<Map<String, dynamic>>> _sunsets;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _loadSunsets();
  }

  void _loadSunsets() {
    _sunsets = _api.getSunsets();
  }

  void _refresh() {
    setState(() {
      _loadSunsets();
    });
  }

  Future<void> _editSunset(Map<String, dynamic> sunset) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EditServerSunsetScreen(sunset: sunset),
      ),
    );

    if (!mounted) return;

    if (updated == true) {
      _refresh();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recuerdo actualizado en PostgreSQL.')),
      );
    }
  }

  Future<void> _deleteSunset(Map<String, dynamic> sunset) async {
    if (_deleting) return;

    final id = (sunset['id'] as num).toInt();
    final title = sunset['title']?.toString() ?? 'este recuerdo';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar recuerdo del servidor'),
        content: Text(
          '¿Deseas eliminar "$title" de PostgreSQL? Esta acción no se puede deshacer. El recuerdo local del iPhone no se eliminará.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    try {
      await _api.deleteSunset(id);
      if (!mounted) return;
      _refresh();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recuerdo eliminado de PostgreSQL.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo eliminar el recuerdo del servidor.')),
      );
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101827),
      appBar: AppBar(
        title: const Text('Recuerdos del servidor'),
        backgroundColor: const Color(0xFF101827),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _deleting ? null : _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _sunsets,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFFFA45B)),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.wifi_off,
                      color: Color(0xFFFFA45B),
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No se pudo conectar con el servidor',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _refresh,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }

          final sunsets = snapshot.data ?? [];
          if (sunsets.isEmpty) {
            return const Center(
              child: Text(
                'Aún no hay recuerdos en PostgreSQL',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sunsets.length,
            itemBuilder: (context, index) {
              final sunset = sunsets[index];
              final title = sunset['title']?.toString() ?? '';
              final place = sunset['place']?.toString() ?? '';
              final description = sunset['description']?.toString() ?? '';
              final date = sunset['date']?.toString() ?? '';
              final rating = sunset['rating'];
              final favorite = sunset['favorite'] == true;

              return Card(
                color: const Color(0xFF202C3E),
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (favorite)
                            const Icon(Icons.favorite, color: Color(0xFFFFA45B)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        place,
                        style: const TextStyle(
                          color: Color(0xFFFFA45B),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        date.replaceFirst('T', ' '),
                        style: const TextStyle(color: Colors.white70),
                      ),
                      if (description.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          description,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                      if (rating != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Calificación: $rating/5',
                          style: const TextStyle(color: Color(0xFFFFA45B)),
                        ),
                      ],
                      const SizedBox(height: 14),
                      const Divider(color: Colors.white24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: _deleting ? null : () => _editSunset(sunset),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Editar'),
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFFFFA45B),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: _deleting ? null : () => _deleteSunset(sunset),
                            icon: const Icon(Icons.delete_outline),
                            tooltip: 'Eliminar del servidor',
                            color: Colors.redAccent,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}