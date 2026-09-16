import 'package:flutter_test/flutter_test.dart';
import 'package:elite_academy/features/support/data/models/contact_settings_model.dart';
import 'package:elite_academy/features/support/domain/entities/contact_launch_targets.dart';
import 'package:elite_academy/features/support/presentation/cubits/contact_us_cubit.dart';

void main() {
  const productionPayload = {
    'contactPhone': '+962790000000',
    'contactWhatsapp': '+962790000000',
    'contactEmail': 'support@eliteacademy.test',
    'workingHoursText': 'الأحد - الخميس، 9 صباحاً - 5 مساءً',
    'socialLinks': [
      {
        'url': 'https://instagram.com/eliteacademy',
        'icon': 'instagram',
        'isActive': true,
        'label': 'Instagram',
      },
      {
        'url': 'https://facebook.com/eliteacademy',
        'icon': 'facebook',
        'isActive': true,
        'label': 'Facebook',
      },
    ],
  };

  test('parses production GET /guest/settings/contact payload', () {
    final model = ContactSettingsModel.fromJson(productionPayload);
    expect(model.phone, '+962790000000');
    expect(model.whatsapp, '+962790000000');
    expect(model.email, 'support@eliteacademy.test');
    expect(model.workingHours, 'الأحد - الخميس، 9 صباحاً - 5 مساءً');
    expect(model.instagram, 'https://instagram.com/eliteacademy');
  });

  test('builds real tel, WhatsApp, mailto, and Instagram launch URIs', () {
    expect(
      ContactLaunchTargets.tel('+962790000000'),
      Uri.parse('tel:+962790000000'),
    );
    expect(
      ContactLaunchTargets.whatsapp('+962790000000'),
      Uri.parse('https://wa.me/962790000000'),
    );
    expect(
      ContactLaunchTargets.email('support@eliteacademy.test'),
      Uri.parse('mailto:support@eliteacademy.test'),
    );
    expect(
      ContactLaunchTargets.web('https://instagram.com/eliteacademy'),
      Uri.parse('https://instagram.com/eliteacademy'),
    );
  });

  test('maps only backend-backed channels including WhatsApp', () {
    final channels = ContactUsCubit.mapChannels(
      ContactSettingsModel.fromJson(productionPayload),
    );
    expect(channels.map((c) => c.titleKey).toList(), [
      'contact_call_us',
      'contact_whatsapp',
      'contact_email',
      'contact_instagram',
    ]);
    expect(
      channels.firstWhere((c) => c.titleKey == 'contact_whatsapp').uri,
      Uri.parse('https://wa.me/962790000000'),
    );
  });

  test('omits channels when backend values are missing', () {
    final channels = ContactUsCubit.mapChannels(const ContactSettingsModel());
    expect(channels, isEmpty);
  });
}
