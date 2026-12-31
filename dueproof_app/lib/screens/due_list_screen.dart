import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app_state.dart';
import '../l10n/app_labels.dart';
import '../models/due.dart';
import '../services/whatsapp_service.dart';

class DueListScreen extends StatefulWidget {
  const DueListScreen({
    super.key,
    required this.state,
    required this.labels,
  });

  final DueProofState state;
  final AppLabels labels;

  @override
  State<DueListScreen> createState() => _DueListScreenState();
}

class _DueListScreenState extends State<DueListScreen> {
  String filter = 'due';
  String search = '';
  final whatsapp = WhatsAppService();

  List<Due> get filtered {
    final now = DateTime.now();
    return widget.state.dues.where((due) {
      final matchesSearch =
          due.partyName.toLowerCase().contains(search.toLowerCase()) ||
          due.phone.contains(search);
      if (!matchesSearch) return false;
      if (filter == 'paid') return due.status == DueStatus.paid;
      if (filter == 'upcoming') {
        return due.status == DueStatus.due &&
            due.dueDate.isAfter(DateTime(now.year, now.month, now.day));
      }
      return due.status == DueStatus.due &&
          !due.dueDate.isAfter(DateTime(now.year, now.month, now.day));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final labels = widget.labels;
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              labels.get('remindToday'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: (value) => setState(() => search = value),
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(
                hintText: labels.get('search'),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                _FilterChip(
                  text: labels.get('overdue'),
                  selected: filter == 'due',
                  color: const Color(0xFFB42318),
                  onTap: () => setState(() => filter = 'due'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  text: labels.get('upcoming'),
                  selected: filter == 'upcoming',
                  color: const Color(0xFFB45309),
                  onTap: () => setState(() => filter = 'upcoming'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  text: labels.get('paid'),
                  selected: filter == 'paid',
                  color: const Color(0xFF16794A),
                  onTap: () => setState(() => filter = 'paid'),
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      labels.get('noDues'),
                      style: const TextStyle(fontSize: 18),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final due = filtered[index];
                      return _DueCard(
                        due: due,
                        labels: labels,
                        shopName: widget.state.shopName,
                        upiId: widget.state.upiId,
                        qrPath: widget.state.qrImagePath,
                        onPaid: () => _markPaid(due),
                        onPartial: () => _partialPayment(due),
                        onWhatsApp: () => _openWhatsApp(due),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _markPaid(Due due) async {
    final previous = await widget.state.markPaid(due.id!);
    if (!mounted || previous == null) return;
    final confirmation = widget.state.language == 'en'
        ? '${due.partyName}: ₹${due.amount.toStringAsFixed(due.amount.roundToDouble() == due.amount ? 0 : 2)} received.'
        : widget.state.language == 'mr'
        ? '${due.partyName} चे ₹${due.amount.toStringAsFixed(due.amount.roundToDouble() == due.amount ? 0 : 2)} मिळाले.'
        : '${due.partyName} जी का ₹${due.amount.toStringAsFixed(due.amount.roundToDouble() == due.amount ? 0 : 2)} जमा हो गया';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        content: Text(confirmation, style: const TextStyle(fontSize: 16)),
        action: SnackBarAction(
          label: widget.labels.get('undo'),
          onPressed: () => widget.state.undoPaid(due.id!, previous),
        ),
      ),
    );
  }

  Future<void> _partialPayment(Due due) async {
    final controller = TextEditingController();
    final result = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.labels.get('partial')),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            prefixText: '₹ ',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.labels.get('undo')),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(controller.text.trim());
              Navigator.pop(context, amount);
            },
            child: Text(widget.labels.get('save')),
          ),
        ],
      ),
    );
    if (result != null && result > 0) {
      await widget.state.partialPayment(due.id!, result);
    }
  }

  Future<void> _openWhatsApp(Due due) async {
    final date = DateFormat('dd MMM yyyy').format(due.dueDate);
    final message = whatsapp.reminderMessage(
      language: widget.state.language,
      partyName: due.partyName,
      amount: due.remainingAmount,
      dueDate: date,
      shopName: widget.state.shopName,
      upiId: widget.state.upiId,
    );
    if (widget.state.qrImagePath != null) {
      await whatsapp.shareQrImage(widget.state.qrImagePath!, message);
    } else {
      await whatsapp.openWhatsApp(phone: due.phone, message: message);
    }
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.text,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SizedBox(
        height: 48,
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            backgroundColor: selected ? color : Colors.white,
            foregroundColor: selected ? Colors.white : color,
            side: BorderSide(color: color, width: 2),
            padding: EdgeInsets.zero,
          ),
          child: FittedBox(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w800))),
        ),
      ),
    );
  }
}

class _DueCard extends StatelessWidget {
  const _DueCard({
    required this.due,
    required this.labels,
    required this.shopName,
    required this.upiId,
    required this.qrPath,
    required this.onPaid,
    required this.onPartial,
    required this.onWhatsApp,
  });

  final Due due;
  final AppLabels labels;
  final String shopName;
  final String upiId;
  final String? qrPath;
  final VoidCallback onPaid;
  final VoidCallback onPartial;
  final VoidCallback onWhatsApp;

  @override
  Widget build(BuildContext context) {
    final statusColor = due.status == DueStatus.paid
        ? const Color(0xFF16794A)
        : due.dueDate.isBefore(DateTime.now())
        ? const Color(0xFFB42318)
        : const Color(0xFFB45309);
    final amount = due.remainingAmount;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE7E3D8)),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 8, color: statusColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      due.partyName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${amount.toStringAsFixed(amount.roundToDouble() == amount ? 0 : 2)}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: statusColor,
                      ),
                    ),
                    Text(
                      DateFormat('dd MMM yyyy').format(due.dueDate),
                      style: const TextStyle(fontSize: 15),
                    ),
                    if (due.paidAmount > 0 &&
                        due.status == DueStatus.due)
                      TextButton(
                        onPressed: onPartial,
                        child: Text(labels.get('partial')),
                      ),
                    if (due.status == DueStatus.due) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 56,
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: onWhatsApp,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF171717),
                            side: const BorderSide(
                              color: Color(0xFF16794A),
                              width: 2,
                            ),
                          ),
                          child: Text(
                            labels.get('whatsapp'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 56,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: onPaid,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF16794A),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            labels.get('markPaid'),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
