import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expiry_item.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import 'scan_screen.dart';
import 'add_item_screen.dart';
import 'paywall_screen.dart';

class DashboardScreen extends StatefulWidget {
  final StorageService storage;
  final NotificationService notifications;
  final bool isPro;

  const DashboardScreen({
    super.key,
    required this.storage,
    required this.notifications,
    required this.isPro,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<ExpiryItem> _items = [];
  ItemCategory? _filterCategory;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  void _loadItems() {
    setState(() {
      _items = _filterCategory == null
          ? widget.storage.getAllItems()
          : widget.storage.getItemsByCategory(_filterCategory!);
    });
  }

  Future<void> _onScanPressed() async {
    if (!widget.isPro && widget.storage.isAtFreeLimit) {
      _showPaywall();
      return;
    }

    final result = await Navigator.push<ExpiryItem>(
      context,
      MaterialPageRoute(
        builder: (_) => ScanScreen(storage: widget.storage),
      ),
    );

    if (result != null) {
      await widget.storage.addItem(result);
      await widget.notifications.scheduleExpiryAlert(result);
      _loadItems();
    }
  }

  Future<void> _onAddManualPressed() async {
    if (!widget.isPro && widget.storage.isAtFreeLimit) {
      _showPaywall();
      return;
    }

    final result = await Navigator.push<ExpiryItem>(
      context,
      MaterialPageRoute(
        builder: (_) => AddItemScreen(),
      ),
    );

    if (result != null) {
      await widget.storage.addItem(result);
      await widget.notifications.scheduleExpiryAlert(result);
      _loadItems();
    }
  }

  void _showPaywall() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PaywallScreen()),
    );
  }

  Future<void> _deleteItem(ExpiryItem item) async {
    await widget.notifications.cancelAlert(item.id);
    await widget.storage.deleteItem(item.id);
    _loadItems();
  }

  @override
  Widget build(BuildContext context) {
    final expired = _items.where((i) => i.status == ExpiryStatus.expired).toList();
    final critical = _items.where((i) => i.status == ExpiryStatus.critical).toList();
    final warning = _items.where((i) => i.status == ExpiryStatus.warning).toList();
    final safe = _items.where((i) => i.status == ExpiryStatus.safe).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F0F14),
        elevation: 0,
        title: const Text(
          'ExpiryPulse',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (!widget.isPro)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton(
                onPressed: _showPaywall,
                child: const Text(
                  'PRO',
                  style: TextStyle(
                    color: Color(0xFFFFD700),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              '${widget.storage.itemCount}${widget.isPro ? '' : '/10'}',
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCategoryFilter(),
          Expanded(
            child: _items.isEmpty
                ? _buildEmptyState()
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      if (expired.isNotEmpty) ...[
                        _buildSectionHeader('Expired', Colors.red.shade400),
                        ...expired.map(_buildItemCard),
                      ],
                      if (critical.isNotEmpty) ...[
                        _buildSectionHeader('Expiring Today', Colors.orange),
                        ...critical.map(_buildItemCard),
                      ],
                      if (warning.isNotEmpty) ...[
                        _buildSectionHeader('This Week', Colors.yellow.shade600),
                        ...warning.map(_buildItemCard),
                      ],
                      if (safe.isNotEmpty) ...[
                        _buildSectionHeader('Safe', Colors.green.shade400),
                        ...safe.map(_buildItemCard),
                      ],
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'manual',
            onPressed: _onAddManualPressed,
            backgroundColor: const Color(0xFF1E1E2E),
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text('Manual', style: TextStyle(color: Colors.white)),
          ),
          const SizedBox(width: 12),
          FloatingActionButton.extended(
            heroTag: 'scan',
            onPressed: _onScanPressed,
            backgroundColor: const Color(0xFF6C63FF),
            icon: const Icon(Icons.camera_alt, color: Colors.white),
            label: const Text('Scan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _filterChip('All', null),
          const SizedBox(width: 8),
          ...ItemCategory.values.map(
            (c) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _filterChip('${c.emoji} ${c.label}', c),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, ItemCategory? category) {
    final selected = _filterCategory == category;
    return GestureDetector(
      onTap: () => setState(() {
        _filterCategory = category;
        _loadItems();
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF6C63FF) : const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? const Color(0xFF6C63FF) : Colors.grey.shade800,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.grey.shade400,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(ExpiryItem item) {
    final color = _statusColor(item.status);
    final dateStr = DateFormat('MMM d, yyyy').format(item.expiryDate);
    final daysText = _daysText(item);

    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.red.shade700,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1E1E2E),
            title: const Text('Delete Item', style: TextStyle(color: Colors.white)),
            content: Text(
              'Remove "${item.name}" from tracking?',
              style: const TextStyle(color: Colors.grey),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Delete', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => _deleteItem(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Text(item.category.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dateStr,
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withOpacity(0.4)),
                  ),
                  child: Text(
                    daysText,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (item.price != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '\$${item.price!.toStringAsFixed(2)}/mo',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(ExpiryStatus status) {
    switch (status) {
      case ExpiryStatus.expired:
        return Colors.red.shade400;
      case ExpiryStatus.critical:
        return Colors.orange;
      case ExpiryStatus.warning:
        return Colors.yellow.shade600;
      case ExpiryStatus.safe:
        return Colors.green.shade400;
    }
  }

  String _daysText(ExpiryItem item) {
    final days = item.daysUntilExpiry;
    if (days < 0) return 'Expired';
    if (days == 0) return 'Today';
    if (days == 1) return '1 day';
    return '$days days';
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📦', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          const Text(
            'Nothing tracked yet',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Scan a label or add an item manually\nto start tracking expiry dates.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
