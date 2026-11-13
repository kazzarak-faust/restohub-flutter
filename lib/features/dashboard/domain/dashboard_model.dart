class SalesTrendPoint {
  final String day;
  final double amount;

  SalesTrendPoint({required this.day, required this.amount});
}

class TopMenuModel {
  final String name;
  final int totalSold;
  final double totalRevenue;

  TopMenuModel({
    required this.name,
    required this.totalSold,
    required this.totalRevenue,
  });
}

class DashboardSummaryModel {
  final double todayRevenue;
  final int todayOrders;
  final double avgOrderValue;
  final String selectedOutlet;
  final List<SalesTrendPoint> salesTrend;
  final List<TopMenuModel> topMenus;

  DashboardSummaryModel({
    required this.todayRevenue,
    required this.todayOrders,
    required this.avgOrderValue,
    required this.selectedOutlet,
    required this.salesTrend,
    required this.topMenus,
  });
}