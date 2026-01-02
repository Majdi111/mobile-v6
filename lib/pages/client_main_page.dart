import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui';
import 'client_dashboard.dart';
import 'providers_map_page.dart';
import 'agenda_page.dart';
import 'account_page.dart';

class ClientMainPage extends StatefulWidget {
  const ClientMainPage({super.key});

  @override
  State<ClientMainPage> createState() => _ClientMainPageState();
}

class _ClientMainPageState extends State<ClientMainPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const ClientDashboard(),
    const ProvidersMapPage(),
    const AgendaPage(),
    const AccountPage(),
  ];

  final List<IconData> _icons = [
    Icons.home_rounded,
    Icons.location_on_rounded,
    Icons.calendar_month_rounded,
    Icons.person_rounded,
  ];

  final List<IconData> _outlinedIcons = [
    Icons.home_outlined,
    Icons.location_on_outlined,
    Icons.calendar_month_outlined,
    Icons.person_outline_rounded,
  ];

  final List<String> _labels = ['Home', 'Map', 'Agenda', 'Profile'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(60, 0, 60, 25),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0a0a1a),
                    Color(0xFF12122a),
                    Color(0xFF1a1a3e),
                    Color(0xFF251a4a),
                  ],
                  stops: [0.0, 0.3, 0.6, 1.0],
                ),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 30,
                    spreadRadius: 0,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(4, (index) {
                    final isSelected = _currentIndex == index;
                    return GestureDetector(
                    onTap: () {
                      if (index == _currentIndex) return;
                      HapticFeedback.selectionClick();
                      setState(() => _currentIndex = index);
                    },
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.3),
                                  blurRadius: 15,
                                  spreadRadius: 0,
                                  offset: const Offset(0, 5),
                                ),
                              ]
                            : null,
                      ),
                      child: Icon(
                        isSelected ? _icons[index] : _outlinedIcons[index],
                        color: isSelected
                            ? const Color(0xFF1a1a3e)
                            : Colors.white.withOpacity(0.6),
                        size: 24,
                      ),
                    ),
                  );
                }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
