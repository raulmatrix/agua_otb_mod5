import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MetersScreen extends StatelessWidget {
  const MetersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final medidoresRef =
    FirebaseFirestore.instance.collection('medidores');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medidores OTB'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: medidoresRef.orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error cargando medidores'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text('No hay medidores registrados'));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final codigo = data['codigo'] ?? '';
              final socioNombre = data['socioNombre'] ?? 'Sin socio';
              final direccion = data['direccion'] ?? '';
              final activo = data['activo'] ?? true;

              return Card(
                margin:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: Icon(
                    Icons.speed,
                    color: activo ? Colors.green : Colors.grey,
                  ),
                  title: Text('Medidor: $codigo'),
                  subtitle: Text('$socioNombre\n$direccion'),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Editar',
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          _showMedidorDialog(
                            context: context,
                            medidoresRef: medidoresRef,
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
                              title: const Text('Eliminar medidor'),
                              content: const Text(
                                  '¿Seguro que deseas eliminar este medidor?'),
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
                  onTap: () {
                    // A futuro: ir al historial de lecturas de este medidor
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showMedidorDialog(
            context: context,
            medidoresRef: medidoresRef,
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Nuevo medidor'),
      ),
    );
  }
}

void _showMedidorDialog({
  required BuildContext context,
  required CollectionReference medidoresRef,
  String? docId,
  Map<String, dynamic>? initialData,
}) {
  final codigoCtrl = TextEditingController(text: initialData?['codigo'] ?? '');
  final socioCtrl =
  TextEditingController(text: initialData?['socioNombre'] ?? '');
  final direccionCtrl =
  TextEditingController(text: initialData?['direccion'] ?? '');
  bool activo = initialData?['activo'] ?? true;

  final isEdit = docId != null;

  showDialog(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        title: Text(isEdit ? 'Editar medidor' : 'Nuevo medidor'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: codigoCtrl,
                decoration: const InputDecoration(
                  labelText: 'Código / N° de medidor',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: socioCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre del socio',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: direccionCtrl,
                decoration: const InputDecoration(
                  labelText: 'Dirección',
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('Activo'),
                  const SizedBox(width: 8),
                  Switch(
                    value: activo,
                    onChanged: (val) {
                      activo = val;
                    },
                  ),
                ],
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
              if (codigoCtrl.text.trim().isEmpty) return;

              final data = {
                'codigo': codigoCtrl.text.trim(),
                'socioNombre': socioCtrl.text.trim(),
                'direccion': direccionCtrl.text.trim(),
                'activo': activo,
                'createdAt': FieldValue.serverTimestamp(),
              };

              if (isEdit) {
                await medidoresRef.doc(docId).update(data);
              } else {
                await medidoresRef.add(data);
              }

              // Cerrar el diálogo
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
