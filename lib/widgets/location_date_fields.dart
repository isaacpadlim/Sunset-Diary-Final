import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../services/location_service.dart';

class LocationDateFields extends StatefulWidget {
  final DateTime initialDate;
  final double? initialLatitude;
  final double? initialLongitude;
  final LocationService? locationService;

  const LocationDateFields({
    super.key,
    required this.initialDate,
    this.initialLatitude,
    this.initialLongitude,
    this.locationService,
  });

  @override
  State<LocationDateFields> createState() => LocationDateFieldsState();
}

class LocationDateFieldsState extends State<LocationDateFields> {
  late DateTime selectedDate;
  late LocationService _locationService;
  late final TextEditingController _latitudeController;
  late final TextEditingController _longitudeController;
  late bool _manual;
  SunsetCoordinates? _gpsCoordinates;
  bool _loadingLocation = false;

  SunsetCoordinates? get coordinates {
    if (!_manual) return _gpsCoordinates;

    final latitude = double.tryParse(
      _latitudeController.text.trim().replaceAll(',', '.'),
    );
    final longitude = double.tryParse(
      _longitudeController.text.trim().replaceAll(',', '.'),
    );

    if (latitude == null || longitude == null ||
        !latitude.isFinite || !longitude.isFinite ||
        latitude < -90 || latitude > 90 ||
        longitude < -180 || longitude > 180) {
      return null;
    }

    return SunsetCoordinates(latitude, longitude);
  }

  @override
  void initState() {
    super.initState();
    selectedDate = widget.initialDate;
    _locationService = widget.locationService ?? GpsLocationService();
    _manual = widget.initialLatitude != null &&
        widget.initialLongitude != null;
    _latitudeController = TextEditingController(
      text: widget.initialLatitude?.toString() ?? '',
    );
    _longitudeController = TextEditingController(
      text: widget.initialLongitude?.toString() ?? '',
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked == null || !mounted) return;

    setState(() {
      selectedDate = DateTime(
        picked.year, picked.month, picked.day,
        selectedDate.hour, selectedDate.minute,
      );
    });
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(selectedDate),
    );

    if (picked == null || !mounted) return;

    setState(() {
      selectedDate = DateTime(
        selectedDate.year, selectedDate.month, selectedDate.day,
        picked.hour, picked.minute,
      );
    });
  }

  Future<void> _getLocation() async {
    if (_loadingLocation) return;
    setState(() => _loadingLocation = true);

    try {
      final result = await _locationService.getCurrentLocation();
      if (!mounted) return;
      setState(() => _gpsCoordinates = result);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ubicación actual obtenida.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo obtener el GPS. $error')),
      );
    } finally {
      if (mounted) setState(() => _loadingLocation = false);
    }
  }

  @override
  void dispose() {
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coordinatesToShow = coordinates;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fecha y hora del atardecer',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(DateFormat('dd/MM/yyyy - HH:mm').format(selectedDate)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _selectDate,
                icon: const Icon(Icons.calendar_today_outlined),
                label: const Text('Elegir fecha'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _selectTime,
                icon: const Icon(Icons.access_time),
                label: const Text('Elegir hora'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 25),
        const Text(
          'Ubicación del atardecer',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Mi ubicación actual'),
              selected: !_manual,
              onSelected: (_) => setState(() => _manual = false),
            ),
            ChoiceChip(
              label: const Text('Coordenadas manuales'),
              selected: _manual,
              onSelected: (_) => setState(() => _manual = true),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF222C3C),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 38,
                color: Color(0xFFFFA45B),
              ),
              const SizedBox(height: 12),
              if (_manual) ...[
                const Text(
                  'Escribe las coordenadas del lugar real del recuerdo.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _latitudeController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true, signed: true,
                  ),
                  inputFormatters: [FilteringTextInputFormatter.allow(
                    RegExp(r'[-0-9.,]'),
                  )],
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Latitud (de -90 a 90)',
                    hintText: '21.2833',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _longitudeController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true, signed: true,
                  ),
                  inputFormatters: [FilteringTextInputFormatter.allow(
                    RegExp(r'[-0-9.,]'),
                  )],
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Longitud (de -180 a 180)',
                    hintText: '-89.6667',
                  ),
                ),
                if (coordinatesToShow == null) ...[
                  const SizedBox(height: 10),
                  const Text(
                    'Ingresa una latitud y longitud válidas.',
                    style: TextStyle(color: Color(0xFFFFA45B)),
                  ),
                ],
              ] else ...[
                Text(
                  _gpsCoordinates == null
                      ? 'Presiona el botón para obtener tu ubicación de ahora.'
                      : 'Latitud: ${_gpsCoordinates!.latitude.toStringAsFixed(6)}\n'
                      'Longitud: ${_gpsCoordinates!.longitude.toStringAsFixed(6)}',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _loadingLocation ? null : _getLocation,
                  icon: _loadingLocation
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.my_location),
                  label: Text(
                    _loadingLocation
                        ? 'Obteniendo ubicación'
                        : 'Capturar ubicación actual',
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}