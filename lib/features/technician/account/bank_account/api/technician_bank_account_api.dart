import 'package:dio/dio.dart';
import 'package:fixhome/common/network/dio_client.dart';
import 'package:fixhome/features/technician/account/bank_account/model/technician_bank_account_model.dart';

class TechnicianBankAccountApi {
  final Dio _dio;

  TechnicianBankAccountApi({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<List<TechnicianBankAccountModel>> getBankAccounts() async {
    final response = await _dio.get('/technician/bank-accounts');
    final data = response.data;
    final accountsData = data is Map ? data['data'] ?? data['content'] : data;

    if (accountsData is! List) {
      throw const FormatException('Invalid bank account list response');
    }

    return accountsData.map((item) {
      if (item is! Map) {
        throw const FormatException('Invalid bank account item');
      }
      return TechnicianBankAccountModel.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  Future<void> addBankAccount({
    required String bankCode,
    required String accountNumber,
    required String accountHolder,
  }) async {
    await _dio.post(
      '/technician/bank-accounts',
      data: {
        'bank_code': bankCode,
        'account_number': accountNumber,
        'account_holder': accountHolder,
      },
    );
  }

  Future<void> deleteBankAccount(int bankAccountId) async {
    await _dio.delete('/technician/bank-accounts/$bankAccountId');
  }
}
