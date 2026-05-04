import 'dart:math';
import 'package:flutter/material.dart';
import '../../domain/models/equipment.dart';

class EquipmentDialog extends StatefulWidget {
  const EquipmentDialog({
    super.key,
    this.equipment,
    required this.existingEquipments,
  });

  final Equipment? equipment;
  final List<Equipment> existingEquipments;

  @override
  State<EquipmentDialog> createState() => _EquipmentDialogState();
}

class _EquipmentDialogState extends State<EquipmentDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late EquipmentStatus _status;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.equipment?.name);
    _categoryController = TextEditingController(text: widget.equipment?.category);
    _status = widget.equipment?.status ?? EquipmentStatus.running;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  String _generateId() {
    if (widget.existingEquipments.isEmpty) return 'eq-001';
    final maxNum = widget.existingEquipments
        .map((e) => int.tryParse(e.id.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .reduce(max);
    return 'eq-${(maxNum + 1).toString().padLeft(3, '0')}';
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final result = widget.equipment == null
        ? Equipment(
            id: _generateId(),
            name: _nameController.text.trim(),
            category: _categoryController.text.trim(),
            status: _status,
          )
        : widget.equipment!.copyWith(
            name: _nameController.text.trim(),
            category: _categoryController.text.trim(),
            status: _status,
          );
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.equipment != null;

    return AlertDialog(
      title: Text(isEdit ? '설비 수정' : '설비 추가'),
      content: SizedBox(
        width: 360,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: '설비명',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? '설비명을 입력하세요' : null,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(
                  labelText: '종류',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? '종류를 입력하세요' : null,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<EquipmentStatus>(
                initialValue: _status,
                decoration: const InputDecoration(
                  labelText: '상태',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: EquipmentStatus.running, child: Text('가동중')),
                  DropdownMenuItem(value: EquipmentStatus.stopped, child: Text('정지')),
                  DropdownMenuItem(value: EquipmentStatus.maintenance, child: Text('점검')),
                ],
                onChanged: (v) => setState(() => _status = v!),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        TextButton(
          onPressed: _save,
          child: const Text('저장'),
        ),
      ],
    );
  }
}
