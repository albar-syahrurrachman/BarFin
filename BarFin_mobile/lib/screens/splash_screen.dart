import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:albarfin_ai/helpers/responsive_helper.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const _blue = Color(0xFF3B82F6);
  static const _indigo = Color(0xFF4F46E5);

  @override
  Widget build(BuildContext context) {
    final screenHeight = ResponsiveHelper.screenHeight(context);
    final illustrationHeight =
        (screenHeight * 0.32).clamp(180.0, 260.0).toDouble();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_blue, _indigo],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                top: ResponsiveHelper.hp(context, 2.5),
                bottom: ResponsiveHelper.hp(context, 3),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: ResponsiveHelper.wp(context, 6.4),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: ResponsiveHelper.wp(context, 12.3)
                                        .clamp(40.0, 50.0)
                                        .toDouble(),
                                    height: ResponsiveHelper.wp(context, 12.3)
                                        .clamp(40.0, 50.0)
                                        .toDouble(),
                                    padding: EdgeInsets.all(
                                      ResponsiveHelper.wp(context, 1.1),
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(
                                        ResponsiveHelper.sp(context, 14),
                                      ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        ResponsiveHelper.sp(context, 10),
                                      ),
                                      child: Image.asset(
                                        'assets/images/app_icon.png',
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                const Icon(
                                          Icons.account_balance_wallet_rounded,
                                          color: _blue,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: ResponsiveHelper.wp(context, 3.2),
                                  ),
                                  Text(
                                    'BarFin',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize:
                                          ResponsiveHelper.sp(context, 22),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Image.asset(
                                'assets/images/splash_illustration.png',
                                height: illustrationHeight,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    SizedBox(
                                  height: illustrationHeight,
                                  child: Icon(
                                    Icons.auto_graph_rounded,
                                    color: Colors.white,
                                    size: ResponsiveHelper.sp(context, 92),
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: ResponsiveHelper.hp(context, 3),
                              ),
                              Text(
                                'Atur Keuanganmu, Raih Masa Depan Finansial Impian',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.95),
                                  fontSize: ResponsiveHelper.sp(context, 16),
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.3,
                                  height: 1.45,
                                ),
                              ),
                              const Spacer(),
                              SizedBox(
                                width: ResponsiveHelper.wp(context, 5.8),
                                height: ResponsiveHelper.wp(context, 5.8),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                              SizedBox(
                                height: ResponsiveHelper.hp(context, 1.25),
                              ),
                              Text(
                                'Memeriksa sesi',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.82),
                                  fontSize: ResponsiveHelper.sp(context, 12),
                                ),
                              ),
                              SizedBox(
                                height: ResponsiveHelper.hp(context, 1.5),
                              ),
                              Text(
                                '© 2026 BarFin by Albar Syahrurrachman. All rights reserved.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.76),
                                  fontSize: ResponsiveHelper.sp(context, 11),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
