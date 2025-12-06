import 'package:url_launcher/url_launcher.dart';

launcUrlFunc(String url) async {
  var urlLink = Uri.parse(url);
  if (!await launchUrl(urlLink)) {
    throw 'Could not redirect';
  }
}
