import 'package:elite_academy/features/services/data/models/service_model.dart';

abstract class ServicesRemoteDataSource {
  Future<List<ServiceModel>> getServices({String? categoryId});

  Future<ServiceModel> getServiceById(String id);
}
