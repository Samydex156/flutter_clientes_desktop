import 'package:fluent_ui/fluent_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddClienteDialog extends StatefulWidget {
  const AddClienteDialog({super.key});

  @override
  State<AddClienteDialog> createState() => _AddClienteDialogState();
}

class _AddClienteDialogState extends State<AddClienteDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _apellidoPaternoController = TextEditingController();
  final _apellidoMaternoController = TextEditingController();
  final _telefonoController = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoPaternoController.dispose();
    _apellidoMaternoController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  Future<void> _saveCliente() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final supabase = Supabase.instance.client;

      final nuevoCliente = {
        'nombre_cliente': _nombreController.text.trim(),
        'apellido_paterno_cliente': _apellidoPaternoController.text.trim(),
        'apellido_materno_cliente':
            _apellidoMaternoController.text.trim().isEmpty
            ? null
            : _apellidoMaternoController.text.trim(),
        'telefono_cliente': _telefonoController.text.trim().isEmpty
            ? null
            : _telefonoController.text.trim(),
      };

      await supabase.from('clientes').insert(nuevoCliente);

      if (mounted) {
        Navigator.pop(
          context,
          true,
        ); // Retornar true para indicar que se guardó exitosamente
      }
    } catch (e) {
      if (mounted) {
        displayInfoBar(
          context,
          builder: (context, close) => InfoBar(
            title: const Text('Error'),
            content: Text('No se pudo guardar el cliente: $e'),
            severity: InfoBarSeverity.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ContentDialog(
      title: const Text('Registrar Nuevo Cliente'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InfoLabel(
              label: 'Nombre *',
              child: TextFormBox(
                controller: _nombreController,
                placeholder: 'Ej. Juan',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El nombre es obligatorio';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 16),
            InfoLabel(
              label: 'Apellido Paterno *',
              child: TextFormBox(
                controller: _apellidoPaternoController,
                placeholder: 'Ej. Pérez',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El apellido paterno es obligatorio';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 16),
            InfoLabel(
              label: 'Apellido Materno',
              child: TextFormBox(
                controller: _apellidoMaternoController,
                placeholder: 'Ej. García (Opcional)',
              ),
            ),
            const SizedBox(height: 16),
            InfoLabel(
              label: 'Teléfono',
              child: TextFormBox(
                controller: _telefonoController,
                placeholder: 'Ej. +591 70000000 (Opcional)',
              ),
            ),
          ],
        ),
      ),
      actions: [
        Button(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _saveCliente,
          child: _isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: ProgressRing(strokeWidth: 2),
                )
              : const Text('Guardar Cliente'),
        ),
      ],
    );
  }
}
