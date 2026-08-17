import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../widgets/glass_card.dart';

class AdminSubjectsScreen extends StatefulWidget {
  const AdminSubjectsScreen({super.key});

  @override
  State<AdminSubjectsScreen> createState() => _AdminSubjectsScreenState();
}

class _AdminSubjectsScreenState extends State<AdminSubjectsScreen> {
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
                'Matières Académiques',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddSubjectDialog(context),
                icon: const Icon(Icons.add_card_outlined),
                label: const Text('Créer'),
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
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: dataProvider.subjects.length,
                    itemBuilder: (context, index) {
                      final sub = dataProvider.subjects[index];
                      final teacherName = sub.teacherName ?? 'Non assigné';

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: GlassCard(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      sub.name,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                    ),
                                    if (sub.description != null && sub.description!.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        sub.description!,
                                        style: const TextStyle(fontSize: 13, color: Colors.black54),
                                      ),
                                    ],
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.blueAccent.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            '${sub.credits} Crédits',
                                            style: const TextStyle(fontSize: 11, color: Colors.blueAccent, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Prof : $teacherName',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: sub.teacherName != null ? Colors.green[800] : Colors.orange[800],
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined, size: 20, color: Colors.blueAccent),
                                    onPressed: () => _showEditSubjectDialog(context, sub.id, sub.name, sub.credits, sub.description, sub.teacherId),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                                    onPressed: () => _confirmDeleteSubject(context, sub.id, sub.name),
                                  ),
                                ],
                              )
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

  void _showAddSubjectDialog(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context, listen: false);
    final nameController = TextEditingController();
    final creditsController = TextEditingController(text: '4');
    final descController = TextEditingController();
    int? selectedTeacherId; // Null signifie 'Non assigné'

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: const Text('Créer une Matière'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nom de la matière
                const Text('Nom de la matière', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Ex: Algorithmique'),
                ),
                const SizedBox(height: 12),
                // Crédits
                const Text('Nombre de Crédits', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: creditsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Ex: 4'),
                ),
                const SizedBox(height: 12),
                // Description
                const Text('Description (optionnelle)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Syllabus, chapitres...'),
                ),
                const SizedBox(height: 12),
                // Enseignant assigné
                const Text('Enseignant Assigné', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                DropdownButtonFormField<int?>(
                  value: selectedTeacherId,
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Laisser non assigné'),
                    ),
                    ...dataProvider.teachers.map((t) => DropdownMenuItem<int?>(
                          value: t['id'] as int,
                          child: Text('${t['firstName']} ${t['lastName']}'),
                        )),
                  ],
                  onChanged: (val) {
                    setModalState(() {
                      selectedTeacherId = val;
                    });
                  },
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
                final String name = nameController.text.trim();
                final int? credits = int.tryParse(creditsController.text);

                if (name.isEmpty || credits == null || credits <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Veuillez saisir un nom et un nombre de crédits valides.')),
                  );
                  return;
                }

                final success = await dataProvider.createSubject(
                  name: name,
                  credits: credits,
                  description: descController.text.trim(),
                  teacherId: selectedTeacherId,
                );

                if (success && mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Matière créée avec succès !')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Erreur lors de la création de la matière.')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6A11CB), foregroundColor: Colors.white),
              child: const Text('Créer'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditSubjectDialog(BuildContext context, int subjectId, String currentName, int currentCredits, String? currentDesc, int? currentTeacherId) {
    final dataProvider = Provider.of<DataProvider>(context, listen: false);
    final nameController = TextEditingController(text: currentName);
    final creditsController = TextEditingController(text: currentCredits.toString());
    final descController = TextEditingController(text: currentDesc ?? '');
    int? selectedTeacherId = currentTeacherId;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: const Text('Modifier la Matière'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nom de la matière
                const Text('Nom de la matière', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                // Crédits
                const Text('Nombre de Crédits', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: creditsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                // Description
                const Text('Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                // Enseignant assigné
                const Text('Enseignant Assigné', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                DropdownButtonFormField<int?>(
                  value: selectedTeacherId,
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Désassigner l\'enseignant'),
                    ),
                    ...dataProvider.teachers.map((t) => DropdownMenuItem<int?>(
                          value: t['id'] as int,
                          child: Text('${t['firstName']} ${t['lastName']}'),
                        )),
                  ],
                  onChanged: (val) {
                    setModalState(() {
                      selectedTeacherId = val;
                    });
                  },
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
                final String name = nameController.text.trim();
                final int? credits = int.tryParse(creditsController.text);

                if (name.isEmpty || credits == null || credits <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Veuillez saisir des informations valides.')),
                  );
                  return;
                }

                final success = await dataProvider.updateSubject(
                  subjectId,
                  name: name,
                  credits: credits,
                  description: descController.text.trim(),
                  teacherId: selectedTeacherId,
                );

                if (success && mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Matière mise à jour avec succès !')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Erreur lors de la modification de la matière.')),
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

  void _confirmDeleteSubject(BuildContext context, int id, String name) {
    final dataProvider = Provider.of<DataProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer la matière ?'),
        content: Text('Voulez-vous vraiment supprimer définitivement la matière "$name" ? Toutes les notes associées à cette matière seront également supprimées.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await dataProvider.deleteSubject(id);
              if (success && mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('La matière "$name" a été supprimée.')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Erreur lors de la suppression de la matière.')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red[800], foregroundColor: Colors.white),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}
