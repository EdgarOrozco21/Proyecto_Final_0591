import 'package:flutter/material.dart';
import '../services/gasto_service.dart';
import '../services/auth_service.dart';
import '../models/gasto_model.dart';
import '../themes/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/snackbar_helper.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/loading_widget.dart';

class GastosCrudScreen extends StatefulWidget {
  final bool openAddDialog;
  const GastosCrudScreen({super.key, this.openAddDialog = false});
  @override
  State<GastosCrudScreen> createState() => _GastosCrudScreenState();
}

class _GastosCrudScreenState extends State<GastosCrudScreen> {
  final GastoService _service = GastoService();
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    if (widget.openAddDialog) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _mostrarDialogo());
    }
  }

  void _mostrarDialogo({GastoModel? gasto}) {
    final uid = _authService.currentUid;
    if (uid == null) return;
    final conceptoCtrl = TextEditingController(text: gasto?.concepto ?? '');
    final montoCtrl = TextEditingController(text: gasto != null ? gasto.monto.toString() : '');
    DateTime fechaSel = gasto?.fecha ?? DateTime.now();
    final formKey = GlobalKey<FormState>();

    showDialog(context: context, builder: (ctx) {
      return StatefulBuilder(builder: (context, setDialogState) {
        return AlertDialog(
          title: Text(gasto == null ? 'Agregar Gasto' : 'Editar Gasto', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.gastosRed)),
          content: Form(key: formKey, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              controller: conceptoCtrl,
              decoration: const InputDecoration(labelText: 'Concepto', hintText: 'Ej: Renta mensual', prefixIcon: Icon(Icons.description_outlined, color: AppTheme.gastosRed)),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingresa un concepto' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: montoCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Monto', hintText: 'Ej: 500.00', prefixIcon: Icon(Icons.attach_money, color: AppTheme.gastosRed)),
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
                decoration: const InputDecoration(labelText: 'Fecha', prefixIcon: Icon(Icons.calendar_today, color: AppTheme.gastosRed)),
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
                  final model = GastoModel(
                    idGasto: gasto?.idGasto,
                    idUsuario: uid,
                    concepto: conceptoCtrl.text.trim(),
                    monto: double.parse(montoCtrl.text.trim()),
                    fecha: fechaSel,
                  );
                  if (gasto == null) {
                    await _service.agregarGasto(model);
                  } else {
                    await _service.actualizarGasto(model);
                  }
                  if (!mounted) return;
                  if (ctx.mounted) Navigator.pop(ctx);
                  SnackBarHelper.showSuccess(context, gasto == null ? 'Gasto agregado' : 'Gasto actualizado');
                } catch (e) {
                  if (!mounted) return;
                  SnackBarHelper.showError(context, e.toString());
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.gastosRed, foregroundColor: Colors.white),
              child: Text(gasto == null ? 'Agregar' : 'Actualizar'),
            ),
          ],
        );
      });
    });
  }

  void _confirmarEliminar(String docId) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Eliminar Gasto'),
      content: const Text('¿Eliminar este gasto? Esta acción no se puede deshacer.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        ElevatedButton(
          onPressed: () async {
            await _service.eliminarGasto(docId);
            if (!mounted) return;
            if (ctx.mounted) Navigator.pop(ctx);
            SnackBarHelper.showSuccess(context, 'Gasto eliminado');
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
      appBar: AppBar(title: const Text('Gastos'), backgroundColor: AppTheme.gastosRed, automaticallyImplyLeading: !widget.openAddDialog ? false : true),
      body: StreamBuilder<List<GastoModel>>(
        stream: _service.obtenerGastos(uid),
        builder: (ctx, snap) {
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}', style: const TextStyle(color: AppTheme.gastosRed)));
          if (snap.connectionState == ConnectionState.waiting) return const LoadingWidget(message: 'Cargando gastos...');
          final items = snap.data ?? [];
          if (items.isEmpty) return EmptyStateWidget(icon: Icons.trending_down_rounded, title: 'Sin gastos registrados', subtitle: 'Presiona + para registrar tu primer gasto', iconColor: AppTheme.gastosRed, actionLabel: 'Agregar Gasto', onAction: () => _mostrarDialogo());
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (ctx, i) {
              final g = items[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppTheme.gastosRed.withAlpha(25), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.trending_down_rounded, color: AppTheme.gastosRed, size: 28)),
                  title: Text(g.concepto, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Text(CurrencyFormatter.formatFecha(g.fecha), style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(CurrencyFormatter.formatMonto(g.monto), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.gastosRed)),
                    const SizedBox(width: 4),
                    PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == 'editar') {
                          _mostrarDialogo(gasto: g);
                        } else if (v == 'eliminar') {
                          _confirmarEliminar(g.idGasto!);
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
        backgroundColor: AppTheme.gastosRed,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Agregar', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
