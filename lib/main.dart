import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/config/app_config.dart';
import 'core/config/theme/app_theme.dart';
import 'core/network/dio_client.dart';
import 'core/storage/secure_storage.dart';
import 'presentation/app_router.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/cart/presentation/bloc/cart_bloc.dart';
import 'features/products/presentation/bloc/product_bloc.dart';
import 'features/orders/presentation/bloc/order_bloc.dart';
import 'features/home/presentation/bloc/home_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ScreenUtil.ensureScreenSize();

  final dioClient = DioClient();
  final secureStorage = SecureStorage();
  await secureStorage.init();

  runApp(
    B2BWholesaleApp(
      dioClient: dioClient,
      secureStorage: secureStorage,
    ),
  );
}

class B2BWholesaleApp extends StatelessWidget {
  final DioClient dioClient;
  final SecureStorage secureStorage;

  const B2BWholesaleApp({
    super.key,
    required this.dioClient,
    required this.secureStorage,
  });

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => AuthBloc(
                secureStorage: secureStorage,
                dioClient: dioClient,
              ),
            ),
            BlocProvider(
              create: (context) => CartBloc(
                secureStorage: secureStorage,
                dioClient: dioClient,
              ),
            ),
            BlocProvider(
              create: (context) => ProductBloc(dioClient: dioClient),
            ),
            BlocProvider(
              create: (context) => HomeBloc(dioClient: dioClient),
            ),
            BlocProvider(
              create: (context) => OrderBloc(
                dioClient: dioClient,
                secureStorage: secureStorage,
              ),
            ),
          ],
          child: MaterialApp.router(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            routerConfig: AppRouter.router,
          ),
        );
      },
    );
  }
}
