
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ServerSunsetsScreen extends StatefulWidget {
  const ServerSunsetsScreen({super.key});

  @override
  State<ServerSunsetsScreen> createState() =>
      _ServerSunsetsScreenState();
}

class _ServerSunsetsScreenState extends State<ServerSunsetsScreen> {
  final ApiService _api = ApiService();
  late Future<List<Map<String, dynamic>>> _sunsets;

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
            onPressed: _refresh,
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
              child: CircularProgressIndicator(
                color: Color(0xFFFFA45B),
              ),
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
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                      ),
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
              final description =
                  sunset['description']?.toString() ?? '';
              final date = sunset['date']?.toString() ?? '';
              final rating = sunset['rating'];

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
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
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
                        style: const TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                      if (description.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          description,
                          style: const TextStyle(
                            color: Colors.white,
                          ),
                        ),
                      ],
                      if (rating != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Calificación: $rating/5',
                          style: const TextStyle(
                            color: Color(0xFFFFA45B),
                          ),
                        ),
                      ],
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
