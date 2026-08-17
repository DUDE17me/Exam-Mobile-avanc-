import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../widgets/glass_card.dart';

class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          const Text(
            'Vos Matières 📚',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: dataProvider.subjects.isEmpty
                ? Center(child: Text('Aucune matière trouvée.', style: TextStyle(color: Colors.white.withOpacity(0.4))))
                : ListView.builder(
                    itemCount: dataProvider.subjects.length,
                    itemBuilder: (context, index) {
                      final subject = dataProvider.subjects[index];
                      final subjectGrades = dataProvider.getGradesForSubject(subject.id);
                      
                      double avg = 0;
                      if (subjectGrades.isNotEmpty) {
                        avg = subjectGrades.map((e) => e.value).reduce((a, b) => a + b) / subjectGrades.length;
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      subject.name,
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.06),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.white.withOpacity(0.1), width: 1.0),
                                    ),
                                    child: Text(
                                      '${subject.credits} ECTS',
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Moyenne :',
                                    style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.5)),
                                  ),
                                  Text(
                                    subjectGrades.isEmpty ? '-' : avg.toStringAsFixed(2), 
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: avg >= 10 ? Colors.greenAccent : (subjectGrades.isEmpty ? Colors.white54 : Colors.redAccent),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              if (subjectGrades.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Divider(color: Colors.white.withOpacity(0.08)),
                                const SizedBox(height: 5),
                                ...subjectGrades.map((grade) => Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        grade.type,
                                        style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13),
                                      ),
                                      Text(
                                        grade.value.toString(),
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13),
                                      ),
                                    ],
                                  ),
                                )).toList(),
                              ]
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
