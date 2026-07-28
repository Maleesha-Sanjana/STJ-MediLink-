const fs = require('fs');
const file = 'lib/screens/hospital_selection_screen.dart';
let content = fs.readFileSync(file, 'utf8');

// 1. Add required imports if not present
if (!content.includes("import 'package:cloud_firestore/cloud_firestore.dart';")) {
  content = content.replace("import 'package:flutter_map/flutter_map.dart';", "import 'package:cloud_firestore/cloud_firestore.dart';\nimport 'package:flutter_map/flutter_map.dart';");
}

// 2. Add state variables for recommendation
content = content.replace("bool _loading = false;", "bool _loading = false;\n  Hospital? _recommendedHospital;\n  List<String> _matchedFeatures = [];");

// 3. Update _fetchData to score hospitals based on PCR
const fetchLogic = `
  Future<void> _fetchData() async {
    try {
      final hList = await HospitalService().getHospitals();
      
      // Fetch PCR data
      Map<String, dynamic> pcrData = {};
      try {
        final reqDoc = await FirebaseFirestore.instance.collection('emergency_requests').doc(widget.requestId).get();
        if (reqDoc.exists) {
          final data = reqDoc.data();
          if (data != null && data['patientCareReport'] != null) {
            pcrData = data['patientCareReport'] as Map<String, dynamic>;
          }
        }
      } catch (e) {
        debugPrint('Error fetching PCR: $e');
      }
      
      // Analyze PCR to determine required features
      final String type = (pcrData['emergencyType'] ?? '').toString().toLowerCase();
      final String complaint = (pcrData['chiefComplaint'] ?? '').toString().toLowerCase();
      final String symptoms = (pcrData['symptoms'] ?? '').toString().toLowerCase();
      
      List<String> desiredFeatures = [];
      if (type.contains('trauma') || complaint.contains('accident') || symptoms.contains('fracture') || symptoms.contains('broken')) {
        desiredFeatures.addAll(['Trauma Center', 'X-Ray']);
      }
      if (type.contains('cardiac') || complaint.contains('chest pain') || symptoms.contains('heart')) {
        desiredFeatures.addAll(['Cardiology', 'ICU']);
      }
      if (type.contains('burn')) {
        desiredFeatures.addAll(['Burn Unit', 'ICU']);
      }
      if (type.contains('stroke') || symptoms.contains('paralysis') || symptoms.contains('numbness')) {
        desiredFeatures.addAll(['Neurology', 'ICU']);
      }
      if (type.contains('maternity') || complaint.contains('pregnancy') || symptoms.contains('labor')) {
        desiredFeatures.addAll(['Maternity']);
      }
      
      Hospital? topHospital;
      int topScore = -1;
      
      for (var h in hList) {
        int score = 0;
        for (var f in h.features) {
          if (desiredFeatures.contains(f)) {
            score++;
          }
        }
        if (score > topScore && score > 0) {
          topScore = score;
          topHospital = h;
        }
      }
      
      setState(() {
        _hospitals = hList;
        if (topHospital != null) {
          _recommendedHospital = topHospital;
          _hospitals.remove(topHospital);
          _hospitals.insert(0, topHospital); // move to front
        }
      });
      
      final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _currentLocation = LatLng(pos.latitude, pos.longitude);
        _locationLoaded = true;
      });
      _mapController.move(_currentLocation, 13.0);
      
      if (topHospital != null) {
        _selectHospital(topHospital); // auto select recommended
      }
    } catch (e) {
      debugPrint('Error: $e');
    }
  }
`;

// Replace the entire _fetchData function
content = content.replace(/Future<void> _fetchData\(\) async \{[\s\S]*?void _selectHospital/m, fetchLogic.trim() + "\n\n  void _selectHospital");

// 4. Highlight recommended marker
content = content.replace(
  "color: _selectedHospital?.id == h.id ? Colors.orange : Colors.red,",
  "color: _selectedHospital?.id == h.id ? Colors.orange : (_recommendedHospital?.id == h.id ? Colors.green : Colors.red),"
);

content = content.replace(
  "size: _selectedHospital?.id == h.id ? 40 : 30,",
  "size: _selectedHospital?.id == h.id ? 40 : (_recommendedHospital?.id == h.id ? 38 : 30),"
);

// 5. Update _selectedHospital card to show recommendation badge and matched features
const cardUI = `
                      if (_recommendedHospital?.id == _selectedHospital!.id)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.green.withValues(alpha: 0.5)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.star_rounded, color: Colors.green, size: 16),
                              SizedBox(width: 4),
                              Text('Recommended Match', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
                            ],
                          ),
                        ),
                      Text(
                        _selectedHospital!.name,
`;
content = content.replace("Text(\n                        _selectedHospital!.name,", cardUI);

// 6. Show matched features in card
const featuresUI = `
                      if (_selectedHospital!.features.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          alignment: WrapAlignment.center,
                          children: _selectedHospital!.features.map((f) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.blue.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                            ),
                            child: Text(f, style: TextStyle(fontSize: 10, color: Colors.blue.shade700)),
                          )).toList(),
                        ),
                      ],
                      const SizedBox(height: 8),
`;
content = content.replace("const SizedBox(height: 8),\n                      Text('Distance", featuresUI + "                      Text('Distance");

fs.writeFileSync(file, content);
