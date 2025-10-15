class User {
  final String id;
  final String firstName;
  final String lastName;
  final String username;
  final String role;
  final String profileImage;
  final String? phone;
  final bool isActive;
  final DateTime? lastLoginAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.role,
    required this.profileImage,
    this.phone,
    required this.isActive,
    this.lastLoginAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      username: json['username'],
      role: json['role'],
      profileImage: json['profile_image'] ?? '',
      phone: json['phone'],
      isActive: json['is_active'] ?? true,
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.parse(json['last_login_at'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'username': username,
      'role': role,
      'profile_image': profileImage,
      'phone': phone,
      'is_active': isActive,
      'last_login_at': lastLoginAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class SystemItem {
  final String id;
  final String name;
  final String type;
  final String? unit;
  final String? icon;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  SystemItem({
    required this.id,
    required this.name,
    required this.type,
    this.unit,
    this.icon,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SystemItem.fromJson(Map<String, dynamic> json) {
    return SystemItem(
      id: json['id'].toString(),
      name: json['name'],
      type: json['type'],
      unit: json['unit'],
      icon: json['icon'],
      isActive: json['is_active'] ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'unit': unit,
      'icon': icon,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class Unit {
  final String id;
  final String name;
  final String unitType;
  final double toBaseFactor;
  final String baseUnit;
  final String symbol;
  final bool isActive;
  final DateTime createdAt;

  Unit({
    required this.id,
    required this.name,
    required this.unitType,
    required this.toBaseFactor,
    required this.baseUnit,
    required this.symbol,
    required this.isActive,
    required this.createdAt,
  });

  factory Unit.fromJson(Map<String, dynamic> json) {
    return Unit(
      id: json['id'].toString(),
      name: json['unit_name'],
      unitType: json['unit_type'],
      toBaseFactor: (json['to_base_factor'] is int)
          ? json['to_base_factor'].toDouble()
          : json['to_base_factor'] ?? 1.0,
      baseUnit: json['base_unit'],
      symbol: json['symbol'],
      isActive: json['is_active'] ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'unit_name': name,
      'unit_type': unitType,
      'to_base_factor': toBaseFactor,
      'base_unit': baseUnit,
      'symbol': symbol,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class Recipe {
  final String id;
  final String productId;
  final String recipeName;
  final double yieldQuantity;
  final String yieldUnit;
  final int? preparationTime;
  final String? notes;
  final bool isActive;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<RecipeIngredient> ingredients;

  Recipe({
    required this.id,
    required this.productId,
    required this.recipeName,
    required this.yieldQuantity,
    required this.yieldUnit,
    this.preparationTime,
    this.notes,
    required this.isActive,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    required this.ingredients,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    List<RecipeIngredient> ingredientsList = [];
    if (json['ingredients'] != null) {
      ingredientsList = (json['ingredients'] as List)
          .map((i) => RecipeIngredient.fromJson(i))
          .toList();
    }

    return Recipe(
      id: json['id'].toString(),
      productId: json['product_id'].toString(),
      recipeName: json['recipe_name'],
      yieldQuantity: (json['yield_quantity'] is int)
          ? json['yield_quantity'].toDouble()
          : json['yield_quantity'] ?? 0.0,
      yieldUnit: json['yield_unit'],
      preparationTime:
          json['preparation_time'] is int ? json['preparation_time'] : null,
      notes: json['notes'],
      isActive: json['is_active'] ?? true,
      createdBy: json['created_by'].toString(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
      ingredients: ingredientsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'recipe_name': recipeName,
      'yield_quantity': yieldQuantity,
      'yield_unit': yieldUnit,
      'preparation_time': preparationTime,
      'notes': notes,
      'is_active': isActive,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'ingredients': ingredients.map((i) => i.toJson()).toList(),
    };
  }
}

class RecipeIngredient {
  final String id;
  final String recipeId;
  final String ingredientId;
  final double quantity;
  final String unitId;
  final int orderIndex;
  final String? notes;
  final SystemItem ingredient;
  final Unit unit;

  RecipeIngredient({
    required this.id,
    required this.recipeId,
    required this.ingredientId,
    required this.quantity,
    required this.unitId,
    required this.orderIndex,
    this.notes,
    required this.ingredient,
    required this.unit,
  });

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      id: json['id'].toString(),
      recipeId: json['recipe_id'].toString(),
      ingredientId: json['ingredient_id'].toString(),
      quantity: (json['quantity'] is int)
          ? json['quantity'].toDouble()
          : json['quantity'] ?? 0.0,
      unitId: json['unit_id'].toString(),
      orderIndex: json['order_index'] ?? 0,
      notes: json['notes'],
      ingredient: SystemItem.fromJson(json['ingredient']),
      unit: Unit.fromJson(json['unit']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'recipe_id': recipeId,
      'ingredient_id': ingredientId,
      'quantity': quantity,
      'unit_id': unitId,
      'order_index': orderIndex,
      'notes': notes,
      'ingredient': ingredient.toJson(),
      'unit': unit.toJson(),
    };
  }
}

class Price {
  final String id;
  final String productId;
  final String priceType;
  final double price;
  final DateTime effectiveFrom;
  final DateTime? effectiveUntil;
  final bool isActive;
  final String createdBy;
  final DateTime createdAt;

  Price({
    required this.id,
    required this.productId,
    required this.priceType,
    required this.price,
    required this.effectiveFrom,
    this.effectiveUntil,
    required this.isActive,
    required this.createdBy,
    required this.createdAt,
  });

  factory Price.fromJson(Map<String, dynamic> json) {
    return Price(
      id: json['id'].toString(),
      productId: json['product_id'].toString(),
      priceType: json['price_type'],
      price: (json['price'] is int)
          ? json['price'].toDouble()
          : json['price'] ?? 0.0,
      effectiveFrom: json['effective_from'] != null
          ? DateTime.parse(json['effective_from'])
          : DateTime.now(),
      effectiveUntil: json['effective_until'] != null
          ? DateTime.parse(json['effective_until'])
          : null,
      isActive: json['is_active'] ?? true,
      createdBy: json['created_by'].toString(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'price_type': priceType,
      'price': price,
      'effective_from': effectiveFrom.toIso8601String(),
      'effective_until': effectiveUntil?.toIso8601String(),
      'is_active': isActive,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class DistributionRoute {
  final String id;
  final String routeName;
  final String driverId;
  final String vehiclePlate;
  final String status;
  final DateTime startTime;
  final DateTime? estimatedEndTime;
  final DateTime? actualEndTime;
  final DateTime createdAt;
  final List<DistributionStop> stops;

  DistributionRoute({
    required this.id,
    required this.routeName,
    required this.driverId,
    required this.vehiclePlate,
    required this.status,
    required this.startTime,
    this.estimatedEndTime,
    this.actualEndTime,
    required this.createdAt,
    required this.stops,
  });

  factory DistributionRoute.fromJson(Map<String, dynamic> json) {
    List<DistributionStop> stopsList = [];
    if (json['stops'] != null) {
      stopsList = (json['stops'] as List)
          .map((s) => DistributionStop.fromJson(s))
          .toList();
    }

    return DistributionRoute(
      id: json['id'].toString(),
      routeName: json['route_name'],
      driverId: json['driver_id'].toString(),
      vehiclePlate: json['vehicle_plate'],
      status: json['status'],
      startTime: json['start_time'] != null
          ? DateTime.parse(json['start_time'])
          : DateTime.now(),
      estimatedEndTime: json['estimated_end_time'] != null
          ? DateTime.parse(json['estimated_end_time'])
          : null,
      actualEndTime: json['actual_end_time'] != null
          ? DateTime.parse(json['actual_end_time'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      stops: stopsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'route_name': routeName,
      'driver_id': driverId,
      'vehicle_plate': vehiclePlate,
      'status': status,
      'start_time': startTime.toIso8601String(),
      'estimated_end_time': estimatedEndTime?.toIso8601String(),
      'actual_end_time': actualEndTime?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'stops': stops.map((s) => s.toJson()).toList(),
    };
  }
}

class DistributionLocation {
  final String id;
  final String name;
  final String address;
  final String phone;
  final String contactPerson;
  final double? latitude;
  final double? longitude;
  final bool isActive;
  final DateTime createdAt;

  DistributionLocation({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.contactPerson,
    this.latitude,
    this.longitude,
    required this.isActive,
    required this.createdAt,
  });

  factory DistributionLocation.fromJson(Map<String, dynamic> json) {
    return DistributionLocation(
      id: json['id'].toString(),
      name: json['name'],
      address: json['address'],
      phone: json['phone'],
      contactPerson: json['contact_person'],
      latitude: json['latitude'] is int
          ? json['latitude'].toDouble()
          : json['latitude'],
      longitude: json['longitude'] is int
          ? json['longitude'].toDouble()
          : json['longitude'],
      isActive: json['is_active'] ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'contact_person': contactPerson,
      'latitude': latitude,
      'longitude': longitude,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class DistributionStop {
  final String id;
  final String routeId;
  final String locationId;
  final int stopOrder;
  final String status;
  final List<dynamic> items;
  final DateTime? deliveredAt;
  final String? notes;
  final DistributionLocation location;

  DistributionStop({
    required this.id,
    required this.routeId,
    required this.locationId,
    required this.stopOrder,
    required this.status,
    required this.items,
    this.deliveredAt,
    this.notes,
    required this.location,
  });

  factory DistributionStop.fromJson(Map<String, dynamic> json) {
    return DistributionStop(
      id: json['id'].toString(),
      routeId: json['route_id'].toString(),
      locationId: json['location_id'].toString(),
      stopOrder: json['stop_order'] ?? 0,
      status: json['status'],
      items: json['items'] ?? [],
      deliveredAt: json['delivered_at'] != null
          ? DateTime.parse(json['delivered_at'])
          : null,
      notes: json['notes'],
      location: DistributionLocation.fromJson(json['location']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'route_id': routeId,
      'location_id': locationId,
      'stop_order': stopOrder,
      'status': status,
      'items': items,
      'delivered_at': deliveredAt?.toIso8601String(),
      'notes': notes,
      'location': location.toJson(),
    };
  }
}

enum DistributionStatus { planned, inProgress, completed, delayed }

class ShopDebt {
  final String id;
  final String locationId;
  final String shopName;
  final double amount;
  final double paidAmount;
  final String status;
  final DateTime dueDate;
  final DateTime? lastPaymentDate;
  final DateTime createdAt;

  ShopDebt({
    required this.id,
    required this.locationId,
    required this.shopName,
    required this.amount,
    required this.paidAmount,
    required this.status,
    required this.dueDate,
    this.lastPaymentDate,
    required this.createdAt,
  });

  factory ShopDebt.fromJson(Map<String, dynamic> json) {
    return ShopDebt(
      id: json['id'].toString(),
      locationId: json['location_id'].toString(),
      shopName: json['location']['name'], // Assuming location is included
      amount: (json['amount'] is int)
          ? json['amount'].toDouble()
          : json['amount'] ?? 0.0,
      paidAmount: (json['paid_amount'] is int)
          ? json['paid_amount'].toDouble()
          : json['paid_amount'] ?? 0.0,
      status: json['status'],
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'])
          : DateTime.now(),
      lastPaymentDate: json['last_payment_date'] != null
          ? DateTime.parse(json['last_payment_date'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'location_id': locationId,
      'amount': amount,
      'paid_amount': paidAmount,
      'status': status,
      'due_date': dueDate.toIso8601String(),
      'last_payment_date': lastPaymentDate?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class DebtPayment {
  final String id;
  final String debtId;
  final double amount;
  final String paymentMethod;
  final String receivedBy;
  final DateTime paymentDate;
  final String? notes;

  DebtPayment({
    required this.id,
    required this.debtId,
    required this.amount,
    required this.paymentMethod,
    required this.receivedBy,
    required this.paymentDate,
    this.notes,
  });

  factory DebtPayment.fromJson(Map<String, dynamic> json) {
    return DebtPayment(
      id: json['id'].toString(),
      debtId: json['debt_id'].toString(),
      amount: (json['amount'] is int)
          ? json['amount'].toDouble()
          : json['amount'] ?? 0.0,
      paymentMethod: json['payment_method'],
      receivedBy: json['received_by'].toString(),
      paymentDate: json['payment_date'] != null
          ? DateTime.parse(json['payment_date'])
          : DateTime.now(),
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'debt_id': debtId,
      'amount': amount,
      'payment_method': paymentMethod,
      'received_by': receivedBy,
      'payment_date': paymentDate.toIso8601String(),
      'notes': notes,
    };
  }
}

class Transaction {
  final String id;
  final String type;
  final String category;
  final double amount;
  final String? description;
  final String? referenceId;
  final String? createdBy;
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.type,
    required this.category,
    required this.amount,
    this.description,
    this.referenceId,
    this.createdBy,
    required this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'].toString(),
      type: json['type'],
      category: json['category'],
      amount: (json['amount'] is int)
          ? json['amount'].toDouble()
          : json['amount'] ?? 0.0,
      description: json['description'],
      referenceId: json['reference_id']?.toString(),
      createdBy: json['creator'] != null ? json['creator']['username'] : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'category': category,
      'amount': amount,
      'description': description,
      'reference_id': referenceId,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class StockItem {
  final String id;
  final String name;
  final String category;
  final double currentQuantity;
  final String unit;
  final double minQuantity;
  final double unitCost;
  final String? icon;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  StockItem({
    required this.id,
    required this.name,
    required this.category,
    required this.currentQuantity,
    required this.unit,
    required this.minQuantity,
    required this.unitCost,
    this.icon,
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StockItem.fromJson(Map<String, dynamic> json) {
    return StockItem(
      id: json['id'].toString(),
      name: json['name'],
      category: json['category'],
      currentQuantity: (json['currentQuantity'] is int)
          ? json['currentQuantity'].toDouble()
          : (json['current_quantity'] is int)
              ? json['current_quantity'].toDouble()
              : json['currentQuantity'] ?? json['current_quantity'] ?? 0.0,
      unit: json['unit'] ?? '',
      minQuantity: (json['minQuantity'] is int)
          ? json['minQuantity'].toDouble()
          : (json['min_quantity'] is int)
              ? json['min_quantity'].toDouble()
              : json['minQuantity'] ?? json['min_quantity'] ?? 0.0,
      unitCost: (json['unitCost'] is int)
          ? json['unitCost'].toDouble()
          : (json['unit_cost'] is int)
              ? json['unit_cost'].toDouble()
              : json['unitCost'] ?? json['unit_cost'] ?? 0.0,
      icon: json['icon'],
      imageUrl: json['imageUrl'] ?? json['image_url'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : json['created_at'] != null
              ? DateTime.parse(json['created_at'])
              : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : json['updated_at'] != null
              ? DateTime.parse(json['updated_at'])
              : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'current_quantity': currentQuantity,
      'unit': unit,
      'min_quantity': minQuantity,
      'unit_cost': unitCost,
      'icon': icon,
      'image_url': imageUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class ProductionPlan {
  final String id;
  final String productId;
  final double quantity;
  final double? producedQuantity;
  final String status;
  final dynamic reservedItems;
  final String createdBy;
  final DateTime createdAt;
  final String? startedBy;
  final DateTime? startedAt;
  final String? completedBy;
  final DateTime? completedAt;

  ProductionPlan({
    required this.id,
    required this.productId,
    required this.quantity,
    this.producedQuantity,
    required this.status,
    required this.reservedItems,
    required this.createdBy,
    required this.createdAt,
    this.startedBy,
    this.startedAt,
    this.completedBy,
    this.completedAt,
  });

  factory ProductionPlan.fromJson(Map<String, dynamic> json) {
    return ProductionPlan(
      id: json['id'].toString(),
      productId: json['productId']?.toString() ?? json['product_id'].toString(),
      quantity: (json['quantity'] is int)
          ? json['quantity'].toDouble()
          : (json['quantity'] is String)
              ? double.tryParse(json['quantity']) ?? 0.0
              : json['quantity'] ?? 0.0,
      producedQuantity: json['producedQuantity'] is int
          ? json['producedQuantity'].toDouble()
          : (json['produced_quantity'] is int)
              ? json['produced_quantity'].toDouble()
              : json['producedQuantity'] ?? json['produced_quantity'],
      status: json['status'],
      reservedItems: json['reservedItems'] ?? json['reserved_items'],
      createdBy: json['createdBy']?.toString() ?? json['created_by'].toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : json['created_at'] != null
              ? DateTime.parse(json['created_at'])
              : DateTime.now(),
      startedBy:
          json['startedBy']?.toString() ?? json['started_by']?.toString(),
      startedAt: json['startedAt'] != null
          ? DateTime.parse(json['startedAt'])
          : json['started_at'] != null
              ? DateTime.parse(json['started_at'])
              : null,
      completedBy:
          json['completedBy']?.toString() ?? json['completed_by']?.toString(),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : json['completed_at'] != null
              ? DateTime.parse(json['completed_at'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'quantity': quantity,
      'produced_quantity': producedQuantity,
      'status': status,
      'reserved_items': reservedItems,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'started_by': startedBy,
      'started_at': startedAt?.toIso8601String(),
      'completed_by': completedBy,
      'completed_at': completedAt?.toIso8601String(),
    };
  }
}

class ProductionPlanHistory {
  final String id;
  final String planId;
  final String previousStatus;
  final String newStatus;
  final String changedBy;
  final DateTime changedAt;
  final String? notes;

  ProductionPlanHistory({
    required this.id,
    required this.planId,
    required this.previousStatus,
    required this.newStatus,
    required this.changedBy,
    required this.changedAt,
    this.notes,
  });

  factory ProductionPlanHistory.fromJson(Map<String, dynamic> json) {
    return ProductionPlanHistory(
      id: json['id'].toString(),
      planId: json['planId']?.toString() ?? json['plan_id'].toString(),
      previousStatus: json['previousStatus'] ?? json['previous_status'],
      newStatus: json['newStatus'] ?? json['new_status'],
      changedBy: json['changer'] != null
          ? json['changer']['username']
          : json['changedBy'] ?? '', // Handle both formats
      changedAt: json['changedAt'] != null
          ? DateTime.parse(json['changedAt'])
          : json['changed_at'] != null
              ? DateTime.parse(json['changed_at'])
              : DateTime.now(),
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plan_id': planId,
      'previous_status': previousStatus,
      'new_status': newStatus,
      'changed_by': changedBy,
      'changed_at': changedAt.toIso8601String(),
      'notes': notes,
    };
  }
}

class StockMovement {
  final String id;
  final String stockItemId;
  final String? lotId;
  final String movementType;
  final double quantity;
  final String referenceType;
  final String? referenceId;
  final String performedBy;
  final String? notes;
  final DateTime createdAt;

  StockMovement({
    required this.id,
    required this.stockItemId,
    this.lotId,
    required this.movementType,
    required this.quantity,
    required this.referenceType,
    this.referenceId,
    required this.performedBy,
    this.notes,
    required this.createdAt,
  });

  factory StockMovement.fromJson(Map<String, dynamic> json) {
    return StockMovement(
      id: json['id'].toString(),
      stockItemId: json['stock_item_id'].toString(),
      lotId: json['lot_id']?.toString(),
      movementType: json['movement_type'],
      quantity: (json['quantity'] is int)
          ? json['quantity'].toDouble()
          : json['quantity'] ?? 0.0,
      referenceType: json['reference_type'],
      referenceId: json['reference_id']?.toString(),
      performedBy: json['performer']
          ['username'], // Assuming performer is included
      notes: json['notes'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stock_item_id': stockItemId,
      'lot_id': lotId,
      'movement_type': movementType,
      'quantity': quantity,
      'reference_type': referenceType,
      'reference_id': referenceId,
      'performed_by': performedBy,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class Invoice {
  final String id;
  final String invoiceNumber;
  final String saleId;
  final String cashierId;
  final double totalAmount;
  final String paymentMethod;
  final String status;
  final DateTime? refundedAt;
  final String? refundedBy;
  final DateTime createdAt;

  Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.saleId,
    required this.cashierId,
    required this.totalAmount,
    required this.paymentMethod,
    required this.status,
    this.refundedAt,
    this.refundedBy,
    required this.createdAt,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: json['id'].toString(),
      invoiceNumber: json['invoice_number'],
      saleId: json['sale_id'].toString(),
      cashierId: json['cashier_id'].toString(),
      totalAmount: (json['total_amount'] is int)
          ? json['total_amount'].toDouble()
          : json['total_amount'] ?? 0.0,
      paymentMethod: json['payment_method'],
      status: json['status'],
      refundedAt: json['refunded_at'] != null
          ? DateTime.parse(json['refunded_at'])
          : null,
      refundedBy:
          json['refunder'] != null ? json['refunder']['username'] : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoice_number': invoiceNumber,
      'sale_id': saleId,
      'cashier_id': cashierId,
      'total_amount': totalAmount,
      'payment_method': paymentMethod,
      'status': status,
      'refunded_at': refundedAt?.toIso8601String(),
      'refunded_by': refundedBy,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class SaleItem {
  final String id;
  final String saleId;
  final String productId;
  final double quantity;
  final double unitPrice;
  final double totalPrice;

  SaleItem({
    required this.id,
    required this.saleId,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory SaleItem.fromJson(Map<String, dynamic> json) {
    return SaleItem(
      id: json['id'].toString(),
      saleId: json['sale_id'].toString(),
      productId: json['product_id'].toString(),
      quantity: (json['quantity'] is int)
          ? json['quantity'].toDouble()
          : json['quantity'] ?? 0.0,
      unitPrice: (json['unit_price'] is int)
          ? json['unit_price'].toDouble()
          : json['unit_price'] ?? 0.0,
      totalPrice: (json['total_price'] is int)
          ? json['total_price'].toDouble()
          : json['total_price'] ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sale_id': saleId,
      'product_id': productId,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_price': totalPrice,
    };
  }
}

class Product {
  final String id;
  final String name;
  final String category;
  final String? icon;
  final String? imageUrl;
  final double basePrice;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.name,
    required this.category,
    this.icon,
    this.imageUrl,
    required this.basePrice,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'].toString(),
      name: json['name'],
      category: json['category'],
      icon: json['icon'],
      imageUrl: json['image_url'],
      basePrice: (json['base_price'] is int)
          ? json['base_price'].toDouble()
          : json['base_price'] ?? 0.0,
      isActive: json['is_active'] ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'icon': icon,
      'image_url': imageUrl,
      'base_price': basePrice,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class Employee {
  final String id;
  final String? userId;
  final String firstName;
  final String lastName;
  final String? phone;
  final String role;
  final bool isActive;
  final DateTime hiredAt;
  final DateTime createdAt;

  Employee({
    required this.id,
    this.userId,
    required this.firstName,
    required this.lastName,
    this.phone,
    required this.role,
    required this.isActive,
    required this.hiredAt,
    required this.createdAt,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'].toString(),
      userId: json['user_id']?.toString(),
      firstName: json['first_name'],
      lastName: json['last_name'],
      phone: json['phone'],
      role: json['role'],
      isActive: json['is_active'] ?? true,
      hiredAt: json['hired_at'] != null
          ? DateTime.parse(json['hired_at'])
          : DateTime.now(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      'role': role,
      'is_active': isActive,
      'hired_at': hiredAt.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}

enum StopStatus { pending, inProgress, completed, skipped }

// ... existing code ...

// Add the missing models from models_new.dart

class UnitConversion {
  final String id;
  final String fromUnitId;
  final String toUnitId;
  final double conversionFactor;
  final DateTime createdAt;

  UnitConversion({
    required this.id,
    required this.fromUnitId,
    required this.toUnitId,
    required this.conversionFactor,
    required this.createdAt,
  });

  factory UnitConversion.fromJson(Map<String, dynamic> json) {
    return UnitConversion(
      id: json['id'].toString(),
      fromUnitId: json['from_unit_id'].toString(),
      toUnitId: json['to_unit_id'].toString(),
      conversionFactor: (json['conversion_factor'] is int)
          ? json['conversion_factor'].toDouble()
          : json['conversion_factor'] ?? 1.0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'from_unit_id': fromUnitId,
      'to_unit_id': toUnitId,
      'conversion_factor': conversionFactor,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class UserRole {
  final String id;
  final String roleName;
  final List<String> permissions;
  final DateTime createdAt;

  UserRole({
    required this.id,
    required this.roleName,
    required this.permissions,
    required this.createdAt,
  });

  factory UserRole.fromJson(Map<String, dynamic> json) {
    List<String> permissionsList = [];
    if (json['permissions'] != null) {
      permissionsList = (json['permissions'] as List).cast<String>();
    }

    return UserRole(
      id: json['id'].toString(),
      roleName: json['role_name'],
      permissions: permissionsList,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'role_name': roleName,
      'permissions': permissions,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
