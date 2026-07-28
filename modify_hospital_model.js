const fs = require('fs');
const file = 'lib/models/hospital.dart';
let content = fs.readFileSync(file, 'utf8');

// 1. Add feature field
content = content.replace("final DateTime? createdAt;", "final DateTime? createdAt;\n  final List<String> features;");
content = content.replace("this.createdAt,", "this.createdAt,\n    this.features = const [],");

// 2. Add to fromMap
content = content.replace("createdAt: (data['createdAt'] as Timestamp?)?.toDate(),", "createdAt: (data['createdAt'] as Timestamp?)?.toDate(),\n      features: List<String>.from(data['features'] ?? []),");

// 3. Add to toMap
content = content.replace("'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),", "'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),\n      'features': features,");

fs.writeFileSync(file, content);
console.log("Model updated");
