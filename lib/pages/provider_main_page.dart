import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui';
import 'provider_dashboard.dart';
import 'provider_services_page.dart';
import 'provider_agenda_page.dart';
import 'provider_profile_page.dart';

class ProviderMainPage extends StatefulWidget {
  const ProviderMainPage({super.key});

  @override
  State<ProviderMainPage> createState() => _ProviderMainPageState();
}

class _ProviderMainPageState extends State<ProviderMainPage> {
  int _currentIndex = 0;

  final List<IconData> _icons = [
    Icons.home_rounded,
    Icons.business_rounded,
    Icons.calendar_month_rounded,
    Icons.person_rounded,
  ];

  final List<IconData> _outlinedIcons = [
    Icons.home_outlined,
    Icons.business_outlined,
    Icons.calendar_month_outlined,
    Icons.person_outline_rounded,
  ];

  final List<String> _labels = ['Home', 'Services', 'Agenda', 'Profile'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: _currentIndex == 0
          ? ProviderDashboard(
              onTabChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
            )
          : _getPage(_currentIndex),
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
                    Color(0xFF064e3b),
                    Color(0xFF047857),
                  ],
                ),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF064e3b).withOpacity(0.35),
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
                          color: isSelected ? Colors.white : Colors.transparent,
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
                              ? const Color(0xFF047857)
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

  Widget _getPage(int index) {
    switch (index) {
      case 1:
        return const ProviderServicesPage();
      case 2:
        return const ProviderAgendaPage();
      case 3:
        return const ProviderProfilePage();
      default:
        return const ProviderDashboard();
    }
  }
}
