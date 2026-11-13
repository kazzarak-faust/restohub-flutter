import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/widgets/auto_lock_wrapper.dart';
import 'core/router/app_router.dart';

void main() {
  runApp(const ProviderScope(child: RestoHubApp()));
}

class RestoHubApp extends ConsumerWidget {
  const RestoHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'RestoHub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepOrange,
      ),
      routerConfig: router,
      builder: (context, child) {
        return AutoLockWrapper(
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}