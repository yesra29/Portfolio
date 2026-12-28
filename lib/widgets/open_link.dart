import 'package:url_launcher/url_launcher.dart';

/// Opens a full link, or a file that is served next to the site.
Future<void> openLink(String url) => launchUrl(Uri.base.resolve(url));
