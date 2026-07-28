import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'lib/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final db = FirebaseFirestore.instance;
  final hospitals = await db.collection('hospitals').get();
  
  for (var doc in hospitals.docs) {
    List<String> features = [];
    final name = doc.data()['name'].toString().toLowerCase();
    
    // Assign features based on name
    if (name.contains('kandy')) {
      features = ['X-Ray', 'ICU', 'Trauma Center', 'Cardiology'];
    } else if (name.contains('galle')) {
      features = ['X-Ray', 'Maternity', 'Burn Unit'];
    } else if (name.contains('jaffna')) {
      features = ['ICU', 'Neurology', 'Cardiology'];
    } else {
      features = ['X-Ray', 'Trauma Center'];
    }
    
    await doc.reference.update({'features': features});
    print('Updated ${doc.data()['name']} with $features');
  }
  print('Done seeding features.');
}
