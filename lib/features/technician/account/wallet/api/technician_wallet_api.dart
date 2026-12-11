import 'dart:math';

import 'package:dio/dio.dart';
import 'package:fixhome/common/network/dio_client.dart';
import 'package:fixhome/features/technician/account/wallet/model/technician_wallet_model.dart';

class TechnicianWalletApi {
  final Dio _dio;

  TechnicianWalletApi({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<TechnicianWalletModel> getWallet() async {
    final response = await _dio.get('/technician/wallet');
    return TechnicianWalletModel.fromJson(_responseMap(response.data));
  }

  Future<TechnicianWalletTransactionPage> getTransactions({
    int page = 0,
    int pageSize = 20,
  }) async {
    final response = await _dio.get(
      '/technician/wallet/transactions',
      queryParameters: {
        'page': page,
        'size': pageSize,
        'sort': ['created_at,desc'],
      },
    );
    return TechnicianWalletTransactionPage.fromResponse(
      response.data,
      requestedPage: page,
      requestedPageSize: pageSize,
    );
  }

  Future<TechnicianWalletDeposit> createDeposit({
    required int amount,
  }) async {
    final response = await _dio.post(
      '/technician/wallet/deposits',
      data: {'amount': amount},
      options: Options(headers: {'Idempotency-Key': _newIdempotencyKey()}),
    );
    return TechnicianWalletDeposit.fromJson(
      _responseMap(response.data),
      requirePaymentCode: true,
    );
  }

  Future<TechnicianWalletDeposit> getDeposit(int depositId) async {
    final response = await _dio.get('/technician/wallet/deposits/$depositId');
    return TechnicianWalletDeposit.fromJson(_responseMap(response.data));
  }

  Future<TechnicianWalletWithdrawal> createWithdrawal({
    required int amount,
    required int bankAccountId,
  }) async {
    final response = await _dio.post(
      '/technician/wallet/withdrawals',
      data: {'amount': amount, 'bank_account_id': bankAccountId},
      options: Options(headers: {'Idempotency-Key': _newIdempotencyKey()}),
    );
    return TechnicianWalletWithdrawal.fromJson(_responseMap(response.data));
  }

  Future<TechnicianWalletWithdrawal> getWithdrawal(int withdrawalId) async {
    final response = await _dio.get(
      '/technician/wallet/withdrawals/$withdrawalId',
    );
    return TechnicianWalletWithdrawal.fromJson(_responseMap(response.data));
  }

  Map<String, dynamic> _responseMap(dynamic data) {
    if (data is! Map) {
      throw const FormatException('Invalid wallet response');
    }
    final response = Map<String, dynamic>.from(data);
    final payload = response['data'];
    if (payload is Map) return Map<String, dynamic>.from(payload);
    return response;
  }

  String _newIdempotencyKey() {
    final randomPart = Random.secure().nextInt(0x7fffffff).toRadixString(16);
    return '${DateTime.now().microsecondsSinceEpoch}-$randomPart';
  }
}
