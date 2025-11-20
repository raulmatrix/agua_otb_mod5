import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LecturasScreen extends StatelessWidget {
  const LecturasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lecturasRef = FirebaseFirestore.instance.collection('lecturas');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lecturas y Cobros'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: lecturasRef.orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error cargando lecturas'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('No hay lecturas registradas'));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final medidorCodigo = data['medidorCodigo'] ?? '';
              final socioNombre = data['socioNombre'] ?? '';
              final periodo = data['periodo'] ?? '';
              final consumo = data['consumoM3'] ?? 0;
              final monto = data['monto'] ?? 0;
              final pagado = data['pagado'] ?? false;

              return Card(
                margin:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: Icon(
                    pagado ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: pagado ? Colors.green : Colors.orange,
                  ),
                  title: Text('Medidor $medidorCodigo - $periodo'),
                  subtitle: Text(
                      '$socioNombre\nConsumo: $consumo m³\nMonto: Bs $monto'),
                  isThreeLine: true,
                  trailing: IconButton(
                    tooltip:
                    pagado ? 'Marcar como pendiente' : 'Marcar como pagado',
                    icon: const Icon(Icons.payments),
                    onPressed: () {
                      doc.reference.update({'pagado': !pagado});
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showNuevaLecturaDialog(context);
        },
        icon: const Icon(Icons.add),
        label: const Text('Nueva lectura'),
      ),
    );
  }
}

Future<void> _showNuevaLecturaDialog(BuildContext context) async {
  final medidoresSnap = await FirebaseFirestore.instance
      .collection('medidores')
      .where('activo', isEqualTo: true)
      .get();

  if (medidoresSnap.docs.isEmpty) {
    // No hay medidores
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay medidores activos registrados')),
      );
    }
    return;
  }

  // Datos para el dropdown de medidores
  final medidores = medidoresSnap.docs;

  // Controladores
  final periodoCtrl = TextEditingController();
  final lecturaAnteriorCtrl = TextEditingController();
  final lecturaActualCtrl = TextEditingController();
  final tarifaCtrl = TextEditingController(text: '2.5'); // ejemplo tarifa base

  // Medidor seleccionado (inicialmente el primero)
  DocumentSnapshot? selectedMedidor = medidores.first;

  showDialog(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          return AlertDialog(
            title: const Text('Registrar nueva lectura'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<DocumentSnapshot>(
                    value: selectedMedidor,
                    items: medidores.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final codigo = data['codigo'] ?? '';
                      final socio = data['socioNombre'] ?? '';
                      return DropdownMenuItem(
                        value: doc,
                        child: Text('Medidor $codigo - $socio'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedMedidor = val;
                      });
                    },
                    decoration: const InputDecoration(
                      labelText: 'Medidor',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: periodoCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Periodo (ej: 2025-11)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: lecturaAnteriorCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Lectura anterior',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: lecturaActualCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Lectura actual',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: tarifaCtrl,
                    keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Tarifa por m³ (Bs)',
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
                  if (selectedMedidor == null ||
                      periodoCtrl.text.trim().isEmpty ||
                      lecturaAnteriorCtrl.text.trim().isEmpty ||
                      lecturaActualCtrl.text.trim().isEmpty ||
                      tarifaCtrl.text.trim().isEmpty) {
                    return;
                  }

                  final lecturaAnterior =
                      double.tryParse(lecturaAnteriorCtrl.text.trim()) ?? 0;
                  final lecturaActual =
                      double.tryParse(lecturaActualCtrl.text.trim()) ?? 0;
                  final tarifa =
                      double.tryParse(tarifaCtrl.text.trim()) ?? 0;

                  if (lecturaActual < lecturaAnterior) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text(
                              'La lectura actual no puede ser menor a la anterior')),
                    );
                    return;
                  }

                  final consumo = lecturaActual - lecturaAnterior;
                  final monto = consumo * tarifa;

                  final medidorData =
                  selectedMedidor!.data() as Map<String, dynamic>;
                  final medidorId = selectedMedidor!.id;
                  final medidorCodigo = medidorData['codigo'] ?? '';
                  final socioNombre = medidorData['socioNombre'] ?? '';

                  await FirebaseFirestore.instance
                      .collection('lecturas')
                      .add({
                    'medidorId': medidorId,
                    'medidorCodigo': medidorCodigo,
                    'socioNombre': socioNombre,
                    'periodo': periodoCtrl.text.trim(),
                    'lecturaAnterior': lecturaAnterior,
                    'lecturaActual': lecturaActual,
                    'consumoM3': consumo,
                    'tarifaBase': tarifa,
                    'monto': monto,
                    'pagado': false,
                    'createdAt': FieldValue.serverTimestamp(),
                  });

                  // ignore: use_build_context_synchronously
                  Navigator.pop(ctx);
                },
                child: const Text('Guardar'),
              ),
            ],
          );
        },
      );
    },
  );
}

