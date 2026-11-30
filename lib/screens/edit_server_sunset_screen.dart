import 'package:flutter/material.dart';
import '../services/api_service.dart';

class EditServerSunsetScreen extends StatefulWidget {
  final Map<String, dynamic> sunset;

  const EditServerSunsetScreen({super.key, required this.sunset});

  @override
  State<EditServerSunsetScreen> createState() =>
      _EditServerSunsetScreenState();
}

class _EditServerSunsetScreenState extends State<EditServerSunsetScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _api = ApiService();
  late final TextEditingController _titleController;
  late final TextEditingController _placeController;
  late final TextEditingController _descriptionController;
  late bool _favorite;
  late int _rating;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.sunset['title']?.toString() ?? '',
    );
    _placeController = TextEditingController(
      text: widget.sunset['place']?.toString() ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.sunset['description']?.toString() ?? '',
    );
    _favorite = widget.sunset['favorite'] == true;
    _rating = (widget.sunset['rating'] as num?)?.toInt() ?? 0;
  }

  Future<void> _saveChanges() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final date = widget.sunset['date']?.toString() ?? '';
    final id = (widget.sunset['id'] as num).toInt();

    final updated = <String, dynamic>{
      'title': _titleController.text.trim(),
      'place': _placeController.text.trim(),
      'description': _descriptionController.text.trim(),
      'date': date,
      'latitude': widget.sunset['latitude'],
      'longitude': widget.sunset['longitude'],
      'favorite': _favorite,
      'rating': _rating == 0 ? null : _rating,
    };

    try {
      await _api.updateSunset(id, updated);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudieron guardar los cambios en el servidor.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _placeController.dispose();
    _descriptionController.dispose();
    _api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar recuerdo del servidor')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Actualiza tu atardecer',
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'La fecha y las coordenadas GPS se conservarán.',
                  style: TextStyle(color: Colors.white60),
                ),
                const SizedBox(height: 25),
                TextFormField(
                  controller: _titleController,
                  maxLength: 150,
                  decoration: const InputDecoration(
                    labelText: 'Título del atardecer',
                    prefixIcon: Icon(Icons.wb_sunny_outlined),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Ingresa un título'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _placeController,
                  maxLength: 150,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del lugar',
                    prefixIcon: Icon(Icons.place_outlined),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Ingresa el lugar'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Mi recuerdo',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Calificación del atardecer',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final value = index + 1;
                    return IconButton(
                      onPressed: _saving
                          ? null
                          : () => setState(() {
                        _rating = _rating == value ? 0 : value;
                      }),
                      icon: Icon(
                        value <= _rating ? Icons.star : Icons.star_border,
                        color: const Color(0xFFFFA45B),
                        size: 34,
                      ),
                      tooltip: '$value estrellas',
                    );
                  }),
                ),
                Center(
                  child: Text(
                    _rating == 0 ? 'Sin calificación' : '$_rating de 5 estrellas',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
                const SizedBox(height: 22),
                SwitchListTile(
                  value: _favorite,
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _favorite = value),
                  activeThumbColor: const Color(0xFFFFA45B),
                  title: const Text('Marcar como favorito'),
                  secondary: const Icon(
                    Icons.favorite_border,
                    color: Color(0xFFFFA45B),
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saving ? null : _saveChanges,
                    icon: _saving
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Icon(Icons.save_outlined),
                    label: Text(_saving ? 'Guardando...' : 'Guardar cambios'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFA45B),
                      foregroundColor: const Color(0xFF101827),
                      padding: const EdgeInsets.all(17),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Los cambios se guardarán en PostgreSQL. Los recuerdos del iPhone no se modificarán.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white60),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
