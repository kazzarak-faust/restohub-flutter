  import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../domain/menu_model.dart';

final menuRepositoryProvider = Provider<MenuRepository>((ref) {
  return MenuRepository(ref.read(apiClientProvider));
});

final menuListProvider = FutureProvider<List<MenuModel>>((ref) async {
  final repository = ref.read(menuRepositoryProvider);
  return repository.fetchMenuList();
});

class MenuRepository {
  final ApiClient _apiClient;

  MenuRepository(this._apiClient);

  Future<List<MenuModel>> fetchMenuList() async {
    try {
      final response = await _apiClient.dio.get('/menu');
      final List data = response.data['data'] ?? response.data;
      return data.map((json) => MenuModel.fromJson(json)).toList();
    } on DioException catch (_) {
      // Fallback data dummy agar UI langsung bisa dicoba di HP
      return _getDummyMenu();
    }
  }

  List<MenuModel> _getDummyMenu() {
    return [
      MenuModel(id: '1', name: 'Nasi Goreng Spesial', price: 25000, category: 'Makanan', isAvailable: true),
      MenuModel(id: '2', name: 'Mie Goreng Seafood', price: 28000, category: 'Makanan', isAvailable: true),
      MenuModel(id: '3', name: 'Ayam Bakar Madu', price: 32000, category: 'Makanan', isAvailable: false),
      MenuModel(id: '4', name: 'Es Teh Manis', price: 5000, category: 'Minuman', isAvailable: true),
      MenuModel(id: '5', name: 'Jus Alpukat', price: 15000, category: 'Minuman', isAvailable: true),
      MenuModel(id: '6', name: 'Kopi Hitam', price: 10000, category: 'Minuman', isAvailable: true),
    ];
  }
}