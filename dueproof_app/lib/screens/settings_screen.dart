import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app_state.dart';
import '../db/app_database.dart';
import '../l10n/app_labels.dart';
import '../services/billing_service.dart';
import '../services/pdf_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.state,
    required this.labels,
  });

  final DueProofState state;
  final AppLabels labels;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController shopController;
  late final TextEditingController upiController;

  @override
  void initState() {
    super.initState();
    shopController = TextEditingController(text: widget.state.shopName);
    upiController = TextEditingController(text: widget.state.upiId);
  }

  @override
  void dispose() {
    shopController.dispose();
    upiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = widget.labels;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(labels.get('settings'), style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Text(labels.get('language'), style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
          )),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('हिंदी'),
                selected: widget.state.language == 'hi',
                onSelected: (_) => widget.state.setLanguage('hi'),
              ),
              ChoiceChip(
                label: const Text('मराठी'),
                selected: widget.state.language == 'mr',
                onSelected: (_) => widget.state.setLanguage('mr'),
              ),
              ChoiceChip(
                label: const Text('English'),
                selected: widget.state.language == 'en',
                onSelected: (_) => widget.state.setLanguage('en'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: shopController,
            decoration: InputDecoration(
              labelText: labels.get('shopName'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: upiController,
            decoration: InputDecoration(
              labelText: labels.get('upiId'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 56,
            child: OutlinedButton.icon(
              onPressed: _pickQr,
              icon: const Icon(Icons.qr_code_2),
              label: Text(labels.get('qr')),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: _saveOwner,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16794A),
                foregroundColor: Colors.white,
              ),
              child: Text(labels.get('save')),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 56,
            child: OutlinedButton.icon(
              onPressed: _backup,
              icon: const Icon(Icons.save_alt),
              label: Text(labels.get('backup')),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 56,
            child: OutlinedButton.icon(
              onPressed: _restore,
              icon: const Icon(Icons.restore),
              label: Text(labels.get('restore')),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 56,
            child: OutlinedButton.icon(
              onPressed: _createPdf,
              icon: const Icon(Icons.picture_as_pdf),
              label: Text(labels.get('pdf')),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE7E3D8)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.state.isPro ? 'Business Pro' : labels.get('freeLimit'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 56,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _buyPro,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF16794A),
                      foregroundColor: Colors.white,
                    ),
                    child: Text(labels.get('pro')),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveOwner() async {
    await widget.state.saveOwner(
      shopName: shopController.text.trim(),
      upiId: upiController.text.trim(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved')),
    );
  }

  Future<void> _pickQr() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );
    if (file == null) return;
    await widget.state.saveOwner(
      shopName: shopController.text.trim(),
      upiId: upiController.text.trim(),
      qrImagePath: file.path,
    );
  }

  Future<void> _backup() async {
    final json = await AppDatabase.instance.exportJson();
    final result = await FilePicker.saveFile(
      dialogTitle: 'Save DueProof backup',
      fileName: 'dueproof_backup.json',
      bytes: Uint8List.fromList(json.codeUnits),
    );
    if (result == null) return;
  }

  Future<void> _restore() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (files.isEmpty || files.single.path == null) return;
    final json = await File(files.single.path!).readAsString();
    await AppDatabase.instance.importJson(json);
    await widget.state.refresh();
  }

  Future<void> _createPdf() async {
    final dues = widget.state.dues;
    if (dues.isEmpty) return;
    await PdfService().shareDueBill(dues.first, widget.state.shopName);
  }

  Future<void> _buyPro() async {
    final product = await BillingService.instance.loadProProduct();
    if (product == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Google Play subscription is not available yet'),
        ),
      );
      return;
    }
    await BillingService.instance.buy(product);
  }
}
