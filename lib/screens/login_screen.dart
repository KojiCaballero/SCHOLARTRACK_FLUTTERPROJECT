import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/left_panel.dart';
import '../widgets/login_card.dart';

class LoginScreen extends StatelessWidget {
  final String? initialMessage;
  const LoginScreen({super.key, this.initialMessage});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0B1D3A), Color(0xFF1A3A6E), Color(0xFF0D2A5C)],
                  stops: [0.0, 0.6, 1.0],
                ),
              ),
            ),
            isMobile
                ? Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: LoginCard(initialMessage: initialMessage),
                    ),
                  )
                : Row(
                    children: [
                      const Expanded(child: LeftPanel()),
                      SizedBox(
                        width: 480,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(0, 40, 40, 40),
                          child: Center(child: LoginCard(initialMessage: initialMessage)),
                        ),
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}