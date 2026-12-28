import 'package:flutter/material.dart';

import 'sections/about_section.dart';
import 'sections/community_section.dart';
import 'sections/contact_section.dart';
import 'sections/experience_section.dart';
import 'sections/hero_section.dart';
import 'sections/projects_section.dart';
import 'theme/loadout.dart';
import 'widgets/cut.dart';
import 'widgets/nav_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scroll = ScrollController();
  final _experience = GlobalKey();
  final _projects = GlobalKey();
  final _community = GlobalKey();
  final _about = GlobalKey();
  final _contact = GlobalKey();

  Duration get _pace => Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 1 : 650);

  void _goTo(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(target,
        duration: _pace, curve: Curves.easeInOutCubic);
  }

  void _goTop() =>
      _scroll.animateTo(0, duration: _pace, curve: Curves.easeInOutCubic);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = LoadoutScope.of(context);
    return Scaffold(
      body: Column(
        children: [
          NavBar(
            scroll: _scroll,
            onTop: _goTop,
            links: {
              'Experience': () => _goTo(_experience),
              'Projects': () => _goTo(_projects),
              'Community': () => _goTo(_community),
              'About': () => _goTo(_about),
              'Contact': () => _goTo(_contact),
            },
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scroll,
              child: Column(
                children: [
                  HeroSection(onSeeProjects: () => _goTo(_projects)),
                  Slash(from: c.hero, to: c.one),
                  ExperienceSection(key: _experience),
                  Slash(from: c.one, to: paper, flip: true),
                  ProjectsSection(key: _projects),
                  Slash(from: paper, to: c.two),
                  CommunitySection(key: _community),
                  Slash(from: c.two, to: c.three, flip: true),
                  AboutSection(key: _about),
                  Slash(from: c.three, to: c.hero),
                  ContactSection(key: _contact),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
