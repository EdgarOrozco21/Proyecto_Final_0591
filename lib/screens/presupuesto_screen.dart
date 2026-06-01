import 'package:flutter/material.dart';
import '../services/presupuesto_service.dart';
import '../services/auth_service.dart';
import '../models/presupuesto_model.dart';
import '../themes/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/snackbar_helper.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/loading_widget.dart';

class PresupuestoScreen extends StatefulWidget {
  const PresupuestoScreen({super.key});
  @override
  State<PresupuestoScreen> createState() => _PresupuestoScreenState();
}

class _PresupuestoScreenState extends State<PresupuestoScreen> {
  final PresupuestoService _service = PresupuestoService();
  final AuthService _authService = AuthService();

  void _mostrarDialogo({PresupuestoModel? presupuesto}) {
    final uid = _authService.currentUid;
    if (uid == null) return;
    final limiteCtrl = TextEditingController(text: presupuesto != null ? presupuesto.limite.toString() : '');
    DateTime fechaSel = presupuesto?.fecha ?? DateTime.now();
    final formKey = GlobalKey<FormState>();

    showDialog(context: context, builder: (ctx) {
      return StatefulBuilder(builder: (context, setDialogState) {
        return AlertDialog(
          title: Text(presupuesto == null ? 'Nuevo Presupuesto' : 'Editar Presupuesto', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.presupuestoTeal)),
          content: Form(key: formKey, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              controller: limiteCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Límite de gasto', hintText: 'Ej: 5000.00', prefixIcon: Icon(Icons.savings_rounded, color: AppTheme.presupuestoTeal)),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Ingresa un límite';
                if (double.tryParse(v.trim()) == null) return 'Número inválido';
                if (double.parse(v.trim()) <= 0) return 'Debe ser mayor a 0';
                return null;
              },
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(context: context, initialDate: fechaSel, firstDate: DateTime(2020), lastDate: DateTime(2100));
                if (picked != null) setDialogState(() => fechaSel = picked);
              },
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Fecha', prefixIcon: Icon(Icons.calendar_today, color: AppTheme.presupuestoTeal)),
                child: Text(CurrencyFormatter.formatFecha(fechaSel)),
              ),
            ),
          ]))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                try {
                  final model = PresupuestoModel(
                    idPresupuesto: presupuesto?.idPresupuesto,
                    idUsuario: uid,
                    limite: double.parse(limiteCtrl.text.trim()),
                    fecha: fechaSel,
                  );
                  if (presupuesto == null) {
                    await _service.agregarPresupuesto(model);
                  } else {
                    await _service.actualizarPresupuesto(model);
                  }
                  if (!mounted) return;
                  if (ctx.mounted) Navigator.pop(ctx);
                  SnackBarHelper.showSuccess(context, presupuesto == null ? 'Presupuesto creado' : 'Presupuesto actualizado');
                } catch (e) {
                  if (!mounted) return;
                  SnackBarHelper.showError(context, e.toString());
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.presupuestoTeal, foregroundColor: Colors.white),
              child: Text(presupuesto == null ? 'Crear' : 'Actualizar'),
            ),
          ],
        );
      });
    });
  }

  void _confirmarEliminar(String docId) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Eliminar Presupuesto'),
      content: const Text('¿Eliminar este presupuesto? Esta acción no se puede deshacer.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        ElevatedButton(
          onPressed: () async {
            await _service.eliminarPresupuesto(docId);
            if (!mounted) return;
            if (ctx.mounted) Navigator.pop(ctx);
            SnackBarHelper.showSuccess(context, 'Presupuesto eliminado');
          },
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.gastosRed, foregroundColor: Colors.white),
          child: const Text('Eliminar'),
        ),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final uid = _authService.currentUid;
    if (uid == null) return const Scaffold(body: Center(child: Text('Sin sesión')));

    return Scaffold(
      appBar: AppBar(title: const Text('Presupuestos'), backgroundColor: AppTheme.presupuestoTeal),
      body: StreamBuilder<List<PresupuestoModel>>(
        stream: _service.obtenerPresupuestos(uid),
        builder: (ctx, snap) {
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          if (snap.connectionState == ConnectionState.waiting) return const LoadingWidget(message: 'Cargando presupuestos...');
          final items = snap.data ?? [];
          if (items.isEmpty) return EmptyStateWidget(icon: Icons.savings_rounded, title: 'Sin presupuestos', subtitle: 'Define un límite mensual de gastos', iconColor: AppTheme.presupuestoTeal, actionLabel: 'Crear Presupuesto', onAction: () => _mostrarDialogo());
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (ctx, i) {
              final p = items[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppTheme.presupuestoTeal.withAlpha(25), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.savings_rounded, color: AppTheme.presupuestoTeal, size: 28)),
                  title: Text(CurrencyFormatter.formatMonto(p.limite), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.presupuestoTeal)),
                  subtitle: Text(CurrencyFormatter.formatFecha(p.fecha), style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'editar') {
                        _mostrarDialogo(presupuesto: p);
                      } else if (v == 'eliminar') {
                        _confirmarEliminar(p.idPresupuesto!);
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'editar', child: Row(children: [Icon(Icons.edit, color: Colors.blue, size: 20), SizedBox(width: 8), Text('Editar')])),
                      const PopupMenuItem(value: 'eliminar', child: Row(children: [Icon(Icons.delete, color: Colors.red, size: 20), SizedBox(width: 8), Text('Eliminar')])),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarDialogo(),
        backgroundColor: AppTheme.presupuestoTeal,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Agregar', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
