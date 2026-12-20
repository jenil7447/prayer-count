import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const String _privacyPolicyUrl =
      'https://jenil7447.github.io/prayer-count/';

  static const String _contactEmail = 'codifferent88@gmail.com ';

  Future<void> _openLink(
      BuildContext context,
      Uri uri,
      ) async {
    try {
      final launched = await launchUrl(uri);

      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open the link. Please try again.'),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open the link. Please try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Privacy Policy',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(
            Icons.privacy_tip_outlined,
            size: 52,
            color: primaryColor,
          ),

          const SizedBox(height: 12),

          const Text(
            'Privacy Policy for Prayer Count',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Last updated: September 26, 2026',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Prayer Count is a prayer and chanting counter '
                'application designed to help users count prayers '
                'or chants, save sessions, view daily records, and '
                'manage personal app settings.',
            style: TextStyle(fontSize: 15, height: 1.6),
          ),

          const SizedBox(height: 24),

          _PolicySection(
            title: '1. Information Stored by the App',
            children: const [
              Text(
                'Prayer Count stores certain information locally '
                    'on your device so that the app can provide its '
                    'features. Depending on how you use the app, '
                    'this may include:',
              ),
              SizedBox(height: 10),
              _PolicyBullet(
                text: 'Prayer or chant session names entered by you',
              ),
              _PolicyBullet(text: 'Prayer or chant counts'),
              _PolicyBullet(
                text: 'Session dates and daily prayer records',
              ),
              _PolicyBullet(text: 'Your selected target count'),
              _PolicyBullet(
                text: 'Audio and vibration preferences',
              ),
              _PolicyBullet(
                text: 'Your selected app theme preference',
              ),
            ],
          ),

          _PolicySection(
            title: '2. How Your Information Is Used',
            children: const [
              Text(
                "The information stored by Prayer Count is used "
                    "only to provide the app's functionality, such as "
                    'maintaining your counts, saved sessions, daily '
                    'history, and preferences.',
              ),
            ],
          ),

          _PolicySection(
            title: '3. Data Storage and Sharing',
            children: const [
              Text(
                'Prayer Count is designed to store the information '
                    'listed above locally on your device. Based on the '
                    'current version of the app, this information is '
                    'not transmitted to a developer-operated server or '
                    'cloud database, and the app does not require you '
                    'to create an account or sign in.',
              ),
              SizedBox(height: 10),
              Text('We do not sell your personal information.'),
            ],
          ),

          _PolicySection(
            title: '4. Permissions',
            children: const [
              Text(
                'The app may use the Android vibration capability '
                    'when you enable vibration feedback while counting. '
                    'This permission is used only to provide vibration '
                    'feedback within the app.',
              ),
            ],
          ),

          _PolicySection(
            title: '5. Third-Party Services',
            children: const [
              Text(
                'The current version of Prayer Count does not use '
                    'advertising, analytics, authentication, or a '
                    'developer-operated backend service for collecting '
                    'your app data.',
              ),
            ],
          ),

          _PolicySection(
            title: '6. Data Deletion',
            children: const [
              Text(
                "Because Prayer Count stores its app data locally "
                    'and does not maintain a user account on a '
                    'developer-operated server, there is no server-side '
                    'account or profile to delete. You can manage or '
                    "remove the app's locally stored data using "
                    "Android's device/app settings or by uninstalling "
                    'the app, subject to Android\'s handling of backups '
                    'and device data.',
              ),
            ],
          ),

          _PolicySection(
            title: "7. Children's Privacy",
            children: const [
              Text(
                'Prayer Count does not knowingly collect personal '
                    'information from children through a '
                    'developer-operated server or account system. '
                    'The app does not require users to provide personal '
                    'information to use its core counting features.',
              ),
            ],
          ),

          _PolicySection(
            title: '8. Changes to This Privacy Policy',
            children: const [
              Text(
                'This Privacy Policy may be updated from time to '
                    'time if the app\'s features, data practices, or '
                    'applicable requirements change. Any updated '
                    'version will be published on this page with a '
                    'revised "Last updated" date.',
              ),
            ],
          ),

          _PolicySection(
            title: '9. Contact Us',
            children: [
              const Text(
                'If you have questions about this Privacy Policy '
                    'or the privacy practices of Prayer Count, '
                    'please contact:',
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () => _openLink(
                  context,
                  Uri(
                    scheme: 'mailto',
                    path: _contactEmail,
                  ),
                ),
                icon: const Icon(Icons.email_outlined),
                label: const Text(_contactEmail),
                style: TextButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'View Online',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'You can also read this Privacy Policy on '
                        'our GitHub Pages website.',
                    style: TextStyle(height: 1.5),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    _privacyPolicyUrl,
                    style: TextStyle(
                      color: primaryColor,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _openLink(
                        context,
                        Uri.parse(_privacyPolicyUrl),
                      ),
                      icon: const Icon(Icons.open_in_browser),
                      label: const Text('Open Online Privacy Policy'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _PolicySection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          ...children.map(
                (child) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: DefaultTextStyle(
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: Colors.black87,
                ),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicyBullet extends StatelessWidget {
  final String text;

  const _PolicyBullet({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  '),
          Expanded(
            child: Text(text),
          ),
        ],
      ),
    );
  }
}