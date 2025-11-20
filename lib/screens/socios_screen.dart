import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SociosScreen extends StatelessWidget {
  const SociosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sociosRef = FirebaseFirestore.instance.collection('socios');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Socios OTB'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: sociosRef.orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error cargando socios'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('No hay socios registrados'));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final nombre = data['nombre'] ?? '';
              final ci = data['ci'] ?? '';
              final direccion = data['direccion'] ?? '';
              final telefono = data['telefono'] ?? '';

              return Card(
                margin:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(nombre),
                  subtitle: Text('CI: $ci\n$direccion\nTel: $telefono'),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Editar',
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          _showSocioDialog(
                            context: context,
                            sociosRef: sociosRef,
                            docId: doc.id,
                            initialData: data,
                          );
                        },
                      ),
                      IconButton(
                        tooltip: 'Eliminar',
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Eliminar socio'),
                              content: const Text(
                                  '¿Seguro que deseas eliminar este socio?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancelar'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Eliminar'),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            await doc.reference.delete();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showSocioDialog(
            context: context,
            sociosRef: sociosRef,
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Nuevo socio'),
      ),
    );
  }
}

void _showSocioDialog({
  required BuildContext context,
  required CollectionReference sociosRef,
  String? docId,
  Map<String, dynamic>? initialData,
}) {
  final nombreCtrl = TextEditingController(text: initialData?['nombre'] ?? '');
  final ciCtrl = TextEditingController(text: initialData?['ci'] ?? '');
  final dirCtrl = TextEditingController(text: initialData?['direccion'] ?? '');
  final telCtrl = TextEditingController(text: initialData?['telefono'] ?? '');

  final isEdit = docId != null;

  showDialog(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        title: Text(isEdit ? 'Editar socio' : 'Nuevo socio'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre completo',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: ciCtrl,
                decoration: const InputDecoration(
                  labelText: 'CI',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: dirCtrl,
                decoration: const InputDecoration(
                  labelText: 'Dirección',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: telCtrl,
                decoration: const InputDecoration(
                  labelText: 'Teléfono',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              if (nombreCtrl.text.trim().isEmpty) return;

              final data = {
                'nombre': nombreCtrl.text.trim(),
                'ci': ciCtrl.text.trim(),
                'direccion': dirCtrl.text.trim(),
                'telefono': telCtrl.text.trim(),
                'createdAt': FieldValue.serverTimestamp(),
              };

              if (isEdit) {
                await sociosRef.doc(docId).update(data);
              } else {
                await sociosRef.add(data);
              }

              // ignore: use_build_context_synchronously
              Navigator.pop(ctx);
            },
            child: Text(isEdit ? 'Guardar cambios' : 'Crear'),
          ),
        ],
      );
    },
  );
}
