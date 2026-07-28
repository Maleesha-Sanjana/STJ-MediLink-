const fs = require('fs');
const file = 'lib/screens/dashboards/admin_dashboard.dart';
let content = fs.readFileSync(file, 'utf8');

// 1. Add state variable
content = content.replace("Position? _position;", "Position? _position;\n  final List<String> _availableFeatures = ['X-Ray', 'ICU', 'Trauma Center', 'Cardiology', 'Neurology', 'Burn Unit', 'Maternity'];\n  List<String> _selectedFeatures = [];");

// 2. Add to createHospital
content = content.replace("longitude: _position!.longitude,", "longitude: _position!.longitude,\n          features: _selectedFeatures,");

// 3. Add checkboxes to UI
const checkboxesUI = `
          const SizedBox(height: 16),
          const Text('Hospital Features', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _availableFeatures.map((f) {
              final isSel = _selectedFeatures.contains(f);
              return InkWell(
                onTap: () {
                  setState(() {
                    if (isSel) {
                      _selectedFeatures.remove(f);
                    } else {
                      _selectedFeatures.add(f);
                    }
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSel ? Colors.blue.withValues(alpha: 0.1) : Colors.transparent,
                    border: Border.all(color: isSel ? Colors.blue : Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(f, style: TextStyle(fontSize: 12, color: isSel ? Colors.blue : Colors.grey.shade700)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
`;
content = content.replace("const SizedBox(height: 16),\n          if (_position != null)", checkboxesUI + "          if (_position != null)");

// 4. Update _HospitalCard to display features
content = content.replace("Text(\n                  'Lat: ${hospital.latitude.toStringAsFixed(4)} | Lng: ${hospital.longitude.toStringAsFixed(4)}',", "Text(\n                  'Lat: ${hospital.latitude.toStringAsFixed(4)} | Lng: ${hospital.longitude.toStringAsFixed(4)}',\n                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),\n                ),\n                if (hospital.features.isNotEmpty) const SizedBox(height: 8),\n                if (hospital.features.isNotEmpty) Wrap(\n                  spacing: 4,\n                  runSpacing: 4,\n                  children: hospital.features.map((f) => Container(\n                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),\n                    decoration: BoxDecoration(\n                      color: Colors.green.withValues(alpha: 0.1),\n                      borderRadius: BorderRadius.circular(4),\n                      border: Border.all(color: Colors.green.withValues(alpha: 0.3)),\n                    ),\n                    child: Text(f, style: TextStyle(fontSize: 10, color: Colors.green.shade700)),\n                  )).toList(),\n                ),\n                //");

fs.writeFileSync(file, content);
