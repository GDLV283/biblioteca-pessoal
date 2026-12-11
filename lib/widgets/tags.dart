import 'package:material_ui/material_ui.dart';

class Tags extends StatefulWidget {
  final String label;
  final String hint;
  final List<String> valores;
  final ValueChanged<List<String>> onChanged;
  final String? Function(List<String>?)? validator;

  const Tags({
    super.key,
    required this.label,
    required this.valores,
    required this.onChanged,
    this.hint = 'Digite e pressione Enter',
    this.validator,
  });

  @override
  State<Tags> createState() => _TagsState();
}

class _TagsState extends State<Tags> {
  final controller = TextEditingController();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
  void adicionarTag(
    FormFieldState<List<String>> campo,
    String texto,
  ) {
    final novosValores = texto
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    if (novosValores.isEmpty) return;
    final listaAtual = List<String>.from(campo.value ?? []);
    for (final valor in novosValores) {
      final existe = listaAtual.any(
        (item) => item.toLowerCase() == valor.toLowerCase(),
      );
      if (!existe) {
        listaAtual.add(valor);
      }
    }
    campo.didChange(listaAtual);
    widget.onChanged(listaAtual);
    controller.clear();
  }

  void removerTag(
    FormFieldState<List<String>> campo,
    String valor,
  ) {
    final listaAtual = List<String>.from(campo.value ?? []);

    listaAtual.remove(valor);
    campo.didChange(listaAtual);
    widget.onChanged(listaAtual);
  }

  @override
  Widget build(BuildContext context) {
    return FormField<List<String>>(
      initialValue: List<String>.from(widget.valores),
      validator: widget.validator,
      builder: (campo) {
        final tags = campo.value ?? [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (tags.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: tags.map((tag) {
                    return InputChip(
                      label: Text(tag),
                      onDeleted: () => removerTag(campo, tag),
                    );
                  }).toList(),
                ),
              ),
            TextField(
              controller: controller,
              textInputAction: TextInputAction.done,
              onSubmitted: (texto) {
                adicionarTag(campo, texto);
              },
              decoration: InputDecoration(
                labelText: widget.label,
                hintText: widget.hint,
                border: const OutlineInputBorder(),
                errorText: campo.errorText,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    adicionarTag(campo, controller.text);
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
