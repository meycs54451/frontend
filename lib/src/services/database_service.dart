import 'dart:convert';
import 'package:logging/logging.dart';
import '../models/models.dart';
import 'api_client.dart';
import 'api_error_handler.dart';

// Create a logger instance
final Logger _logger = Logger('DatabaseService');

class DatabaseService {
  static final ApiClient _apiClient = ApiClient();

  // Users
  static Future<List<User>> getUsers() async {
    try {
      final response = await _apiClient.get('/users');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => User.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load users');
      }
    } catch (e) {
      _logger.severe('Error fetching users: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> addUser(User user) async {
    try {
      final response = await _apiClient.post(
        '/users',
        body: {
          'first_name': user.firstName,
          'last_name': user.lastName,
          'username': user.username,
          'role': user.role,
          'profile_image': user.profileImage,
        },
      );
      if (response.statusCode != 201) {
        throw Exception('Failed to add user');
      }
    } catch (e) {
      _logger.severe('Error adding user: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> updateUser(User user) async {
    try {
      final response = await _apiClient.put(
        '/users/${user.id}',
        body: {
          'first_name': user.firstName,
          'last_name': user.lastName,
          'username': user.username,
          'role': user.role,
          'profile_image': user.profileImage,
        },
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update user');
      }
    } catch (e) {
      _logger.severe('Error updating user: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> deleteUser(String userId) async {
    try {
      final response = await _apiClient.delete('/users/$userId');
      if (response.statusCode != 200) {
        throw Exception('Failed to delete user');
      }
    } catch (e) {
      _logger.severe('Error deleting user: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<User?> loginUser(String username, String password) async {
    try {
      final response = await _apiClient.post(
        '/auth/login',
        body: {
          'username': username,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final userJson = data['user'];
        return User.fromJson(userJson);
      } else if (response.statusCode == 401) {
        // Invalid credentials
        return null;
      } else {
        throw Exception('Failed to login');
      }
    } catch (e) {
      _logger.severe('Error logging in: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // System Items
  static Future<List<SystemItem>> getSystemItems() async {
    try {
      final response = await _apiClient.get('/system-items');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => SystemItem.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load system items');
      }
    } catch (e) {
      _logger.severe('Error fetching system items: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> addSystemItem(SystemItem item) async {
    try {
      final response = await _apiClient.post(
        '/system-items',
        body: {
          'name': item.name,
          'type': item.type,
          'unit': item.unit,
        },
      );
      if (response.statusCode != 201) {
        throw Exception('Failed to add system item');
      }
    } catch (e) {
      _logger.severe('Error adding system item: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> updateSystemItem(SystemItem item) async {
    try {
      final response = await _apiClient.put(
        '/system-items/${item.id}',
        body: {
          'name': item.name,
          'type': item.type,
          'unit': item.unit,
        },
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update system item');
      }
    } catch (e) {
      _logger.severe('Error updating system item: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> deleteSystemItem(String itemId) async {
    try {
      final response = await _apiClient.delete('/system-items/$itemId');
      if (response.statusCode != 200) {
        throw Exception('Failed to delete system item');
      }
    } catch (e) {
      _logger.severe('Error deleting system item: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Units
  static Future<List<Unit>> getUnits() async {
    try {
      final response = await _apiClient.get('/units');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => Unit.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load units');
      }
    } catch (e) {
      _logger.severe('Error fetching units: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> addUnit(Unit unit) async {
    try {
      final response = await _apiClient.post(
        '/units',
        body: {
          'unit_name': unit.name,
          'unit_type': unit.unitType,
          'to_base_factor': unit.toBaseFactor,
          'base_unit': unit.baseUnit,
          'symbol': unit.symbol,
        },
      );
      if (response.statusCode != 201) {
        throw Exception('Failed to add unit');
      }
    } catch (e) {
      _logger.severe('Error adding unit: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> updateUnit(Unit unit) async {
    try {
      final response = await _apiClient.put(
        '/units/${unit.id}',
        body: {
          'unit_name': unit.name,
          'unit_type': unit.unitType,
          'to_base_factor': unit.toBaseFactor,
          'base_unit': unit.baseUnit,
          'symbol': unit.symbol,
        },
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update unit');
      }
    } catch (e) {
      _logger.severe('Error updating unit: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> deleteUnit(String unitId) async {
    try {
      final response = await _apiClient.delete('/units/$unitId');
      if (response.statusCode != 200) {
        throw Exception('Failed to delete unit');
      }
    } catch (e) {
      _logger.severe('Error deleting unit: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Recipes
  static Future<List<Recipe>> getRecipes() async {
    try {
      final response = await _apiClient.get('/recipes');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Recipe.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load recipes');
      }
    } catch (e) {
      _logger.severe('Error fetching recipes: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> addRecipe(Recipe recipe) async {
    try {
      final response = await _apiClient.post(
        '/recipes',
        body: recipe.toJson(),
      );
      if (response.statusCode != 201) {
        throw Exception('Failed to add recipe');
      }
    } catch (e) {
      _logger.severe('Error adding recipe: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> updateRecipe(Recipe recipe) async {
    try {
      final response = await _apiClient.put(
        '/recipes/${recipe.id}',
        body: recipe.toJson(),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update recipe');
      }
    } catch (e) {
      _logger.severe('Error updating recipe: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> deleteRecipe(String recipeId) async {
    try {
      final response = await _apiClient.delete('/recipes/$recipeId');
      if (response.statusCode != 200) {
        throw Exception('Failed to delete recipe');
      }
    } catch (e) {
      _logger.severe('Error deleting recipe: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Prices
  static Future<List<Price>> getPrices() async {
    try {
      final response = await _apiClient.get('/prices');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Price.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load prices');
      }
    } catch (e) {
      _logger.severe('Error fetching prices: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> addPrice(Price price) async {
    try {
      final response = await _apiClient.post(
        '/prices',
        body: price.toJson(),
      );
      if (response.statusCode != 201) {
        throw Exception('Failed to add price');
      }
    } catch (e) {
      _logger.severe('Error adding price: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> updatePrice(Price price) async {
    try {
      final response = await _apiClient.put(
        '/prices/${price.id}',
        body: price.toJson(),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update price');
      }
    } catch (e) {
      _logger.severe('Error updating price: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> deletePrice(String priceId) async {
    try {
      final response = await _apiClient.delete('/prices/$priceId');
      if (response.statusCode != 200) {
        throw Exception('Failed to delete price');
      }
    } catch (e) {
      _logger.severe('Error deleting price: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Distribution Points
  static Future<List<DistributionRoute>> getDistributionPoints() async {
    try {
      final response = await _apiClient.get('/distribution/routes');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => DistributionRoute.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load distribution points');
      }
    } catch (e) {
      _logger.severe('Error fetching distribution points: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> addDistributionPoint(DistributionRoute point) async {
    try {
      final response = await _apiClient.post(
        '/distribution/routes',
        body: {
          'route_name': point.routeName,
          'driver_id': point.driverId,
          'vehicle_plate': point.vehiclePlate,
          'status': point.status,
          'start_time': point.startTime.toIso8601String(),
          'estimated_end_time': point.estimatedEndTime?.toIso8601String(),
        },
      );
      if (response.statusCode != 201) {
        throw Exception('Failed to add distribution point');
      }
    } catch (e) {
      _logger.severe('Error adding distribution point: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> updateDistributionPoint(DistributionRoute point) async {
    try {
      final response = await _apiClient.put(
        '/distribution/routes/${point.id}',
        body: {
          'route_name': point.routeName,
          'driver_id': point.driverId,
          'vehicle_plate': point.vehiclePlate,
          'status': point.status,
          'start_time': point.startTime.toIso8601String(),
          'estimated_end_time': point.estimatedEndTime?.toIso8601String(),
          'actual_end_time': point.actualEndTime?.toIso8601String(),
        },
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update distribution point');
      }
    } catch (e) {
      _logger.severe('Error updating distribution point: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> deleteDistributionPoint(String pointId) async {
    try {
      final response = await _apiClient.delete('/distribution/routes/$pointId');
      if (response.statusCode != 200) {
        throw Exception('Failed to delete distribution point');
      }
    } catch (e) {
      _logger.severe('Error deleting distribution point: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Accounting Transactions
  static Future<List<Transaction>> getAccountingTransactions() async {
    try {
      final response = await _apiClient.get('/accounting/transactions');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => Transaction.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load accounting transactions');
      }
    } catch (e) {
      _logger.severe('Error fetching accounting transactions: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> addAccountingTransaction(Transaction transaction) async {
    try {
      final response = await _apiClient.post(
        '/accounting/transactions',
        body: {
          'type': transaction.type,
          'category': transaction.category,
          'amount': transaction.amount,
          'description': transaction.description,
          'reference_id': transaction.referenceId,
          'created_by': transaction.createdBy,
        },
      );
      if (response.statusCode != 201) {
        throw Exception('Failed to add accounting transaction');
      }
    } catch (e) {
      _logger.severe('Error adding accounting transaction: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> updateAccountingTransaction(
      Transaction transaction) async {
    try {
      final response = await _apiClient.put(
        '/accounting/transactions/${transaction.id}',
        body: {
          'type': transaction.type,
          'category': transaction.category,
          'amount': transaction.amount,
          'description': transaction.description,
          'reference_id': transaction.referenceId,
          'created_by': transaction.createdBy,
        },
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update accounting transaction');
      }
    } catch (e) {
      _logger.severe('Error updating accounting transaction: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> deleteAccountingTransaction(String transactionId) async {
    try {
      final response =
          await _apiClient.delete('/accounting/transactions/$transactionId');
      if (response.statusCode != 200) {
        throw Exception('Failed to delete accounting transaction');
      }
    } catch (e) {
      _logger.severe('Error deleting accounting transaction: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Stock Items
  static Future<List<StockItem>> getStockItems() async {
    try {
      final response = await _apiClient.get('/stock/items');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => StockItem.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load stock items');
      }
    } catch (e) {
      _logger.severe('Error fetching stock items: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> addStockItem(StockItem item) async {
    try {
      final response = await _apiClient.post(
        '/stock/items',
        body: {
          'name': item.name,
          'category': item.category,
          'currentQuantity': item.currentQuantity,
          'unit': item.unit,
          'minQuantity': item.minQuantity,
          'unitCost': item.unitCost,
          'icon': item.icon,
        },
      );
      if (response.statusCode != 201) {
        throw Exception('Failed to add stock item');
      }
    } catch (e) {
      _logger.severe('Error adding stock item: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> updateStockItem(StockItem item) async {
    try {
      final response = await _apiClient.put(
        '/stock/items/${item.id}',
        body: {
          'name': item.name,
          'category': item.category,
          'currentQuantity': item.currentQuantity,
          'unit': item.unit,
          'minQuantity': item.minQuantity,
          'unitCost': item.unitCost,
          'icon': item.icon,
        },
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update stock item');
      }
    } catch (e) {
      _logger.severe('Error updating stock item: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> deleteStockItem(String itemId) async {
    try {
      final response = await _apiClient.delete('/stock/items/$itemId');
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete stock item');
      }
    } catch (e) {
      _logger.severe('Error deleting stock item: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Production Plans
  static Future<List<ProductionPlan>> getProductionPlans() async {
    try {
      final response = await _apiClient.get('/production/plans');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => ProductionPlan.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load production plans');
      }
    } catch (e) {
      _logger.severe('Error fetching production plans: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> addProductionPlan(ProductionPlan plan) async {
    try {
      final response = await _apiClient.post(
        '/production/plans',
        body: {
          'product_id': plan.productId,
          'quantity': plan.quantity,
          'status': plan.status,
          'reserved_items': plan.reservedItems,
          'created_by': plan.createdBy,
        },
      );
      if (response.statusCode != 201) {
        throw Exception('Failed to add production plan');
      }
    } catch (e) {
      _logger.severe('Error adding production plan: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> updateProductionPlan(ProductionPlan plan) async {
    try {
      final response = await _apiClient.put(
        '/production/plans/${plan.id}',
        body: {
          'product_id': plan.productId,
          'quantity': plan.quantity,
          'status': plan.status,
          'reserved_items': plan.reservedItems,
          'started_by': plan.startedBy,
          'started_at': plan.startedAt?.toIso8601String(),
          'completed_by': plan.completedBy,
          'completed_at': plan.completedAt?.toIso8601String(),
        },
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update production plan');
      }
    } catch (e) {
      _logger.severe('Error updating production plan: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> deleteProductionPlan(String planId) async {
    try {
      final response = await _apiClient.delete('/production/plans/$planId');
      if (response.statusCode != 200) {
        throw Exception('Failed to delete production plan');
      }
    } catch (e) {
      _logger.severe('Error deleting production plan: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Production API Functions
  static Future<ProductionPlan> startProduction(
      String planId, String startedBy) async {
    try {
      final response = await _apiClient.post(
        '/production/start',
        body: {
          'plan_id': planId,
          'started_by': startedBy,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return ProductionPlan.fromJson(data);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to start production');
      }
    } catch (e) {
      _logger.severe('Error starting production: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<ProductionPlan> reserveProductionPlan(
      String productId, double quantity, String createdBy) async {
    try {
      final response = await _apiClient.post(
        '/production/reserve',
        body: {
          'product_id': productId,
          'quantity': quantity,
          'created_by': createdBy,
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return ProductionPlan.fromJson(data);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(
            errorData['message'] ?? 'Failed to reserve production plan');
      }
    } catch (e) {
      _logger.severe('Error reserving production plan: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<ProductionPlan> completeProduction(
      String planId, String completedBy, double producedQuantity) async {
    try {
      final response = await _apiClient.post(
        '/production/complete',
        body: {
          'plan_id': planId,
          'completed_by': completedBy,
          'produced_quantity': producedQuantity,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return ProductionPlan.fromJson(data);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(
            errorData['message'] ?? 'Failed to complete production');
      }
    } catch (e) {
      _logger.severe('Error completing production: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<List<ProductionPlanHistory>> getProductionHistory(
      String planId) async {
    try {
      final response = await _apiClient.get('/production/$planId/history');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data
            .map((json) => ProductionPlanHistory.fromJson(json))
            .toList();
      } else {
        throw Exception('Failed to load production history');
      }
    } catch (e) {
      _logger.severe('Error fetching production history: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Products API Functions
  static Future<List<Product>> getProducts(
      {String? category, bool? isActive}) async {
    try {
      final queryParams = <String, String>{};
      if (category != null) queryParams['category'] = category;
      if (isActive != null) queryParams['is_active'] = isActive.toString();

      final uri =
          Uri.parse('/api/products').replace(queryParameters: queryParams);
      final response = await _apiClient.get(uri.toString());

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load products');
      }
    } catch (e) {
      _logger.severe('Error fetching products: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<Product> getProduct(String id) async {
    try {
      final response = await _apiClient.get('/products/$id');

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        return Product.fromJson(data);
      } else {
        throw Exception('Failed to load product');
      }
    } catch (e) {
      _logger.severe('Error fetching product: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<Product> createProduct(Product product) async {
    try {
      final response = await _apiClient.post(
        '/products',
        body: {
          'name': product.name,
          'category': product.category,
          'icon': product.icon,
          'image_url': product.imageUrl,
          'base_price': product.basePrice,
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body)['data'];
        return Product.fromJson(data);
      } else {
        throw Exception('Failed to create product');
      }
    } catch (e) {
      _logger.severe('Error creating product: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<Product> updateProduct(String id, Product product) async {
    try {
      final response = await _apiClient.put(
        '/products/$id',
        body: {
          'name': product.name,
          'category': product.category,
          'icon': product.icon,
          'image_url': product.imageUrl,
          'base_price': product.basePrice,
          'is_active': product.isActive,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        return Product.fromJson(data);
      } else {
        throw Exception('Failed to update product');
      }
    } catch (e) {
      _logger.severe('Error updating product: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> deleteProduct(String id) async {
    try {
      final response = await _apiClient.delete('/products/$id');

      if (response.statusCode != 200) {
        throw Exception('Failed to delete product');
      }
    } catch (e) {
      _logger.severe('Error deleting product: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Employees API Functions
  static Future<List<Employee>> getEmployees(
      {String? role, bool? isActive}) async {
    try {
      final queryParams = <String, String>{};
      if (role != null) queryParams['role'] = role;
      if (isActive != null) queryParams['is_active'] = isActive.toString();

      final uri = Uri.parse('/employees').replace(queryParameters: queryParams);
      final response = await _apiClient.get(uri.toString());

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => Employee.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load employees');
      }
    } catch (e) {
      _logger.severe('Error fetching employees: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<Employee> getEmployee(String id) async {
    try {
      final response = await _apiClient.get('/employees/$id');

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        return Employee.fromJson(data);
      } else {
        throw Exception('Failed to load employee');
      }
    } catch (e) {
      _logger.severe('Error fetching employee: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<Employee> createEmployee(Employee employee) async {
    try {
      final response = await _apiClient.post(
        '/employees',
        body: {
          'user_id': employee.userId,
          'first_name': employee.firstName,
          'last_name': employee.lastName,
          'phone': employee.phone,
          'role': employee.role,
          'hired_at': employee.hiredAt.toIso8601String(),
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body)['data'];
        return Employee.fromJson(data);
      } else {
        throw Exception('Failed to create employee');
      }
    } catch (e) {
      _logger.severe('Error creating employee: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<Employee> updateEmployee(String id, Employee employee) async {
    try {
      final response = await _apiClient.put(
        '/employees/$id',
        body: {
          'user_id': employee.userId,
          'first_name': employee.firstName,
          'last_name': employee.lastName,
          'phone': employee.phone,
          'role': employee.role,
          'is_active': employee.isActive,
          'hired_at': employee.hiredAt.toIso8601String(),
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        return Employee.fromJson(data);
      } else {
        throw Exception('Failed to update employee');
      }
    } catch (e) {
      _logger.severe('Error updating employee: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> deleteEmployee(String id) async {
    try {
      final response = await _apiClient.delete('/employees/$id');

      if (response.statusCode != 200) {
        throw Exception('Failed to delete employee');
      }
    } catch (e) {
      _logger.severe('Error deleting employee: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Distribution Locations API Functions
  static Future<List<DistributionLocation>> getDistributionLocations(
      {bool? isActive}) async {
    try {
      final queryParams = <String, String>{};
      if (isActive != null) queryParams['is_active'] = isActive.toString();

      final uri = Uri.parse('/distribution-locations')
          .replace(queryParameters: queryParams);
      final response = await _apiClient.get(uri.toString());

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => DistributionLocation.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load distribution locations');
      }
    } catch (e) {
      _logger.severe('Error fetching distribution locations: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<DistributionLocation> getDistributionLocation(String id) async {
    try {
      final response = await _apiClient.get('/distribution-locations/$id');

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        return DistributionLocation.fromJson(data);
      } else {
        throw Exception('Failed to load distribution location');
      }
    } catch (e) {
      _logger.severe('Error fetching distribution location: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<DistributionLocation> createDistributionLocation(
      DistributionLocation location) async {
    try {
      final response = await _apiClient.post(
        '/distribution-locations',
        body: {
          'name': location.name,
          'address': location.address,
          'phone': location.phone,
          'contact_person': location.contactPerson,
          'latitude': location.latitude,
          'longitude': location.longitude,
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body)['data'];
        return DistributionLocation.fromJson(data);
      } else {
        throw Exception('Failed to create distribution location');
      }
    } catch (e) {
      _logger.severe('Error creating distribution location: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<DistributionLocation> updateDistributionLocation(
      String id, DistributionLocation location) async {
    try {
      final response = await _apiClient.put(
        '/distribution-locations/$id',
        body: {
          'name': location.name,
          'address': location.address,
          'phone': location.phone,
          'contact_person': location.contactPerson,
          'latitude': location.latitude,
          'longitude': location.longitude,
          'is_active': location.isActive,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        return DistributionLocation.fromJson(data);
      } else {
        throw Exception('Failed to update distribution location');
      }
    } catch (e) {
      _logger.severe('Error updating distribution location: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> deleteDistributionLocation(String id) async {
    try {
      final response = await _apiClient.delete('/distribution-locations/$id');

      if (response.statusCode != 200) {
        throw Exception('Failed to delete distribution location');
      }
    } catch (e) {
      _logger.severe('Error deleting distribution location: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Invoices API Functions
  static Future<List<Invoice>> getInvoices(
      {String? status, DateTime? startDate, DateTime? endDate}) async {
    try {
      final queryParams = <String, String>{};
      if (status != null) queryParams['status'] = status;
      if (startDate != null)
        queryParams['start_date'] = startDate.toIso8601String();
      if (endDate != null) queryParams['end_date'] = endDate.toIso8601String();

      final uri = Uri.parse('/invoices').replace(queryParameters: queryParams);
      final response = await _apiClient.get(uri.toString());

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => Invoice.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load invoices');
      }
    } catch (e) {
      _logger.severe('Error fetching invoices: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<Invoice> getInvoice(String id) async {
    try {
      final response = await _apiClient.get('/invoices/$id');

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        return Invoice.fromJson(data);
      } else {
        throw Exception('Failed to load invoice');
      }
    } catch (e) {
      _logger.severe('Error fetching invoice: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<Invoice> createInvoice(Invoice invoice) async {
    try {
      final response = await _apiClient.post(
        '/invoices',
        body: {
          'sale_id': invoice.saleId,
          'cashier_id': invoice.cashierId,
          'total_amount': invoice.totalAmount,
          'payment_method': invoice.paymentMethod,
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body)['data'];
        return Invoice.fromJson(data);
      } else {
        throw Exception('Failed to create invoice');
      }
    } catch (e) {
      _logger.severe('Error creating invoice: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<Invoice> refundInvoice(String id, String refundedBy) async {
    try {
      final response = await _apiClient.post(
        '/invoices/$id/refund',
        body: {
          'refunded_by': refundedBy,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        return Invoice.fromJson(data);
      } else {
        throw Exception('Failed to refund invoice');
      }
    } catch (e) {
      _logger.severe('Error refunding invoice: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Accounting API Functions
  static Future<List<Transaction>> getAccountingTransactionsFiltered({
    DateTime? startDate,
    DateTime? endDate,
    String? type,
    String? category,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (startDate != null) {
        queryParams['start_date'] = startDate.toIso8601String();
      }
      if (endDate != null) queryParams['end_date'] = endDate.toIso8601String();
      if (type != null) queryParams['type'] = type;
      if (category != null) queryParams['category'] = category;

      final uri = Uri.parse('/accounting/transactions')
          .replace(queryParameters: queryParams);
      final response = await _apiClient.get(uri.toString());

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => Transaction.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load accounting transactions');
      }
    } catch (e) {
      _logger.severe('Error fetching accounting transactions: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<Transaction> addExpense(Transaction transaction) async {
    try {
      final response = await _apiClient.post(
        '/accounting/expenses',
        body: {
          'amount': transaction.amount,
          'category': transaction.category,
          'description': transaction.description,
          'created_by': transaction.createdBy,
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body)['data'];
        return Transaction.fromJson(data);
      } else {
        throw Exception('Failed to add expense');
      }
    } catch (e) {
      _logger.severe('Error adding expense: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<Map<String, dynamic>> getFinancialSummary(
      {DateTime? startDate, DateTime? endDate}) async {
    try {
      final queryParams = <String, String>{};
      if (startDate != null) {
        queryParams['start_date'] = startDate.toIso8601String();
      }
      if (endDate != null) queryParams['end_date'] = endDate.toIso8601String();

      final uri = Uri.parse('/accounting/summary')
          .replace(queryParameters: queryParams);
      final response = await _apiClient.get(uri.toString());

      if (response.statusCode == 200) {
        return json.decode(response.body)['data'];
      } else {
        throw Exception('Failed to load financial summary');
      }
    } catch (e) {
      _logger.severe('Error fetching financial summary: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Debts API Functions
  static Future<List<ShopDebt>> getDebts(
      {String? status, String? locationId}) async {
    try {
      final queryParams = <String, String>{};
      if (status != null) queryParams['status'] = status;
      if (locationId != null) queryParams['location_id'] = locationId;

      final uri = Uri.parse('/debts').replace(queryParameters: queryParams);
      final response = await _apiClient.get(uri.toString());

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => ShopDebt.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load debts');
      }
    } catch (e) {
      _logger.severe('Error fetching debts: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<Map<String, dynamic>> recordDebtPayment(
      String debtId, DebtPayment payment) async {
    try {
      final response = await _apiClient.post(
        '/debts/$debtId/payments',
        body: {
          'amount': payment.amount,
          'payment_method': payment.paymentMethod,
          'received_by': payment.receivedBy,
          'notes': payment.notes,
        },
      );

      if (response.statusCode == 201) {
        return json.decode(response.body)['data'];
      } else {
        throw Exception('Failed to record debt payment');
      }
    } catch (e) {
      _logger.severe('Error recording debt payment: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<Map<String, dynamic>> getDebtHistory(String debtId) async {
    try {
      final response = await _apiClient.get('/debts/$debtId/history');

      if (response.statusCode == 200) {
        return json.decode(response.body)['data'];
      } else {
        throw Exception('Failed to load debt history');
      }
    } catch (e) {
      _logger.severe('Error fetching debt history: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Units API Functions
  static Future<List<Unit>> getUnitsFiltered(
      {bool? isActive, String? unitType}) async {
    try {
      final queryParams = <String, String>{};
      if (isActive != null) queryParams['is_active'] = isActive.toString();
      if (unitType != null) queryParams['unit_type'] = unitType;

      final uri = Uri.parse('/units').replace(queryParameters: queryParams);
      final response = await _apiClient.get(uri.toString());

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => Unit.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load units');
      }
    } catch (e) {
      _logger.severe('Error fetching units: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<Unit> createUnit(Unit unit) async {
    try {
      final response = await _apiClient.post(
        '/units',
        body: {
          'unit_name': unit.name,
          'unit_type': unit.unitType,
          'to_base_factor': unit.toBaseFactor,
          'base_unit': unit.baseUnit,
          'symbol': unit.symbol,
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body)['data'];
        return Unit.fromJson(data);
      } else {
        throw Exception('Failed to create unit');
      }
    } catch (e) {
      _logger.severe('Error creating unit: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<UnitConversion> createUnitConversion(
      UnitConversion conversion) async {
    try {
      final response = await _apiClient.post(
        '/units/conversions',
        body: {
          'from_unit_id': conversion.fromUnitId,
          'to_unit_id': conversion.toUnitId,
          'conversion_factor': conversion.conversionFactor,
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body)['data'];
        return UnitConversion.fromJson(data);
      } else {
        throw Exception('Failed to create unit conversion');
      }
    } catch (e) {
      _logger.severe('Error creating unit conversion: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<Map<String, dynamic>> convertUnit(
      String fromUnitId, String toUnitId, double quantity) async {
    try {
      final response = await _apiClient.post(
        '/units/convert',
        body: {
          'from_unit_id': fromUnitId,
          'to_unit_id': toUnitId,
          'quantity': quantity,
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body)['data'];
      } else {
        throw Exception('Failed to convert unit');
      }
    } catch (e) {
      _logger.severe('Error converting unit: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Product Prices API Functions
  static Future<Price?> getCurrentPrice(String productId,
      {String? priceType}) async {
    try {
      final queryParams = <String, String>{};
      if (priceType != null) queryParams['price_type'] = priceType;

      final uri = Uri.parse('/products/$productId/price')
          .replace(queryParameters: queryParams);
      final response = await _apiClient.get(uri.toString());

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        return Price.fromJson(data);
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load current price');
      }
    } catch (e) {
      _logger.severe('Error fetching current price: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<List<Price>> getPriceHistory(String productId,
      {String? priceType}) async {
    try {
      final queryParams = <String, String>{};
      if (priceType != null) queryParams['price_type'] = priceType;

      final uri = Uri.parse('/products/$productId/price-history')
          .replace(queryParameters: queryParams);
      final response = await _apiClient.get(uri.toString());

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => Price.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load price history');
      }
    } catch (e) {
      _logger.severe('Error fetching price history: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Recipes API Functions
  static Future<Recipe> createRecipe(Recipe recipe) async {
    try {
      final response = await _apiClient.post(
        '/recipes',
        body: {
          'product_id': recipe.productId,
          'recipe_name': recipe.recipeName,
          'yield_quantity': recipe.yieldQuantity,
          'yield_unit': recipe.yieldUnit,
          'preparation_time': recipe.preparationTime,
          'notes': recipe.notes,
          'created_by': recipe.createdBy,
          'ingredients': recipe.ingredients.map((i) => i.toJson()).toList(),
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body)['data'];
        return Recipe.fromJson(data);
      } else {
        throw Exception('Failed to create recipe');
      }
    } catch (e) {
      _logger.severe('Error creating recipe: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<Recipe> getRecipe(String id) async {
    try {
      final response = await _apiClient.get('/recipes/$id');

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        return Recipe.fromJson(data);
      } else {
        throw Exception('Failed to load recipe');
      }
    } catch (e) {
      _logger.severe('Error fetching recipe: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<RecipeIngredient> addRecipeIngredient(
      String recipeId, RecipeIngredient ingredient) async {
    try {
      final response = await _apiClient.post(
        '/recipes/$recipeId/ingredients',
        body: {
          'ingredient_id': ingredient.ingredientId,
          'quantity': ingredient.quantity,
          'unit_id': ingredient.unitId,
          'notes': ingredient.notes,
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body)['data'];
        return RecipeIngredient.fromJson(data);
      } else {
        throw Exception('Failed to add recipe ingredient');
      }
    } catch (e) {
      _logger.severe('Error adding recipe ingredient: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Dashboard API Functions
  static Future<Map<String, dynamic>> getDashboardKPIs() async {
    try {
      final response = await _apiClient.get('/dashboard/kpis');

      if (response.statusCode == 200) {
        return json.decode(response.body)['data'];
      } else {
        throw Exception('Failed to load dashboard KPIs');
      }
    } catch (e) {
      _logger.severe('Error fetching dashboard KPIs: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<Map<String, dynamic>> getRecentActivities() async {
    try {
      final response = await _apiClient.get('/dashboard/activities');

      if (response.statusCode == 200) {
        return json.decode(response.body)['data'];
      } else {
        throw Exception('Failed to load recent activities');
      }
    } catch (e) {
      _logger.severe('Error fetching recent activities: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // Stock API Functions
  static Future<List<StockMovement>> getStockMovements(
      String stockItemId) async {
    try {
      final response = await _apiClient.get('/stock/$stockItemId/movements');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => StockMovement.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load stock movements');
      }
    } catch (e) {
      _logger.severe('Error fetching stock movements: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<StockMovement> recordStockMovement(
      StockMovement movement) async {
    try {
      final response = await _apiClient.post(
        '/stock/movements',
        body: {
          'stock_item_id': movement.stockItemId,
          'movement_type': movement.movementType,
          'quantity': movement.quantity,
          'reference_type': movement.referenceType,
          'reference_id': movement.referenceId,
          'performed_by': movement.performedBy,
          'notes': movement.notes,
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body)['data'];
        return StockMovement.fromJson(data);
      } else {
        throw Exception('Failed to record stock movement');
      }
    } catch (e) {
      _logger.severe('Error recording stock movement: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<List<StockItem>> getLowStockItems() async {
    try {
      final response = await _apiClient.get('/stock/low-stock');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => StockItem.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load low stock items');
      }
    } catch (e) {
      _logger.severe('Error fetching low stock items: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  // System Items API Functions
  static Future<List<SystemItem>> getSystemItemsFiltered(
      {String? type, bool? isActive}) async {
    try {
      final queryParams = <String, String>{};
      if (type != null) queryParams['type'] = type;
      if (isActive != null) queryParams['is_active'] = isActive.toString();

      final uri =
          Uri.parse('/system-items').replace(queryParameters: queryParams);
      final response = await _apiClient.get(uri.toString());

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => SystemItem.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load system items');
      }
    } catch (e) {
      _logger.severe('Error fetching system items: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<SystemItem> createSystemItem(SystemItem item) async {
    try {
      final response = await _apiClient.post(
        '/system-items',
        body: {
          'name': item.name,
          'type': item.type,
          'unit': item.unit,
          'icon': item.icon,
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body)['data'];
        return SystemItem.fromJson(data);
      } else {
        throw Exception('Failed to create system item');
      }
    } catch (e) {
      _logger.severe('Error creating system item: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }

  static Future<void> deleteSystemItemById(String id) async {
    try {
      final response = await _apiClient.delete('/system-items/$id');

      if (response.statusCode != 200) {
        throw Exception('Failed to delete system item');
      }
    } catch (e) {
      _logger.severe('Error deleting system item: $e');
      throw ApiErrorHandler.transformError(e);
    }
  }
}
