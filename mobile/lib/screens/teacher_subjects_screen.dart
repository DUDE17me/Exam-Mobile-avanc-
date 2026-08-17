import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../widgets/glass_card.dart';

class TeacherSubjectsScreen extends StatefulWidget {
  const TeacherSubjectsScreen({super.key});

  @override
  State<TeacherSubjectsScreen> createState() => _TeacherSubjectsScreenState();
}

class _TeacherSubjectsScreenState extends State<TeacherSubjectsScreen> {
  @override
  Widget build(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context);

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Saisie des Notes',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddGradeDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Nouvelle Note'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6A11CB),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: dataProvider.subjects.isEmpty
                ? const Center(child: Text('Aucune matière ne vous est attribuée.'))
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
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.blueAccent.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${subject.credits} Crédits',
                                      style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Moyenne Générale : ${subjectGrades.isEmpty ? "-" : avg.toStringAsFixed(2)}',
                                style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 12),
                              const Divider(),
                              const SizedBox(height: 4),
                              if (subjectGrades.isEmpty)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8.0),
                                  child: Text('Aucune note saisie pour cette matière.', style: TextStyle(color: Colors.black54, fontSize: 13)),
                                )
                              else
                                ...subjectGrades.map((grade) => Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '${grade.student?['firstName'] ?? "Étudiant"} ${grade.student?['lastName'] ?? ""}',
                                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                                ),
                                                Text(
                                                  'Type: ${grade.type}',
                                                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              Text(
                                                '${grade.value}',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                  color: grade.value >= 10 ? Colors.green[700] : Colors.red[700],
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              IconButton(
                                                icon: Icon(Icons.edit_outlined, size: 20, color: grade.isValidated ? Colors.grey : const Color(0xFF6A11CB)),
                                                onPressed: grade.isValidated
                                                    ? null
                                                    : () => _showEditGradeDialog(context, grade.id, grade.value, grade.type),
                                                tooltip: grade.isValidated ? 'Note validée (non modifiable)' : 'Modifier',
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    )).toList(),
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

  void _showAddGradeDialog(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context, listen: false);
    if (dataProvider.students.isEmpty || dataProvider.subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Données insuffisantes pour saisir une note.')),
      );
      return;
    }

    int? selectedStudentId = dataProvider.students.first['id'];
    int? selectedSubjectId = dataProvider.subjects.first.id;
    final valueController = TextEditingController();
    String selectedType = 'CC';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: const Text('Saisir une Note'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Sélection de l'Étudiant
                const Text('Étudiant', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                DropdownButtonFormField<int>(
                  value: selectedStudentId,
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                  items: dataProvider.students
                      .map((stu) => DropdownMenuItem<int>(
                            value: stu['id'] as int,
                            child: Text('${stu['firstName']} ${stu['lastName']}'),
                          ))
                      .toList(),
                  onChanged: (val) {
                    setModalState(() {
                      selectedStudentId = val;
                    });
                  },
                ),
                const SizedBox(height: 16),
                // Sélection de la Matière
                const Text('Matière', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                DropdownButtonFormField<int>(
                  value: selectedSubjectId,
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                  items: dataProvider.subjects
                      .map((sub) => DropdownMenuItem<int>(
                            value: sub.id,
                            child: Text(sub.name),
                          ))
                      .toList(),
                  onChanged: (val) {
                    setModalState(() {
                      selectedSubjectId = val;
                    });
                  },
                ),
                const SizedBox(height: 16),
                // Type d'Évaluation
                const Text('Type d\'Évaluation', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                  items: ['CC', 'Examen', 'TP', 'Projet', 'Devoir', 'Rattrapage']
                      .map((t) => DropdownMenuItem<String>(
                            value: t,
                            child: Text(t),
                          ))
                      .toList(),
                  onChanged: (val) {
                    setModalState(() {
                      selectedType = val!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                // Valeur de la Note
                const Text('Note (0 - 20)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: valueController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Ex: 15.5',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                final double? val = double.tryParse(valueController.text);
                if (val == null || val < 0 || val > 20) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Veuillez saisir une note valide entre 0 et 20.')),
                  );
                  return;
                }

                final success = await dataProvider.createGrade(
                  value: val,
                  type: selectedType,
                  studentId: selectedStudentId!,
                  subjectId: selectedSubjectId!,
                );

                if (success && mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Note saisie avec succès ! En attente de validation par l\'administration.')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Erreur lors de la saisie de la note.')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6A11CB), foregroundColor: Colors.white),
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditGradeDialog(BuildContext context, int gradeId, double currentValue, String currentType) {
    final dataProvider = Provider.of<DataProvider>(context, listen: false);
    final valueController = TextEditingController(text: currentValue.toString());
    String selectedType = currentType;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: const Text('Modifier la Note'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Type d\'Évaluation', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: selectedType,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: ['CC', 'Examen', 'TP', 'Projet', 'Devoir', 'Rattrapage']
                    .map((t) => DropdownMenuItem<String>(
                          value: t,
                          child: Text(t),
                        ))
                    .toList(),
                onChanged: (val) {
                  setModalState(() {
                    selectedType = val!;
                  });
                },
              ),
              const SizedBox(height: 16),
              const Text('Note (0 - 20)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: valueController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                final double? val = double.tryParse(valueController.text);
                if (val == null || val < 0 || val > 20) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Veuillez saisir une note valide entre 0 et 20.')),
                  );
                  return;
                }

                final success = await dataProvider.updateGrade(
                  gradeId,
                  value: val,
                  type: selectedType,
                );

                if (success && mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Note modifiée avec succès.')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Erreur lors de la modification de la note.')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6A11CB), foregroundColor: Colors.white),
              child: const Text('Modifier'),
            ),
          ],
        ),
      ),
    );
  }
}
