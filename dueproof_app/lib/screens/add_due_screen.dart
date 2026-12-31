import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app_state.dart';
import '../l10n/app_labels.dart';
import '../models/due.dart';
import '../services/ocr_service.dart';

class AddDueScreen extends StatefulWidget {
  const AddDueScreen({
    super.key,
    required this.state,
    required this.labels,
  });

  final DueProofState state;
  final AppLabels labels;

  @override
  State<AddDueScreen> createState() => _AddDueScreenState();
}

class _AddDueScreenState extends State<AddDueScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final amountController = TextEditingController();
  DateTime dueDate = DateTime.now();
  String? imagePath;
  bool scanning = false;
  final picker = ImagePicker();
  final ocr = OcrService();

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    amountController.dispose();
    ocr.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = widget.labels;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(labels.get('addBill'), style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: scanning ? null : () => _pick(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: Text(labels.get('scan')),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: scanning ? null : () => _pick(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: Text(labels.get('gallery')),
                  ),
                ),
              ),
            ],
          ),
          if (scanning) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ],
          const SizedBox(height: 16),
          Text(labels.get('scanHint')),
          const SizedBox(height: 16),
          _TextField(
            controller: nameController,
            label: labels.get('name'),
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 12),
          _TextField(
            controller: phoneController,
            label: labels.get('phone'),
            icon: Icons.phone_outlined,
            type: TextInputType.phone,
            maxLength: 10,
          ),
          const SizedBox(height: 12),
          _TextField(
            controller: amountController,
            label: labels.get('amount'),
            icon: Icons.currency_rupee,
            type: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 16),
          Text(labels.get('dueDate'), style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
          )),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _DateChip(labels.get('today'), DateTime.now(), dueDate, _setDate),
              _DateChip(
                labels.get('tomorrow'),
                DateTime.now().add(const Duration(days: 1)),
                dueDate,
                _setDate,
              ),
              _DateChip(
                labels.get('sevenDays'),
                DateTime.now().add(const Duration(days: 7)),
                dueDate,
                _setDate,
              ),
              _DateChip(
                labels.get('oneMonth'),
                DateTime.now().add(const Duration(days: 30)),
                dueDate,
                _setDate,
              ),
              ActionChip(
                label: const Text('...'),
                onPressed: _pickDate,
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16794A),
                foregroundColor: Colors.white,
              ),
              child: Text(
                labels.get('save'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _setDate(DateTime value) {
    setState(() {
      dueDate = DateTime(value.year, value.month, value.day, 12);
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: dueDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (picked != null) _setDate(picked);
  }

  Future<void> _pick(ImageSource source) async {
    final file = await picker.pickImage(
      source: source,
      imageQuality: 85,
    );
    if (file == null) return;
    setState(() {
      imagePath = file.path;
      scanning = true;
    });
    final suggestion = await ocr.recognize(file.path);
    if (!mounted) return;
    setState(() {
      scanning = false;
      if (suggestion.name != null) nameController.text = suggestion.name!;
      if (suggestion.phone != null) phoneController.text = suggestion.phone!;
      if (suggestion.amount != null) {
        amountController.text =
            suggestion.amount!.toStringAsFixed(
              suggestion.amount!.roundToDouble() == suggestion.amount! ? 0 : 2,
            );
      }
    });
  }

  Future<void> _save() async {
    final name = nameController.text.trim();
    final phone = phoneController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final amount = double.tryParse(amountController.text.trim());
    if (name.isEmpty || phone.length != 10 || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name, 10-digit phone and amount are required')),
      );
      return;
    }
    if (!await widget.state.canAddDue()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Free plan limit reached. Business Pro allows unlimited bills.'),
        ),
      );
      return;
    }
    await widget.state.addDue(
      Due(
        partyName: name,
        phone: phone,
        amount: amount,
        dueDate: dueDate,
        status: DueStatus.due,
        billImagePath: imagePath,
        createdAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    nameController.clear();
    phoneController.clear();
    amountController.clear();
    setState(() => dueDate = DateTime.now());
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bill saved')),
    );
  }
}

class _TextField extends StatelessWidget {
  const _TextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.type = TextInputType.text,
    this.maxLength,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType type;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: type,
      maxLength: maxLength,
      style: const TextStyle(fontSize: 20),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip(this.text, this.date, this.selectedDate, this.onSelect);

  final String text;
  final DateTime date;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final selected =
        date.year == selectedDate.year &&
        date.month == selectedDate.month &&
        date.day == selectedDate.day;
    return ChoiceChip(
      label: Text(text),
      selected: selected,
      selectedColor: const Color(0xFFB45309),
      labelStyle: TextStyle(
        color: selected ? Colors.white : const Color(0xFF171717),
        fontWeight: FontWeight.w800,
      ),
      onSelected: (_) => onSelect(date),
    );
  }
}
