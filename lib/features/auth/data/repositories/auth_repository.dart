import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_endpoints.dart';

class AuthRepository {
  final DioClient _dioClient;

  AuthRepository({required DioClient dioClient}) : _dioClient = dioClient;

  Future<void> sendOTP(String phoneNumber) async {
    try {
      await _dioClient.post(
        ApiEndpoints.sendOtp,
        data: {'phoneNumber': phoneNumber},
      );
    } catch (e) {
      throw Exception('Failed to send OTP: $e');
    }
  }

  Future<Map<String, dynamic>> verifyOTP(String phoneNumber, String otp) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.verifyOtp,
        data: {
          'phoneNumber': phoneNumber,
          'otp': otp,
        },
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to verify OTP: $e');
    }
  }

  Future<Map<String, dynamic>> registerShop({
    required String phoneNumber,
    required String name,
    required String email,
    required String businessName,
    required String password,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.registerShop,
        data: {
          'phoneNumber': phoneNumber,
          'name': name,
          'email': email,
          'businessName': businessName,
          'password': password,
        },
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to register shop: $e');
    }
  }

  Future<Map<String, dynamic>> loginWithPassword({
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.loginWithPassword,
        data: {
          'phoneNumber': phoneNumber,
          'password': password,
        },
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to login with password: $e');
    }
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.getCurrentUser);
      return response.data;
    } catch (e) {
      throw Exception('Failed to fetch current user: $e');
    }
  }
}
