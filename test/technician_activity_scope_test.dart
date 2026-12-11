import 'package:fixhome/features/technician/activity/api/technician_activity_api.dart';
import 'package:fixhome/features/technician/activity/cubit/technician_activity_cubit.dart';
import 'package:fixhome/features/technician/activity/model/technician_order_model.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTechnicianActivityApi extends TechnicianActivityApi {
  final List<TechnicianOrderModel> orders;

  _FakeTechnicianActivityApi(this.orders);

  @override
  Future<List<TechnicianOrderModel>> getAssignedOrders({
    required String scope,
    int page = 1,
    int pageSize = 20,
  }) async {
    return orders;
  }
}

void main() {
  final orders = [
    TechnicianOrderModel.fromJson({'id': 1, 'status': 'CANCELLED'}),
    TechnicianOrderModel.fromJson({'id': 2, 'status': 'COMPLETED'}),
    TechnicianOrderModel.fromJson({'id': 3, 'status': 'REPAIRING'}),
  ];

  test('cancelled tab excludes completed and active orders', () async {
    final cubit = TechnicianActivityCubit(_FakeTechnicianActivityApi(orders));

    await cubit.loadOrders(scope: 'CANCELLED');

    final state = cubit.state as TechnicianActivityLoaded;
    expect(state.orders.map((order) => order.status), ['CANCELLED']);
    expect(state.filteredOrders.map((order) => order.status), ['CANCELLED']);
    await cubit.close();
  });

  test('completed tab excludes cancelled and active orders', () async {
    final cubit = TechnicianActivityCubit(_FakeTechnicianActivityApi(orders));

    await cubit.loadOrders(scope: 'COMPLETED');

    final state = cubit.state as TechnicianActivityLoaded;
    expect(state.orders.map((order) => order.status), ['COMPLETED']);
    expect(state.filteredOrders.map((order) => order.status), ['COMPLETED']);
    await cubit.close();
  });
}
