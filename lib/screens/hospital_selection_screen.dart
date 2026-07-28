import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../l10n/app_localizations.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import '../models/hospital.dart';
import '../services/hospital_service.dart';

class HospitalSelectionScreen extends StatefulWidget {
  final String requestId;
  final String ambulanceType;

  const HospitalSelectionScreen({
    super.key,
    required this.requestId,
    required this.ambulanceType,
  });

  @override
  State<HospitalSelectionScreen> createState() => _HospitalSelectionScreenState();
}

class _HospitalSelectionScreenState extends State<HospitalSelectionScreen> {
  final MapController _mapController = MapController();
  LatLng _currentLocation = const LatLng(6.9271, 79.8612); // default
  bool _locationLoaded = false;
  
  List<Hospital> _hospitals = [];
  Hospital? _selectedHospital;
  double? _distanceKm;
  double? _fare;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final h = await HospitalService().getHospitals();
      setState(() => _hospitals = h);
      
      final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _currentLocation = LatLng(pos.latitude, pos.longitude);
        _locationLoaded = true;
      });
      _mapController.move(_currentLocation, 13.0);
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  void _selectHospital(Hospital h) {
    final distance = const Distance();
    final d = distance.as(
      LengthUnit.Meter,
      _currentLocation,
      LatLng(h.latitude, h.longitude),
    );
    final distKm = d / 1000.0;
    
    // Formula calculation
    final basicFare = 5000.0 + (distKm * 200.0);
    double finalFare = basicFare;
    
    // Check type to apply multipliers
    final typeLower = widget.ambulanceType.toLowerCase();
    if (typeLower.contains('advanced')) {
      finalFare = basicFare * 1.5;
    } else if (typeLower.contains('icu')) {
      finalFare = basicFare * 2.0;
    } else if (typeLower.contains('neonatal')) {
      finalFare = basicFare * 1.8;
    }
    
    setState(() {
      _selectedHospital = h;
      _distanceKm = distKm;
      _fare = finalFare;
    });
  }

  Future<void> _confirmAndGo() async {
    if (_selectedHospital == null || _fare == null) return;
    
    setState(() => _loading = true);
    try {
      final fmt = NumberFormat('#,##0');
      final fareStr = 'LKR ${fmt.format(_fare!)}';
      
      await FirebaseFirestore.instance.collection('emergency_requests').doc(widget.requestId).update({
        'status': 'transporting',
        'destinationHospital': _selectedHospital!.name,
        'destinationLat': _selectedHospital!.latitude,
        'destinationLng': _selectedHospital!.longitude,
        'hospitalTripPrice': fareStr,
      });
      
      if (mounted) {
        Navigator.pop(context); // Go back to EMT Dashboard
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.selectDestination),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentLocation,
              initialZoom: 13.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.stj.medilink',
              ),
              MarkerLayer(
                markers: [
                  if (_locationLoaded)
                    Marker(
                      point: _currentLocation,
                      width: 40,
                      height: 40,
                      child: const Icon(Icons.my_location_rounded, color: Colors.blue, size: 30),
                    ),
                  ..._hospitals.map((h) => Marker(
                    point: LatLng(h.latitude, h.longitude),
                    width: 40,
                    height: 40,
                    child: GestureDetector(
                      onTap: () => _selectHospital(h),
                      child: Icon(
                        Icons.local_hospital_rounded,
                        color: _selectedHospital?.id == h.id ? Colors.orange : Colors.red,
                        size: _selectedHospital?.id == h.id ? 40 : 30,
                      ),
                    ),
                  )),
                ],
              ),
            ],
          ),
          
          if (_selectedHospital != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 30,
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _selectedHospital!.name,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text('Distance: ${_distanceKm!.toStringAsFixed(1)} km'),
                      Text(
                        'Estimated Fare: LKR ${NumberFormat('#,##0').format(_fare!)}',
                        style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2D3A8C),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _loading ? null : _confirmAndGo,
                          child: _loading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : Text(AppLocalizations.of(context)!.startTrip),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
