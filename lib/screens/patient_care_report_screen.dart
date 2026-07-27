import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PatientCareReportScreen extends StatefulWidget {
  final String requestId;
  final Map<String, dynamic> initialData;

  const PatientCareReportScreen({
    super.key,
    required this.requestId,
    required this.initialData,
  });

  @override
  State<PatientCareReportScreen> createState() => _PatientCareReportScreenState();
}

class _PatientCareReportScreenState extends State<PatientCareReportScreen> {
  final _formKey = GlobalKey<FormState>();

  // Section 1 Controllers
  final _nameCtrl = TextEditingController();
  final _nicCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  String? _gender;
  final _contactCtrl = TextEditingController();
  String? _bloodGroup;
  final _addressCtrl = TextEditingController();
  final _guardianNameCtrl = TextEditingController();
  final _guardianRelCtrl = TextEditingController();
  final _guardianContactCtrl = TextEditingController();

  // Section 2 Controllers
  String? _emergencyType;
  final _complaintCtrl = TextEditingController();
  final _symptomsCtrl = TextEditingController();
  String? _consciousLevel;
  double _painLevel = 0;

  // Section 3 Controllers
  final Map<String, bool> _airway = {'Clear': false, 'Obstructed': false, 'Swelling': false, 'Secretions': false, 'Blood': false};
  bool _airwayManaged = false;
  final _airwayMethodCtrl = TextEditingController();

  final Map<String, bool> _breathing = {'Normal': false, 'Shallow': false, 'Gasping': false, 'Absent': false};
  final _respiratoryRateCtrl = TextEditingController();
  final _spO2Ctrl = TextEditingController();
  bool _breathingAssisted = false;
  final _breathingMethodCtrl = TextEditingController();

  final Map<String, bool> _circulation = {'Normal': false, 'Pale': false, 'Cyanotic': false, 'Bleeding': false};
  final _pulseCtrl = TextEditingController();
  final _bpCtrl = TextEditingController();
  String? _capillaryRefill;
  bool _bleedingControlled = false;

  final Map<String, bool> _disability = {'Alert': false, 'Voice': false, 'Pain': false, 'Unresponsive': false};
  final _gcsECtrl = TextEditingController();
  final _gcsVCtrl = TextEditingController();
  final _gcsMCtrl = TextEditingController();
  String? _pupilsLeft;
  String? _pupilsRight;

  final Map<String, bool> _exposure = {'Burns': false, 'Fracture': false, 'Bleeding': false, 'Rash': false, 'Swelling': false, 'Other': false};
  final _tempCtrl = TextEditingController();

  // Section 4
  final List<Map<String, String>> _vitalsTimeline = [];

  // Section 5 Controllers
  final _sampleSCtrl = TextEditingController();
  final _sampleACtrl = TextEditingController();
  final _sampleMCtrl = TextEditingController();
  final _samplePCtrl = TextEditingController();
  final _sampleLCtrl = TextEditingController();
  final _sampleECtrl = TextEditingController();
  final Map<String, bool> _knownConditions = {'Diabetes': false, 'Hypertension': false, 'Asthma': false, 'Cardiac Disease': false, 'Stroke': false, 'Seizures': false, 'Pregnancy': false, 'Other': false};

  // Section 7 Controllers
  final Map<String, bool> _treatmentAirway = {'Oxygen': false, 'Suction': false, 'Nebulizer': false, 'Intubation': false, 'Other': false};
  final _o2FlowCtrl = TextEditingController();
  final Map<String, bool> _treatmentCardio = {'ECG Monitoring': false, 'CPR': false, 'Defibrillation': false, 'IV Line Inserted': false, 'Fluids Given': false, 'Other': false};
  final Map<String, bool> _treatmentImmobi = {'Cervical Collar': false, 'Splint': false, 'Spine Board': false, 'Stretcher': false, 'Other': false};
  final _medicationCtrl = TextEditingController();
  final _medDoseCtrl = TextEditingController();
  final _medRouteCtrl = TextEditingController();
  final _medTimeCtrl = TextEditingController();

  // Section 9 & 10 Controllers
  String? _transportType;
  final _departureTimeCtrl = TextEditingController();
  final _arrivalTimeCtrl = TextEditingController();
  final _distanceCoveredCtrl = TextEditingController();
  final _hospitalNameCtrl = TextEditingController();
  final _doctorNameCtrl = TextEditingController();
  final _handoverTimeCtrl = TextEditingController();
  String? _patientConditionArrival;
  final _handoverNotesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Pre-fill some data if available
    _nameCtrl.text = widget.initialData['patientName'] ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _nicCtrl.dispose();
    _ageCtrl.dispose();
    _contactCtrl.dispose();
    _addressCtrl.dispose();
    _guardianNameCtrl.dispose();
    _guardianRelCtrl.dispose();
    _guardianContactCtrl.dispose();
    _complaintCtrl.dispose();
    _symptomsCtrl.dispose();
    _airwayMethodCtrl.dispose();
    _respiratoryRateCtrl.dispose();
    _spO2Ctrl.dispose();
    _breathingMethodCtrl.dispose();
    _pulseCtrl.dispose();
    _bpCtrl.dispose();
    _gcsECtrl.dispose();
    _gcsVCtrl.dispose();
    _gcsMCtrl.dispose();
    _tempCtrl.dispose();
    _sampleSCtrl.dispose();
    _sampleACtrl.dispose();
    _sampleMCtrl.dispose();
    _samplePCtrl.dispose();
    _sampleLCtrl.dispose();
    _sampleECtrl.dispose();
    _o2FlowCtrl.dispose();
    _medicationCtrl.dispose();
    _medDoseCtrl.dispose();
    _medRouteCtrl.dispose();
    _medTimeCtrl.dispose();
    _departureTimeCtrl.dispose();
    _arrivalTimeCtrl.dispose();
    _distanceCoveredCtrl.dispose();
    _hospitalNameCtrl.dispose();
    _doctorNameCtrl.dispose();
    _handoverTimeCtrl.dispose();
    _handoverNotesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Care Report'),
        backgroundColor: const Color(0xFF2D3A8C),
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionHeader('1. PATIENT INFORMATION', Icons.person),
              Card(
                color: cardColor,
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(labelText: 'Full Name'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _nicCtrl,
                              decoration: const InputDecoration(labelText: 'NIC / Passport No.'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _ageCtrl,
                              decoration: const InputDecoration(labelText: 'Age'),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              decoration: const InputDecoration(labelText: 'Gender'),
                              value: _gender,
                              items: ['Male', 'Female'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: (v) => setState(() => _gender = v),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              decoration: const InputDecoration(labelText: 'Blood Group'),
                              value: _bloodGroup,
                              items: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: (v) => setState(() => _bloodGroup = v),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _contactCtrl,
                        decoration: const InputDecoration(labelText: 'Contact No.'),
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _addressCtrl,
                        decoration: const InputDecoration(labelText: 'Address'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _guardianNameCtrl,
                              decoration: const InputDecoration(labelText: 'Guardian / Next of Kin'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _guardianRelCtrl,
                              decoration: const InputDecoration(labelText: 'Relationship'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _guardianContactCtrl,
                        decoration: const InputDecoration(labelText: 'Guardian Contact No.'),
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 16),
                      // ID Scan Placeholders
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.camera_alt),
                              label: const Text('ID Front'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.camera_alt),
                              label: const Text('ID Back'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              _buildSectionHeader('2. EMERGENCY DETAILS', Icons.warning_rounded),
              Card(
                color: cardColor,
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(labelText: 'Emergency Type'),
                        value: _emergencyType,
                        items: ['Medical', 'Trauma', 'Obstetric', 'Pediatric'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (v) => setState(() => _emergencyType = v),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _complaintCtrl,
                        decoration: const InputDecoration(labelText: 'Chief Complaint / Description'),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _symptomsCtrl,
                        decoration: const InputDecoration(labelText: 'Symptoms'),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(labelText: 'Conscious Level'),
                        value: _consciousLevel,
                        items: ['Conscious', 'Unconscious', 'Responds to Pain'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (v) => setState(() => _consciousLevel = v),
                      ),
                      const SizedBox(height: 20),
                      const Text('Pain Level (0 - 10)', style: TextStyle(fontWeight: FontWeight.w600)),
                      Slider(
                        value: _painLevel,
                        min: 0,
                        max: 10,
                        divisions: 10,
                        label: _painLevel.round().toString(),
                        activeColor: _painLevel > 6 ? Colors.red : (_painLevel > 3 ? Colors.orange : Colors.green),
                        onChanged: (v) => setState(() => _painLevel = v),
                      ),
                      // AI Box Placeholder
                      Container(
                        margin: const EdgeInsets.only(top: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.05),
                          border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.psychology, color: Colors.red, size: 32),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text('AI Severity Classification', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                                  Text('Analyzing based on inputs...', style: TextStyle(fontSize: 12)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              _buildSectionHeader('3. PRIMARY SURVEY (ABCDE)', Icons.accessibility_new_rounded),
              Card(
                color: cardColor,
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('A - Airway', style: TextStyle(fontWeight: FontWeight.bold)),
                      Wrap(
                        children: _airway.keys.map((k) => _buildCheckbox(k, _airway[k]!, (v) => setState(() => _airway[k] = v!))).toList(),
                      ),
                      SwitchListTile(
                        title: const Text('Airway Managed?'),
                        value: _airwayManaged,
                        onChanged: (v) => setState(() => _airwayManaged = v),
                      ),
                      if (_airwayManaged)
                        TextFormField(controller: _airwayMethodCtrl, decoration: const InputDecoration(labelText: 'Method')),
                      
                      const Divider(height: 32),
                      
                      const Text('B - Breathing', style: TextStyle(fontWeight: FontWeight.bold)),
                      Wrap(
                        children: _breathing.keys.map((k) => _buildCheckbox(k, _breathing[k]!, (v) => setState(() => _breathing[k] = v!))).toList(),
                      ),
                      Row(
                        children: [
                          Expanded(child: TextFormField(controller: _respiratoryRateCtrl, decoration: const InputDecoration(labelText: 'Resp. Rate (/min)'))),
                          const SizedBox(width: 12),
                          Expanded(child: TextFormField(controller: _spO2Ctrl, decoration: const InputDecoration(labelText: 'SpO2 (%)'))),
                        ],
                      ),
                      SwitchListTile(
                        title: const Text('Breathing Assisted?'),
                        value: _breathingAssisted,
                        onChanged: (v) => setState(() => _breathingAssisted = v),
                      ),
                      if (_breathingAssisted)
                        TextFormField(controller: _breathingMethodCtrl, decoration: const InputDecoration(labelText: 'Method')),

                      const Divider(height: 32),
                      
                      const Text('C - Circulation', style: TextStyle(fontWeight: FontWeight.bold)),
                      Wrap(
                        children: _circulation.keys.map((k) => _buildCheckbox(k, _circulation[k]!, (v) => setState(() => _circulation[k] = v!))).toList(),
                      ),
                      Row(
                        children: [
                          Expanded(child: TextFormField(controller: _pulseCtrl, decoration: const InputDecoration(labelText: 'Pulse (/min)'))),
                          const SizedBox(width: 12),
                          Expanded(child: TextFormField(controller: _bpCtrl, decoration: const InputDecoration(labelText: 'BP (mmHg)'))),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(labelText: 'Capillary Refill'),
                        value: _capillaryRefill,
                        items: ['< 2 sec', '> 2 sec'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (v) => setState(() => _capillaryRefill = v),
                      ),
                      SwitchListTile(
                        title: const Text('Bleeding Controlled?'),
                        value: _bleedingControlled,
                        onChanged: (v) => setState(() => _bleedingControlled = v),
                      ),
                      
                      const Divider(height: 32),
                      
                      const Text('D - Disability', style: TextStyle(fontWeight: FontWeight.bold)),
                      Wrap(
                        children: _disability.keys.map((k) => _buildCheckbox(k, _disability[k]!, (v) => setState(() => _disability[k] = v!))).toList(),
                      ),
                      const SizedBox(height: 8),
                      const Text('GCS Score:', style: TextStyle(fontWeight: FontWeight.w600)),
                      Row(
                        children: [
                          Expanded(child: TextFormField(controller: _gcsECtrl, decoration: const InputDecoration(labelText: 'E (1-4)'), keyboardType: TextInputType.number)),
                          const SizedBox(width: 8),
                          Expanded(child: TextFormField(controller: _gcsVCtrl, decoration: const InputDecoration(labelText: 'V (1-5)'), keyboardType: TextInputType.number)),
                          const SizedBox(width: 8),
                          Expanded(child: TextFormField(controller: _gcsMCtrl, decoration: const InputDecoration(labelText: 'M (1-6)'), keyboardType: TextInputType.number)),
                        ],
                      ),
                      
                      const Divider(height: 32),
                      
                      const Text('E - Exposure', style: TextStyle(fontWeight: FontWeight.bold)),
                      Wrap(
                        children: _exposure.keys.map((k) => _buildCheckbox(k, _exposure[k]!, (v) => setState(() => _exposure[k] = v!))).toList(),
                      ),
                      TextFormField(controller: _tempCtrl, decoration: const InputDecoration(labelText: 'Temperature (°C)')),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              _buildSectionHeader('4. VITAL SIGNS TIMELINE', Icons.timeline),
              Card(
                color: cardColor,
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Mock timeline entries
                      if (_vitalsTimeline.isEmpty)
                        const Text('No vital signs recorded yet.', style: TextStyle(color: Colors.grey)),
                      ..._vitalsTimeline.map((v) => ListTile(
                        leading: const Icon(Icons.favorite, color: Colors.red),
                        title: Text('Time: ${v['time']}'),
                        subtitle: Text('Pulse: ${v['pulse']} | BP: ${v['bp']} | SpO2: ${v['spo2']}'),
                      )),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          // Simple mock add
                          setState(() {
                            _vitalsTimeline.add({
                              'time': '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                              'pulse': _pulseCtrl.text.isNotEmpty ? _pulseCtrl.text : 'N/A',
                              'bp': _bpCtrl.text.isNotEmpty ? _bpCtrl.text : 'N/A',
                              'spo2': _spO2Ctrl.text.isNotEmpty ? _spO2Ctrl.text : 'N/A',
                            });
                          });
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Log Current Vitals'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              _buildSectionHeader('5. MEDICAL HISTORY (SAMPLE)', Icons.history_edu),
              Card(
                color: cardColor,
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          children: [
                            TextFormField(controller: _sampleSCtrl, decoration: const InputDecoration(labelText: 'S - Signs & Symptoms')),
                            TextFormField(controller: _sampleACtrl, decoration: const InputDecoration(labelText: 'A - Allergies')),
                            TextFormField(controller: _sampleMCtrl, decoration: const InputDecoration(labelText: 'M - Medications')),
                            TextFormField(controller: _samplePCtrl, decoration: const InputDecoration(labelText: 'P - Past Medical History')),
                            TextFormField(controller: _sampleLCtrl, decoration: const InputDecoration(labelText: 'L - Last Meal')),
                            TextFormField(controller: _sampleECtrl, decoration: const InputDecoration(labelText: 'E - Events Leading to Illness/Injury')),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 1,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Known Conditions', style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            ..._knownConditions.keys.map((k) => _buildCheckbox(k, _knownConditions[k]!, (v) => setState(() => _knownConditions[k] = v!))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              _buildSectionHeader('6. BODY INJURY MAP', Icons.accessibility_new),
              Card(
                color: cardColor,
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(Icons.person_outline, size: 100, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      const Text('Interactive Body Injury Map Placeholder', style: TextStyle(color: Colors.grey)),
                      const Text('(Tap to add markers for burns, fractures, swelling, etc.)', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              _buildSectionHeader('7. TREATMENT GIVEN', Icons.healing),
              Card(
                color: cardColor,
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('AIRWAY MANAGEMENT', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                                ..._treatmentAirway.keys.map((k) => _buildCheckbox(k, _treatmentAirway[k]!, (v) => setState(() => _treatmentAirway[k] = v!))),
                                TextFormField(controller: _o2FlowCtrl, decoration: const InputDecoration(labelText: 'O2 Flow (L/min)')),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('CARDIOVASCULAR', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                                ..._treatmentCardio.keys.map((k) => _buildCheckbox(k, _treatmentCardio[k]!, (v) => setState(() => _treatmentCardio[k] = v!))),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('IMMOBILIZATION', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                                ..._treatmentImmobi.keys.map((k) => _buildCheckbox(k, _treatmentImmobi[k]!, (v) => setState(() => _treatmentImmobi[k] = v!))),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text('MEDICATION GIVEN', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                      Row(
                        children: [
                          Expanded(flex: 2, child: TextFormField(controller: _medicationCtrl, decoration: const InputDecoration(labelText: 'Medication'))),
                          const SizedBox(width: 8),
                          Expanded(child: TextFormField(controller: _medDoseCtrl, decoration: const InputDecoration(labelText: 'Dose'))),
                          const SizedBox(width: 8),
                          Expanded(child: TextFormField(controller: _medRouteCtrl, decoration: const InputDecoration(labelText: 'Route'))),
                          const SizedBox(width: 8),
                          Expanded(child: TextFormField(controller: _medTimeCtrl, decoration: const InputDecoration(labelText: 'Time'))),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              _buildSectionHeader('8. AI HOSPITAL RECOMMENDATION', Icons.local_hospital),
              Card(
                color: cardColor,
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('AI RECOMMENDED HOSPITAL', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                            SizedBox(height: 8),
                            Text('Asiri Surgical Hospital - Galle', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
                            Text('Distance: 3.2 km | ETA: 10 min'),
                            Text('Confidence Score: 4.8 / 5', style: TextStyle(color: Colors.orange)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('REASON FOR RECOMMENDATION', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                            Text('- Cardiac unit available\n- ICU available\n- Shortest distance'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildSectionHeader('9. TRANSPORT DETAILS', Icons.directions_car),
                        Card(
                          color: cardColor,
                          elevation: 2,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                DropdownButtonFormField<String>(
                                  decoration: const InputDecoration(labelText: 'Transport Type'),
                                  value: _transportType,
                                  items: ['ALS', 'BLS'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                  onChanged: (v) => setState(() => _transportType = v),
                                ),
                                TextFormField(controller: _departureTimeCtrl, decoration: const InputDecoration(labelText: 'Departure Time')),
                                TextFormField(controller: _arrivalTimeCtrl, decoration: const InputDecoration(labelText: 'Arrival Time (Ext.)')),
                                TextFormField(controller: _distanceCoveredCtrl, decoration: const InputDecoration(labelText: 'Distance Covered (km)')),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildSectionHeader('10. PATIENT HANDOVER', Icons.handshake),
                        Card(
                          color: cardColor,
                          elevation: 2,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                TextFormField(controller: _hospitalNameCtrl, decoration: const InputDecoration(labelText: 'Hospital Name')),
                                TextFormField(controller: _doctorNameCtrl, decoration: const InputDecoration(labelText: 'Doctor / Nurse Name')),
                                TextFormField(controller: _handoverTimeCtrl, decoration: const InputDecoration(labelText: 'Handover Time')),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<String>(
                                  decoration: const InputDecoration(labelText: 'Condition on Arrival'),
                                  value: _patientConditionArrival,
                                  items: ['Stable', 'Critical', 'Deceased'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                  onChanged: (v) => setState(() => _patientConditionArrival = v),
                                ),
                                TextFormField(controller: _handoverNotesCtrl, decoration: const InputDecoration(labelText: 'Handover Notes'), maxLines: 2),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 32),
              
              ElevatedButton(
                onPressed: () => _submitForm(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                child: const Text('SUBMIT PATIENT CARE REPORT'),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitForm(BuildContext context) async {
    // Add dummy submit to show loading then success
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      Navigator.pop(context); // pop dialog
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report submitted successfully!')),
      );
      Navigator.pop(context); // pop screen back to dashboard
    }
  }

  Widget _buildCheckbox(String label, bool value, ValueChanged<bool?> onChanged) {
    return SizedBox(
      width: 140,
      child: CheckboxListTile(
        title: Text(label, style: const TextStyle(fontSize: 13)),
        value: value,
        onChanged: onChanged,
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
        dense: true,
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF2D3A8C), size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2D3A8C),
            ),
          ),
        ],
      ),
    );
  }
}
