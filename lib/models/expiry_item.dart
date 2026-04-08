import 'package:hive/hive.dart';

part 'expiry_item.g.dart';

@HiveType(typeId: 0)
enum ItemCategory {
  @HiveField(0)
  food,

  @HiveField(1)
  subscription,

  @HiveField(2)
  document,
}

extension ItemCategoryExtension on ItemCategory {
  String get label {
    switch (this) {
      case ItemCategory.food:
        return 'Food';
      case ItemCategory.subscription:
        return 'Subscription';
      case ItemCategory.document:
        return 'Document';
    }
  }

  String get emoji {
    switch (this) {
      case ItemCategory.food:
        return '🍎';
      case ItemCategory.subscription:
        return '📱';
      case ItemCategory.document:
        return '📄';
    }
  }

  /// Days before expiry to send alert
  int get alertDaysBeforeExpiry {
    switch (this) {
      case ItemCategory.food:
        return 1;
      case ItemCategory.subscription:
        return 2;
      case ItemCategory.document:
        return 90; // 3 months
    }
  }
}

@HiveType(typeId: 1)
class ExpiryItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  DateTime expiryDate;

  @HiveField(3)
  ItemCategory category;

  @HiveField(4)
  double? price; // For subscriptions

  @HiveField(5)
  String? notes;

  @HiveField(6)
  DateTime createdAt;

  ExpiryItem({
    required this.id,
    required this.name,
    required this.expiryDate,
    required this.category,
    this.price,
    this.notes,
    required this.createdAt,
  });

  ExpiryStatus get status {
    final now = DateTime.now();
    final difference = expiryDate.difference(now);

    if (difference.isNegative) return ExpiryStatus.expired;
    if (difference.inHours < 24) return ExpiryStatus.critical;
    if (difference.inDays <= 7) return ExpiryStatus.warning;
    return ExpiryStatus.safe;
  }

  int get daysUntilExpiry {
    return expiryDate.difference(DateTime.now()).inDays;
  }
}

enum ExpiryStatus { expired, critical, warning, safe }
