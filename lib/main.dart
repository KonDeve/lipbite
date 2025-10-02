import 'package:flutter/material.dart';
import 'screens/game_screen.dart';

void main() {
  runApp(const LipBitesApp());
}

class LipBitesApp extends StatelessWidget {
  const LipBitesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LipBites',
      theme: ThemeData(
        fontFamily: 'Arial',
        primarySwatch: Colors.green,
      ),
      home: const LipBitesHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class LipBitesHomePage extends StatefulWidget {
  const LipBitesHomePage({super.key});

  @override
  State<LipBitesHomePage> createState() => _LipBitesHomePageState();
}

class _LipBitesHomePageState extends State<LipBitesHomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 20), // 20 seconds for full cycle
      vsync: this,
    );
    
    _animation = Tween<double>(
      begin: -0.2, // Start position (left)
      end: 0.2,    // End position (right)
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    // Start the animation and repeat it back and forth
    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: const AssetImage('assets/Background/Loading Screen Panorama.png'),
                fit: BoxFit.cover,
                alignment: Alignment(_animation.value, 0), // Animate horizontally
              ),
            ),
            child: child,
          );
        },
        child: SafeArea(
          child: Column(
            children: [
              // Top section with logo and branding
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.only(top: 40.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // LipBites Logo
                      Center(
                        child: Image.asset(
                          'assets/Others/LipBites Logo.png',
                          height: 400,
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              
              // Bottom section with start button
              Expanded(
                flex: 1,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 60.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // START Button
                      Center(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                spreadRadius: 2,
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const GameScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4CAF50),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 15,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                              side: const BorderSide(
                                color: Color(0xFF2E7D32),
                                width: 3,
                              ),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'START',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
