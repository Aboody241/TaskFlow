import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Reusable scaffold layout for authentication screens.
/// Features a brand-purple top header area, light status bar overlay,
/// and a responsive white rounded card sheet.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    required this.child,
    this.topSpacingFraction = 0.22,
    this.minTopHeaderHeight = 110.0,
    this.maxTopHeaderHeight = 200.0,
    super.key,
  });

  final Widget child;
  final double topSpacingFraction;
  final double minTopHeaderHeight;
  final double maxTopHeaderHeight;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF7A5AF8),
        body: SafeArea(
          top: false,
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final screenHeight = constraints.maxHeight;
              final topHeaderHeight = (screenHeight * topSpacingFraction).clamp(
                minTopHeaderHeight,
                maxTopHeaderHeight,
              );

              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: screenHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: topHeaderHeight),
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(32),
                              ),
                            ),
                            padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                            child: child,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
