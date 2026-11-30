import 'package:flutter/material.dart';
import '../models/sunset.dart';
import '../services/database_service.dart';
import '../widgets/location_date_fields.dart';

class EditSunsetScreen extends StatefulWidget {
  final Sunset sunset;

  const EditSunsetScreen({super.key, required this.sunset});

  @override
  State<EditSunsetScreen> createState() => _EditSunsetScreenState();
}

class _EditSunsetScreenState extends State<EditSunsetScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _placeController;
  late final TextEditingController _descriptionController;
  late bool _favorite;
  late int _rating;
  bool _saving = false;
  final _locationKey = GlobalKey<LocationDateFieldsState>();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.sunset.title);
    _placeController = TextEditingController(text: widget.sunset.place);
    _descriptionController = TextEditingController(
      text: widget.sunset.description,
    );
    _favorite = widget.sunset.favorite;
    _rating = widget.sunset.rating ?? 0;
  }

  Future<void> _saveChanges() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    final location = _locationKey.currentState?.coordinates;
    if (location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Captura el GPS o ingresa coordenadas válidas.')),
      );
      return;
    }

    setState(() => _saving = true);

    final updated = Sunset(
      id: widget.sunset.id,
      title: _titleController.text.trim(),
      place: _placeController.text.trim(),
      description: _descriptionController.text.trim(),
      imagePath: widget.sunset.imagePath,
      date: _locationKey.currentState!.selectedDate.toIso8601String(),
      latitude: location.latitude,
      longitude: location.longitude,
      favorite: _favorite,
      rating: _rating == 0 ? null : _rating,
    );

    try {
      await DatabaseService.instance.updateSunset(updated);
      if (!mounted) return;
      Navigator.pop(context, updated);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudieron guardar los cambios.')),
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar recuerdo')),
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
                  'Puedes corregir la fecha y la ubicación. La fotografía se conservará.',
                  style: TextStyle(color: Colors.white60),
                ),
                const SizedBox(height: 25),
                TextFormField(
                  controller: _titleController,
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
                LocationDateFields(
                  key: _locationKey,
                  initialDate: DateTime.tryParse(widget.sunset.date) ?? DateTime.now(),
                  initialLatitude: widget.sunset.latitude,
                  initialLongitude: widget.sunset.longitude,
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
                  'Los cambios se guardarán en este iPhone. No se actualizarán en PostgreSQL.',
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
