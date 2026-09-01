import 'package:flutter/material.dart';

class GetStarted extends StatefulWidget {
  final VoidCallback? toggleTheme;
  final bool? isDarkMode;
  const GetStarted({super.key, this.toggleTheme, this.isDarkMode});

  @override
  State<GetStarted> createState() => _GetStartedState();
}

class _GetStartedState extends State<GetStarted>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<Offset> _cardOffset;

  static const Color _headerColor = Color(0xFFDF2C2C);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    )..forward();

    _logoScale = Tween<double>(begin: 1.08, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _logoOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.05, 0.55, curve: Curves.easeOut)),
    );

    _cardOffset = Tween<Offset>(begin: const Offset(0, 0.14), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.25, 1.0, curve: Curves.easeOutCubic)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = Theme.of(context).scaffoldBackgroundColor;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode == true ? Icons.light_mode : Icons.dark_mode),
            tooltip: widget.isDarkMode == true ? 'Switch to light mode' : 'Switch to dark mode',
            onPressed: widget.toggleTheme,
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            width: double.infinity,
            height: double.infinity,
            color: backgroundColor,
            child: Column(
              children: [
                Expanded(
                  flex: 1,
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFED4D4D), _headerColor],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: FadeTransition(
                          opacity: _logoOpacity,
                          child: ScaleTransition(
                            scale: _logoScale,
                            child: Image.asset(
                              'assets/images/get_started_img.png',
                              height: 120,
                              semanticLabel: 'Get Started Illustration',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: SlideTransition(
                    position: _cardOffset,
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(32),
                          topRight: Radius.circular(32),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 8,
                            offset: Offset(0, -2),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Semantics(
                              header: true,
                              label: 'App name: PlasmaX',
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 300),
                                opacity: _controller.value >= 0.35 ? 1 : 0,
                                child: Text(
                                  'PlasmaX',
                                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ) ?? const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Semantics(
                              label: 'App description: Helping people donate and receive plasma easily and safely. Making sure plasma is available when it\'s needed the most.',
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 300),
                                opacity: _controller.value >= 0.45 ? 1 : 0,
                                child: Text(
                                  'Helping people donate and receive plasma easily and safely.\nMaking sure plasma is available when it\'s needed the most.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        color: Colors.black54,
                                        fontSize: 16,
                                      ) ?? const TextStyle(fontSize: 16, color: Colors.black54),
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            Semantics(
                              button: true,
                              label: 'Get Started button',
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 320),
                                opacity: _controller.value >= 0.6 ? 1 : 0,
                                child: SizedBox(
                                  width: 220,
                                  height: 52,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _headerColor,
                                      foregroundColor: Colors.white,
                                      elevation: 5,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                                    ),
                                    onPressed: () {
                                      Navigator.pushReplacementNamed(context, "/option");
                                    },
                                    child: const Text('Get Started'),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

