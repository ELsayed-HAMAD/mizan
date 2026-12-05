import 'package:material_ui/material_ui.dart';

import '../../core/category_visuals.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';

Future<void> showCategoryEditor(
  BuildContext context,
  AppState state, {
  Category? initial,
  TxType type = TxType.expense,
}) async {
  final wide = MediaQuery.sizeOf(context).width >= 700;
  final editor = CategoryEditor(state: state, initial: initial, type: type);

  if (wide) {
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460, maxHeight: 640),
          child: editor,
        ),
      ),
    );
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
          maxWidth: 560,
        ),
        child: editor,
      ),
    ),
  );
}

class CategoryEditor extends StatefulWidget {
  const CategoryEditor({
    super.key,
    required this.state,
    required this.type,
    this.initial,
  });

  final AppState state;
  final TxType type;
  final Category? initial;

  @override
  State<CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends State<CategoryEditor> {
  late final TextEditingController _nameController;
  late String _icon;
  late int _color;
  String? _nameError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _icon = initial?.icon ?? 'other';
    _color = initial?.color ?? categoryColorChoices.first.toARGB32();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Give the category a name.');
      return;
    }
    setState(() {
      _saving = true;
      _nameError = null;
    });
    final initial = widget.initial;
    await widget.state.saveCategory(
      Category(
        id: initial?.id ?? 0,
        name: name,
        type: initial?.type ?? widget.type,
        icon: _icon,
        color: _color,
        sortOrder: initial?.sortOrder ?? 1000,
        monthlyBudgetCents: initial?.monthlyBudgetCents,
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final initial = widget.initial;
    if (initial == null) return;
    final message = await widget.state.deleteCategory(initial);
    if (!mounted) return;
    if (message == null) {
      Navigator.of(context).pop();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initial != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  isEditing ? 'Edit category' : 'New category',
                  style: inter(20, weight: 600, letterSpacing: -0.3),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, size: 22),
                tooltip: 'Close',
              ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _nameController,
                  autofocus: !isEditing,
                  textCapitalization: TextCapitalization.words,
                  style: inter(16, weight: 500),
                  decoration: InputDecoration(
                    hintText: 'Category name',
                    errorText: _nameError,
                  ),
                  onChanged: (_) {
                    if (_nameError != null) {
                      setState(() => _nameError = null);
                    }
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  isEditing
                      ? 'Type: ${widget.initial!.type.label}'
                      : 'Type: ${widget.type.label}',
                  style: inter(12, color: AppColors.inkMuted),
                ),
                const SizedBox(height: 22),
                Text('ICON', style: overlineStyle()),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in categoryIcons.entries)
                      _IconChoice(
                        icon: entry.value,
                        selected: entry.key == _icon,
                        color: Color(_color),
                        onTap: () => setState(() => _icon = entry.key),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                Text('COLOR', style: overlineStyle()),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final choice in categoryColorChoices)
                      _ColorSwatch(
                        color: choice,
                        selected: choice.toARGB32() == _color,
                        onTap: () =>
                            setState(() => _color = choice.toARGB32()),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.hairline)),
          ),
          child: Row(
            children: [
              if (isEditing) ...[
                TextButton(
                  onPressed: _saving ? null : _delete,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.danger,
                  ),
                  child: const Text('Delete'),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Saving' : 'Save category'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.16)
              : AppColors.canvas.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? color : AppColors.hairline,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Icon(icon, size: 18, color: selected ? color : AppColors.inkSecondary),
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
        child: selected
            ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
            : null,
      ),
    );
  }
}
