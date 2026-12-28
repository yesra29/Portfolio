/// All the words on the site live here, so updating it never means digging
/// through widgets.
class Links {
  static const email = 'mailto:fyesra0@gmail.com';
  static const linkedIn = 'https://www.linkedin.com/in/yesra-fatima';
  static const github = 'https://github.com/yesra29';
  static const resume = 'Yesra_Fatima_Resume.pdf';
}

class Job {
  const Job(this.company, this.role, this.dates, this.points);

  final String company;
  final String role;
  final String dates;
  final List<(String, String)> points;
}

const jobs = [
  Job('Connct', 'Flutter App Developer, internship', 'July 2026 to now', [
    ('Redesign', 'Redesigned the entire app UI in Flutter.'),
    (
      'Card scanner',
      'Developed a business card scanner with OpenAI-powered OCR that adds the person as a connection.'
    ),
    ('Phone book import', 'Brought device contacts into the app.'),
    (
      'Flutter 3.7.1 to 3.44',
      'Migrated the app and resolved the dependency and compatibility issues.'
    ),
    ('REST APIs', 'Integrated them across app features.'),
  ]),
  Job(
      'Flutter Kanpur',
      'Mobile Lead since December 2025, Co-organizer since March 2026',
      'Volunteer', [
    ('Mobile', 'Lead mobile development for the community’s Flutter apps.'),
    ('People', 'Coordinate the contributors who build them.'),
  ]),
];

enum Art { feed, onboarding, navBar, wallpapers, map }

class Project {
  const Project(
      this.name, this.about, this.tools, this.linkLabel, this.url, this.art);

  final String name;
  final String about;
  final String tools;
  final String linkLabel;
  final String url;
  final Art art;
}

const projects = [
  Project(
    'ReadMe',
    'A blogging app for developers. I built the home feed, its filters and the rich text editor.',
    'Flutter, Supabase',
    'View on GitHub',
    'https://github.com/Flutter-Kanpur/readmeApp',
    Art.feed,
  ),
  Project(
    'Flutter Kanpur',
    'The community’s official app. I work on sign-in, onboarding and support.',
    'Flutter, Firebase, Supabase',
    'View on Google Play',
    'https://play.google.com/store/apps/details?id=com.flutterkanpur.community',
    Art.onboarding,
  ),
  Project(
    'UI Kit',
    'An open-source widget package. I developed its customizable bottom navigation bar.',
    'Flutter, Dart',
    'View on pub.dev',
    'https://pub.dev/packages/flutter_kanpur_ui_kit',
    Art.navBar,
  ),
  Project(
    'Valozone',
    'A fan-made wallpaper app for Valorant players, with search, downloads and sign-in.',
    'Flutter, Firebase',
    'View on Google Play',
    'https://play.google.com/store/apps/details?id=com.yesra.valozone',
    Art.wallpapers,
  ),
  Project(
    'Raahi',
    'A city discovery app for local markets, food spots and hidden gems across India. In progress.',
    'Flutter, Riverpod, GoRouter, Firebase',
    'View on GitHub',
    'https://github.com/yesra29/raahi',
    Art.map,
  ),
];

class Moment {
  const Moment(this.date, this.title, this.about);

  final String date;
  final String title;
  final String about;
}

const moments = [
  Moment('April 2026', 'Framework 1.0',
      'Co-organized a two-day hackathon and developer conference.'),
  Moment('September 2026', 'Axis Colleges',
      'Spoke about Flutter in a session attended by 200+ students.'),
  Moment('November 2026', 'FlutterCon India',
      'Represented Flutter Kanpur, an official community partner.'),
];

const tools = [
  'Flutter',
  'Dart',
  'Firebase',
  'Supabase',
  'REST APIs',
  'OpenAI API',
  'Git',
  'GitHub',
];
