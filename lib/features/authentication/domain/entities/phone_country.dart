class PhoneCountry {
  const PhoneCountry({
    required this.iso,
    required this.dialCode,
    required this.nameEn,
    required this.nameAr,
  });

  final String iso;
  final String dialCode;
  final String nameEn;
  final String nameAr;

  String get flagEmoji {
    final upper = iso.toUpperCase();
    return String.fromCharCodes(
      upper.codeUnits.map((unit) => 127397 + unit),
    );
  }

  bool get isJordan => iso.toUpperCase() == 'JO';

  static const PhoneCountry jordan = PhoneCountry(
    iso: 'JO',
    dialCode: '+962',
    nameEn: 'Jordan',
    nameAr: 'الأردن',
  );

  static PhoneCountry fromDialCode(String? raw) {
    final normalized = (raw ?? '').trim();
    if (normalized.isEmpty) return jordan;
    final withPlus = normalized.startsWith('+') ? normalized : '+$normalized';
    for (final country in countries) {
      if (country.dialCode == withPlus) return country;
    }
    return jordan;
  }

  static const List<PhoneCountry> countries = [
    jordan,
    PhoneCountry(iso: 'SA', dialCode: '+966', nameEn: 'Saudi Arabia', nameAr: 'السعودية'),
    PhoneCountry(iso: 'AE', dialCode: '+971', nameEn: 'United Arab Emirates', nameAr: 'الإمارات'),
    PhoneCountry(iso: 'EG', dialCode: '+20', nameEn: 'Egypt', nameAr: 'مصر'),
    PhoneCountry(iso: 'IQ', dialCode: '+964', nameEn: 'Iraq', nameAr: 'العراق'),
    PhoneCountry(iso: 'PS', dialCode: '+970', nameEn: 'Palestine', nameAr: 'فلسطين'),
    PhoneCountry(iso: 'LB', dialCode: '+961', nameEn: 'Lebanon', nameAr: 'لبنان'),
    PhoneCountry(iso: 'SY', dialCode: '+963', nameEn: 'Syria', nameAr: 'سوريا'),
    PhoneCountry(iso: 'KW', dialCode: '+965', nameEn: 'Kuwait', nameAr: 'الكويت'),
    PhoneCountry(iso: 'QA', dialCode: '+974', nameEn: 'Qatar', nameAr: 'قطر'),
    PhoneCountry(iso: 'BH', dialCode: '+973', nameEn: 'Bahrain', nameAr: 'البحرين'),
    PhoneCountry(iso: 'OM', dialCode: '+968', nameEn: 'Oman', nameAr: 'عُمان'),
    PhoneCountry(iso: 'YE', dialCode: '+967', nameEn: 'Yemen', nameAr: 'اليمن'),
    PhoneCountry(iso: 'LY', dialCode: '+218', nameEn: 'Libya', nameAr: 'ليبيا'),
    PhoneCountry(iso: 'TN', dialCode: '+216', nameEn: 'Tunisia', nameAr: 'تونس'),
    PhoneCountry(iso: 'DZ', dialCode: '+213', nameEn: 'Algeria', nameAr: 'الجزائر'),
    PhoneCountry(iso: 'MA', dialCode: '+212', nameEn: 'Morocco', nameAr: 'المغرب'),
    PhoneCountry(iso: 'SD', dialCode: '+249', nameEn: 'Sudan', nameAr: 'السودان'),
    PhoneCountry(iso: 'MR', dialCode: '+222', nameEn: 'Mauritania', nameAr: 'موريتانيا'),
    PhoneCountry(iso: 'SO', dialCode: '+252', nameEn: 'Somalia', nameAr: 'الصومال'),
    PhoneCountry(iso: 'DJ', dialCode: '+253', nameEn: 'Djibouti', nameAr: 'جيبوتي'),
    PhoneCountry(iso: 'KM', dialCode: '+269', nameEn: 'Comoros', nameAr: 'جزر القمر'),
    PhoneCountry(iso: 'TR', dialCode: '+90', nameEn: 'Turkey', nameAr: 'تركيا'),
    PhoneCountry(iso: 'IR', dialCode: '+98', nameEn: 'Iran', nameAr: 'إيران'),
    PhoneCountry(iso: 'US', dialCode: '+1', nameEn: 'United States', nameAr: 'الولايات المتحدة'),
    PhoneCountry(iso: 'GB', dialCode: '+44', nameEn: 'United Kingdom', nameAr: 'المملكة المتحدة'),
    PhoneCountry(iso: 'DE', dialCode: '+49', nameEn: 'Germany', nameAr: 'ألمانيا'),
    PhoneCountry(iso: 'FR', dialCode: '+33', nameEn: 'France', nameAr: 'فرنسا'),
    PhoneCountry(iso: 'IT', dialCode: '+39', nameEn: 'Italy', nameAr: 'إيطاليا'),
    PhoneCountry(iso: 'ES', dialCode: '+34', nameEn: 'Spain', nameAr: 'إسبانيا'),
    PhoneCountry(iso: 'NL', dialCode: '+31', nameEn: 'Netherlands', nameAr: 'هولندا'),
    PhoneCountry(iso: 'BE', dialCode: '+32', nameEn: 'Belgium', nameAr: 'بلجيكا'),
    PhoneCountry(iso: 'SE', dialCode: '+46', nameEn: 'Sweden', nameAr: 'السويد'),
    PhoneCountry(iso: 'NO', dialCode: '+47', nameEn: 'Norway', nameAr: 'النرويج'),
    PhoneCountry(iso: 'CH', dialCode: '+41', nameEn: 'Switzerland', nameAr: 'سويسرا'),
    PhoneCountry(iso: 'AT', dialCode: '+43', nameEn: 'Austria', nameAr: 'النمسا'),
    PhoneCountry(iso: 'CA', dialCode: '+1', nameEn: 'Canada', nameAr: 'كندا'),
    PhoneCountry(iso: 'AU', dialCode: '+61', nameEn: 'Australia', nameAr: 'أستراليا'),
    PhoneCountry(iso: 'IN', dialCode: '+91', nameEn: 'India', nameAr: 'الهند'),
    PhoneCountry(iso: 'PK', dialCode: '+92', nameEn: 'Pakistan', nameAr: 'باكستان'),
    PhoneCountry(iso: 'BD', dialCode: '+880', nameEn: 'Bangladesh', nameAr: 'بنغلاديش'),
    PhoneCountry(iso: 'CN', dialCode: '+86', nameEn: 'China', nameAr: 'الصين'),
    PhoneCountry(iso: 'JP', dialCode: '+81', nameEn: 'Japan', nameAr: 'اليابان'),
    PhoneCountry(iso: 'KR', dialCode: '+82', nameEn: 'South Korea', nameAr: 'كوريا الجنوبية'),
    PhoneCountry(iso: 'RU', dialCode: '+7', nameEn: 'Russia', nameAr: 'روسيا'),
    PhoneCountry(iso: 'BR', dialCode: '+55', nameEn: 'Brazil', nameAr: 'البرازيل'),
    PhoneCountry(iso: 'MX', dialCode: '+52', nameEn: 'Mexico', nameAr: 'المكسيك'),
    PhoneCountry(iso: 'ZA', dialCode: '+27', nameEn: 'South Africa', nameAr: 'جنوب أفريقيا'),
    PhoneCountry(iso: 'NG', dialCode: '+234', nameEn: 'Nigeria', nameAr: 'نيجيريا'),
    PhoneCountry(iso: 'KE', dialCode: '+254', nameEn: 'Kenya', nameAr: 'كينيا'),
    PhoneCountry(iso: 'MY', dialCode: '+60', nameEn: 'Malaysia', nameAr: 'ماليزيا'),
    PhoneCountry(iso: 'ID', dialCode: '+62', nameEn: 'Indonesia', nameAr: 'إندونيسيا'),
    PhoneCountry(iso: 'SG', dialCode: '+65', nameEn: 'Singapore', nameAr: 'سنغافورة'),
    PhoneCountry(iso: 'PH', dialCode: '+63', nameEn: 'Philippines', nameAr: 'الفلبين'),
    PhoneCountry(iso: 'NZ', dialCode: '+64', nameEn: 'New Zealand', nameAr: 'نيوزيلندا'),
  ];
}
