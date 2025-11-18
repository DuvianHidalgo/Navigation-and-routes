// ...existing code...
import 'package:flutter/material.dart';

class EditItemScreen extends StatefulWidget {
  final String initialText;
  final ValueChanged<String>? onSave; // opcional: callback inmediato

  const EditItemScreen({
    Key? key,
    required this.initialText,
    this.onSave,
  }) : super(key: key);

  @override
  State<EditItemScreen> createState() => _EditItemScreenState();
}

class _EditItemScreenState extends State<EditItemScreen> {
  late final TextEditingController _controller;
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final updated = _controller.text.trim();
    setState(() => _saving = true);
    widget.onSave?.call(updated);
    Navigator.of(context).pop<String>(updated);
  }

  void _cancel() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar tarea'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _controller,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                maxLines: null,
                decoration: const InputDecoration(
                  labelText: 'Tarea',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Ingrese texto de la tarea';
                  return null;
                },
                onFieldSubmitted: (_) => _save(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.check),
                    label: const Text('Guardar cambios'),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: _saving ? null : _cancel,
                  child: const Text('Cancelar'),
                ),
              ],
            ),
            // Mantener el FAB opcional por accesibilidad
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _saving ? null : _save,
        child: const Icon(Icons.check),
      ),
    );
  }
}
// ...existing code...