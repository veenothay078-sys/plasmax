import 'package:flutter/material.dart';

class OptionPage extends StatefulWidget {
  const OptionPage({super.key});

  @override
  State<OptionPage> createState() => _OptionPageState();
}

class _OptionPageState extends State<OptionPage> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );
    
    // Start animations immediately
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color headerColor = const Color(0xFFDF2C2C); // Professional red
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F7F9),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
              color: headerColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    label: 'App name: PlasmaX',
                    child: Text(
                      "PlasmaX",
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ) ?? const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Semantics(
                    label: 'App slogan: Smart banking, zero worries.',
                    child: Text(
                      "Smart banking, zero worries.",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ) ?? const TextStyle(fontSize: 16, color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, -2),
                    ),
                  ],
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                  ),
                ),
                child: SingleChildScrollView(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                    Semantics(
                      header: true,
                      label: 'Donate Plasma or Receive! Choose an option below.',
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: "Donate ",
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: headerColor,
                                  ) ?? const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFFDF2C2C)),
                            ),
                            TextSpan(
                              text: "Plasma or Receive!",
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ) ?? const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Modern Life Giver Login Card (matches provided image)
                    Center(
                      child: SizedBox(
                        width: 400,
                        child: _AnimatedOptionCard(
                          delay: 0,
                          child: _LifeGiverLoginForm(),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),
                    Center(
                      child: SizedBox(
                        width: 400,
                        child: _AnimatedOptionCard(
                          delay: 100,
                          child: _LifeReceiverLoginForm(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Expanded(
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.history),
                              label: const Text('Donation History'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: headerColor,
                                foregroundColor: Colors.white,
                                elevation: 2,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                              ).copyWith(
                                elevation: WidgetStateProperty.resolveWith<double>(
                                  (Set<WidgetState> states) {
                                    if (states.contains(WidgetState.hovered)) return 6;
                                    if (states.contains(WidgetState.pressed)) return 1;
                                    return 2;
                                  },
                                ),
                              ),
                              onPressed: () {
                                Navigator.pushNamed(context, '/donation/history');
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.admin_panel_settings),
                              label: const Text('Admin Dashboard'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black87,
                                foregroundColor: Colors.white,
                                elevation: 2,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                              ).copyWith(
                                elevation: WidgetStateProperty.resolveWith<double>(
                                  (Set<WidgetState> states) {
                                    if (states.contains(WidgetState.hovered)) return 6;
                                    if (states.contains(WidgetState.pressed)) return 1;
                                    return 2;
                                  },
                                ),
                              ),
                              onPressed: () {
                                Navigator.pushNamed(context, '/admin/dashboard');
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.help_outline),
                        label: const Text('Frequently Asked Questions'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: headerColor,
                          elevation: 2,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(color: headerColor.withValues(alpha: 0.3), width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                        ).copyWith(
                          elevation: WidgetStateProperty.resolveWith<double>(
                            (Set<WidgetState> states) {
                              if (states.contains(WidgetState.hovered)) return 4;
                              if (states.contains(WidgetState.pressed)) return 1;
                              return 2;
                            },
                          ),
                          backgroundColor: WidgetStateProperty.resolveWith<Color>(
                            (Set<WidgetState> states) {
                              if (states.contains(WidgetState.hovered)) return headerColor.withValues(alpha: 0.05);
                              return Colors.white;
                            },
                          ),
                        ),
                        onPressed: () => Navigator.pushNamed(context, '/faq'),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                    ),
                    ),
                  ),
              ),
            ),
          ),
          ],
        ),
      ),
    );
  }
}

// Add this widget to resolve the missing _LifeGiverLoginForm error
class _AnimatedOptionCard extends StatefulWidget {
  final Widget child;
  final int delay;

  const _AnimatedOptionCard({
    required this.child,
    this.delay = 0,
  });

  @override
  State<_AnimatedOptionCard> createState() => _AnimatedOptionCardState();
}

class _AnimatedOptionCardState extends State<_AnimatedOptionCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Card(
          elevation: 8,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          color: Colors.white,
          shadowColor: Colors.black.withValues(alpha: 0.1),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 28),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class _LifeGiverLoginForm extends StatefulWidget {
  @override
  State<_LifeGiverLoginForm> createState() => _LifeGiverLoginFormState();
}

class _LifeGiverLoginFormState extends State<_LifeGiverLoginForm>
    with SingleTickerProviderStateMixin {
  late AnimationController _iconController;
  late Animation<double> _iconScale;

  @override
  void initState() {
    super.initState();
    _iconController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _iconScale = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _iconController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _iconController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        MouseRegion(
          onEnter: (_) => _iconController.forward(),
          onExit: (_) => _iconController.reverse(),
          child: ScaleTransition(
            scale: _iconScale,
            child: Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFF388E3C).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.volunteer_activism, size: 48, color: Color(0xFF388E3C)),
            ),
          ),
        ),
        SizedBox(height: 14),
        Text(
          "Life Giver",
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Color(0xFF388E3C),
              ) ??
              TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF388E3C)),
        ),
        SizedBox(height: 8),
        Text(
          "Donate plasma and save lives.",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Color(0xFF757575),
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 18),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: ElevatedButton.icon(
            icon: Icon(Icons.login),
            label: Text("Continue as Life Giver"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF388E3C),
              foregroundColor: Colors.white,
              elevation: 3,
              padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              textStyle: TextStyle(fontWeight: FontWeight.w600),
            ).copyWith(
              elevation: WidgetStateProperty.resolveWith<double>(
                (Set<WidgetState> states) {
                  if (states.contains(WidgetState.hovered)) return 6;
                  if (states.contains(WidgetState.pressed)) return 1;
                  return 3;
                },
              ),
            ),
            onPressed: () {
              Navigator.pushNamed(context, "/auth");
            },
          ),
        ),
      ],
    );
  }
}

class _LifeReceiverLoginForm extends StatefulWidget {
  @override
  State<_LifeReceiverLoginForm> createState() => _LifeReceiverLoginFormState();
}

class _LifeReceiverLoginFormState extends State<_LifeReceiverLoginForm>
    with SingleTickerProviderStateMixin {
  late AnimationController _iconController;
  late Animation<double> _iconScale;

  @override
  void initState() {
    super.initState();
    _iconController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _iconScale = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _iconController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _iconController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        MouseRegion(
          onEnter: (_) => _iconController.forward(),
          onExit: (_) => _iconController.reverse(),
          child: ScaleTransition(
            scale: _iconScale,
            child: Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFF1976D2).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.local_hospital, size: 48, color: Color(0xFF1976D2)),
            ),
          ),
        ),
        SizedBox(height: 14),
        Text(
          "Life Receiver",
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Color(0xFF1976D2),
              ) ??
              TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1976D2)),
        ),
        SizedBox(height: 8),
        Text(
          "Receive plasma when you need it most.",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Color(0xFF757575),
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 18),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: ElevatedButton.icon(
            icon: Icon(Icons.arrow_forward),
            label: Text("Continue as Life Receiver"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF1976D2),
              foregroundColor: Colors.white,
              elevation: 3,
              padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              textStyle: TextStyle(fontWeight: FontWeight.w600),
            ).copyWith(
              elevation: WidgetStateProperty.resolveWith<double>(
                (Set<WidgetState> states) {
                  if (states.contains(WidgetState.hovered)) return 6;
                  if (states.contains(WidgetState.pressed)) return 1;
                  return 3;
                },
              ),
            ),
            onPressed: () {
              Navigator.pushNamed(context, "/receiver/option");
            },
          ),
        ),
      ],
    );
  }
}

