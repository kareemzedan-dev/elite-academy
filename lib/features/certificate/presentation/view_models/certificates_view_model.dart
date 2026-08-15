import 'package:elite_academy/features/certificate/domain/certificates_demo_data.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_item.dart';

class CertificatesViewModel {
  const CertificatesViewModel();

  List<CertificateItem> get items => CertificatesDemoData.items;
}
