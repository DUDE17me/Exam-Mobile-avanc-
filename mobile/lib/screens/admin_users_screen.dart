import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../widgets/glass_card.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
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
                'Comptes & Utilisateurs',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddUserDialog(context),
                icon: const Icon(Icons.person_add_alt_1),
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
            child: dataProvider.users.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: dataProvider.users.length,
                    itemBuilder: (context, index) {
                      final u = dataProvider.users[index];
                      final role = u['role'] as String;
                      final email = u['email'] as String;
                      
                      // Extraire les infos d'identité selon le rôle
                      String name = 'Administrateur';
                      String details = 'Droits d\'administration globaux';
                      
                      if (role == 'STUDENT' && u['student'] != null) {
                        name = '${u['student']['firstName']} ${u['student']['lastName']}';
                        details = 'Étudiant - ${u['student']['class'] ?? ""} / ${u['student']['level'] ?? ""}';
                      } else if (role == 'TEACHER' && u['teacher'] != null) {
                        name = '${u['teacher']['firstName']} ${u['teacher']['lastName']}';
                        details = 'Enseignant';
                      }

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
                                      name,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                    Text(
                                      email,
                                      style: const TextStyle(fontSize: 13, color: Colors.black54),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      details,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: role == 'ADMIN'
                                            ? Colors.red[800]
                                            : (role == 'TEACHER' ? Colors.green[800] : Colors.blue[800]),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (role != 'ADMIN') ...[
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined, size: 20, color: Colors.blueAccent),
                                      onPressed: () => _showEditUserDialog(context, u),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                                      onPressed: () => _confirmDeleteUser(context, u['id'], name),
                                    ),
                                  ],
                                )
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

  void _showAddUserDialog(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context, listen: false);
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final firstNameController = TextEditingController();
    final lastNameController = TextEditingController();
    final classController = TextEditingController(text: 'Groupe A');
    final levelController = TextEditingController(text: 'Master 1');
    String selectedRole = 'STUDENT';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: const Text('Créer un Utilisateur'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Rôle dropdown
                const Text('Rôle', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                  items: ['STUDENT', 'TEACHER']
                      .map((r) => DropdownMenuItem<String>(
                            value: r,
                            child: Text(r == 'STUDENT' ? 'Étudiant' : 'Enseignant'),
                          ))
                      .toList(),
                  onChanged: (val) {
                    setModalState(() {
                      selectedRole = val!;
                    });
                  },
                ),
                const SizedBox(height: 12),
                // Prénom
                const Text('Prénom', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: firstNameController,
                  decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Ex: René'),
                ),
                const SizedBox(height: 12),
                // Nom
                const Text('Nom de famille', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: lastNameController,
                  decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Ex: Descartes'),
                ),
                const SizedBox(height: 12),
                // Email
                const Text('Email Universitaire', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Ex: rene.descartes@univ.edu'),
                ),
                const SizedBox(height: 12),
                // Mot de passe
                const Text('Mot de passe', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Min. 6 caractères'),
                ),
                const SizedBox(height: 12),
                // Champs spécifiques étudiant
                if (selectedRole == 'STUDENT') ...[
                  const Text('Classe / Groupe', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: classController,
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  const Text('Niveau d\'étude', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: levelController,
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                  ),
                ],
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
                if (emailController.text.isEmpty ||
                    passwordController.text.isEmpty ||
                    firstNameController.text.isEmpty ||
                    lastNameController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Veuillez remplir tous les champs obligatoires.')),
                  );
                  return;
                }

                final success = await dataProvider.createUser(
                  email: emailController.text.trim(),
                  password: passwordController.text,
                  role: selectedRole,
                  firstName: firstNameController.text.trim(),
                  lastName: lastNameController.text.trim(),
                  className: selectedRole == 'STUDENT' ? classController.text.trim() : null,
                  level: selectedRole == 'STUDENT' ? levelController.text.trim() : null,
                );

                if (success && mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Utilisateur créé avec succès !')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Erreur lors de la création de l\'utilisateur. Vérifiez que l\'email n\'existe pas déjà.')),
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

  void _showEditUserDialog(BuildContext context, Map<String, dynamic> user) {
    final dataProvider = Provider.of<DataProvider>(context, listen: false);
    final role = user['role'] as String;
    
    final emailController = TextEditingController(text: user['email']);
    final passwordController = TextEditingController(); // Vide par défaut (ne change pas si vide)
    
    String initialFirst = '';
    String initialLast = '';
    String initialClass = '';
    String initialLevel = '';

    if (role == 'STUDENT' && user['student'] != null) {
      initialFirst = user['student']['firstName'] ?? '';
      initialLast = user['student']['lastName'] ?? '';
      initialClass = user['student']['class'] ?? '';
      initialLevel = user['student']['level'] ?? '';
    } else if (role == 'TEACHER' && user['teacher'] != null) {
      initialFirst = user['teacher']['firstName'] ?? '';
      initialLast = user['teacher']['lastName'] ?? '';
    }

    final firstNameController = TextEditingController(text: initialFirst);
    final lastNameController = TextEditingController(text: initialLast);
    final classController = TextEditingController(text: initialClass);
    final levelController = TextEditingController(text: initialLevel);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Modifier l\'Utilisateur'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Prénom', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: firstNameController,
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              const Text('Nom de famille', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: lastNameController,
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              const Text('Email Universitaire', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              const Text('Nouveau mot de passe (optionnel)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Laisser vide pour ne pas modifier'),
              ),
              if (role == 'STUDENT') ...[
                const SizedBox(height: 12),
                const Text('Classe / Groupe', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: classController,
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                const Text('Niveau d\'étude', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: levelController,
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                ),
              ],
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
              final success = await dataProvider.updateUser(
                user['id'] as int,
                email: emailController.text.trim(),
                password: passwordController.text,
                firstName: firstNameController.text.trim(),
                lastName: lastNameController.text.trim(),
                className: role == 'STUDENT' ? classController.text.trim() : null,
                level: role == 'STUDENT' ? levelController.text.trim() : null,
              );

              if (success && mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Utilisateur mis à jour avec succès !')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Erreur lors de la modification de l\'utilisateur.')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6A11CB), foregroundColor: Colors.white),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteUser(BuildContext context, int userId, String name) {
    final dataProvider = Provider.of<DataProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer l\'utilisateur ?'),
        content: Text('Êtes-vous sûr de vouloir supprimer définitivement le compte de $name ? Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await dataProvider.deleteUser(userId);
              if (success && mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Le compte de $name a été supprimé.')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Erreur lors de la suppression du compte.')),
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
