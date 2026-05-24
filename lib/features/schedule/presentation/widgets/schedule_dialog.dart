import 'package:flutter/material.dart';
import '../../data/schedule_repository.dart';
import '../../domain/models/schedule_entry.dart';
import '../../../orders/domain/models/order.dart';
import '../../../resources/domain/models/equipment.dart';

class ScheduleDialog extends StatefulWidget {
  const ScheduleDialog({
    super.key,
    required this.equipments,
    required this.orders,
  });

  final List<Equipment> equipments;
  final List<Order> orders;

  @override
  State<ScheduleDialog> createState() => _ScheduleDialogState();
}

class _ScheduleDialogState extends State<ScheduleDialog> {
  final _formKey = GlobalKey<FormState>();
  Equipment? _selectedEquipment;
  Order? _selectedOrder;
  final _startController = TextEditingController();
  final _endController = TextEditingController();

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  DateTime? _parseTime(String value) {
    final parts = value.trim().split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    final today = DateTime.now();
    return DateTime(today.year, today.month, today.day, hour, minute);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    assert(_selectedEquipment != null && _selectedOrder != null);
    final startTime = _parseTime(_startController.text)!;
    final endTime = _parseTime(_endController.text)!;
    // TODO: ScheduleRepository().create() 호출
    // TODO: Navigator.of(context).pop()
    ScheduleRepository().create(
      ScheduleEntryCreate(
        equipmentId: _selectedEquipment!.id,
        orderId: _selectedOrder!.id,
        startTime: startTime,
        endTime: endTime,
        itemName: _selectedOrder!.itemName,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('스케줄 추가'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<Equipment>(
              decoration: const InputDecoration(
                labelText: '설비',
                border: OutlineInputBorder(),
              ),
              initialValue: _selectedEquipment,
              items: widget.equipments
                  .map((eq) => DropdownMenuItem(value: eq, child: Text(eq.name)))
                  .toList(),
              onChanged: (v) => _selectedEquipment = v,
              validator: (v) => v == null ? '설비를 선택하세요' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<Order>(
              decoration: const InputDecoration(
                labelText: '오더',
                border: OutlineInputBorder(),
              ),
              initialValue: _selectedOrder,
              items: widget.orders
                  .map((o) => DropdownMenuItem(
                        value: o,
                        child: Text('${o.id} · ${o.itemName}'),
                      ))
                  .toList(),
              onChanged: (v) => _selectedOrder = v,
              validator: (v) => v == null ? '오더를 선택하세요' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _startController,
              decoration: const InputDecoration(
                labelText: '시작 시간',
                hintText: '09:00',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return '시작 시간을 입력하세요';
                if (_parseTime(v) == null) return 'HH:mm 형식으로 입력하세요';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _endController,
              decoration: const InputDecoration(
                labelText: '종료 시간',
                hintText: '11:30',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return '종료 시간을 입력하세요';
                final end = _parseTime(v);
                if (end == null) return 'HH:mm 형식으로 입력하세요';
                final start = _parseTime(_startController.text);
                if (start != null && !end.isAfter(start)) {
                  return '종료 시간은 시작 시간보다 늦어야 합니다';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('취소'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('저장'),
        ),
      ],
    );
  }
}
