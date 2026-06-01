import 'package:flutter/material.dart';
import '../services/ingreso_service.dart';
import '../services/auth_service.dart';
import '../models/ingreso_model.dart';
import '../themes/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/snackbar_helper.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/loading_widget.dart';

class IngresosCrudScreen extends StatefulWidget {
  final bool openAddDialog;
  const IngresosCrudScreen({super.key, this.openAddDialog = false});
  @override
  State<IngresosCrudScreen> createState() => _IngresosCrudScreenState();
}

class _IngresosCrudScreenState extends State<IngresosCrudScreen> {
  final IngresoService _service = IngresoService();
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    if (widget.openAddDialog) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _mostrarDialogo());
    }
  }

  void _mostrarDialogo({IngresoModel? ingreso}) {
    final uid = _authService.currentUid;
    if (uid == null) return;
    final fuenteCtrl = TextEditingController(text: ingreso?.fuente ?? '');
    final montoCtrl = TextEditingController(text: ingreso != null ? ingreso.monto.toString() : '');
    DateTime fechaSel = ingreso?.fecha ?? DateTime.now();
    final formKey = GlobalKey<FormState>();

    showDialog(context: context, builder: (ctx) {
      return StatefulBuilder(builder: (context, setDialogState) {
        return AlertDialog(
          title: Text(ingreso == null ? 'Agregar Ingreso' : 'Editar Ingreso', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.ingresosGreen)),
          content: Form(key: formKey, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              controller: fuenteCtrl,
              decoration: const InputDecoration(labelText: 'Fuente', hintText: 'Ej: Salario mensual', prefixIcon: Icon(Icons.description_outlined, color: AppTheme.ingresosGreen)),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingresa una fuente' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: montoCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Monto', hintText: 'Ej: 1500.00', prefixIcon: Icon(Icons.attach_money, color: AppTheme.ingresosGreen)),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Ingresa un monto';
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
                decoration: const InputDecoration(labelText: 'Fecha', prefixIcon: Icon(Icons.calendar_today, color: AppTheme.ingresosGreen)),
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
                  final model = IngresoModel(
                    idIngreso: ingreso?.idIngreso,
                    idUsuario: uid,
                    fuente: fuenteCtrl.text.trim(),
                    monto: double.parse(montoCtrl.text.trim()),
                    fecha: fechaSel,
                  );
                  if (ingreso == null) {
                    await _service.agregarIngreso(model);
                  } else {
                    await _service.actualizarIngreso(model);
                  }
                  if (!mounted) return;
                  if (ctx.mounted) Navigator.pop(ctx);
                  SnackBarHelper.showSuccess(context, ingreso == null ? 'Ingreso agregado' : 'Ingreso actualizado');
                } catch (e) {
                  if (!mounted) return;
                  SnackBarHelper.showError(context, e.toString());
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.ingresosGreen, foregroundColor: Colors.white),
              child: Text(ingreso == null ? 'Agregar' : 'Actualizar'),
            ),
          ],
        );
      });
    });
  }

  void _confirmarEliminar(String docId) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Eliminar Ingreso'),
      content: const Text('¿Eliminar este ingreso? Esta acción no se puede deshacer.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        ElevatedButton(
          onPressed: () async {
            await _service.eliminarIngreso(docId);
            if (!mounted) return;
            if (ctx.mounted) Navigator.pop(ctx);
            SnackBarHelper.showSuccess(context, 'Ingreso eliminado');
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
      appBar: AppBar(title: const Text('Ingresos'), backgroundColor: AppTheme.ingresosGreen, automaticallyImplyLeading: !widget.openAddDialog ? false : true),
      body: StreamBuilder<List<IngresoModel>>(
        stream: _service.obtenerIngresos(uid),
        builder: (ctx, snap) {
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}', style: const TextStyle(color: AppTheme.gastosRed)));
          if (snap.connectionState == ConnectionState.waiting) return const LoadingWidget(message: 'Cargando ingresos...');
          final items = snap.data ?? [];
          if (items.isEmpty) return EmptyStateWidget(icon: Icons.trending_up_rounded, title: 'Sin ingresos registrados', subtitle: 'Presiona + para agregar tu primer ingreso', iconColor: AppTheme.ingresosGreen, actionLabel: 'Agregar Ingreso', onAction: () => _mostrarDialogo());
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (ctx, i) {
              final ing = items[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppTheme.ingresosGreen.withAlpha(25), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.trending_up_rounded, color: AppTheme.ingresosGreen, size: 28)),
                  title: Text(ing.fuente, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Text(CurrencyFormatter.formatFecha(ing.fecha), style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(CurrencyFormatter.formatMonto(ing.monto), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.ingresosGreen)),
                    const SizedBox(width: 4),
                    PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == 'editar') {
                          _mostrarDialogo(ingreso: ing);
                        } else if (v == 'eliminar') {
                          _confirmarEliminar(ing.idIngreso!);
                        }
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'editar', child: Row(children: [Icon(Icons.edit, color: Colors.blue, size: 20), SizedBox(width: 8), Text('Editar')])),
                        const PopupMenuItem(value: 'eliminar', child: Row(children: [Icon(Icons.delete, color: Colors.red, size: 20), SizedBox(width: 8), Text('Eliminar')])),
                      ],
                    ),
                  ]),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarDialogo(),
        backgroundColor: AppTheme.ingresosGreen,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Agregar', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
