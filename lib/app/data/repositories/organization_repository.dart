import '../models/organization_model.dart';
import '../providers/organization_provider.dart';

class OrganizationRepository {
  final OrganizationProvider _provider = OrganizationProvider();

  /// 获取组织机构树
  Future<List<OrganizationModel>> getOrganizationTree() async {
    return await _provider.getOrganizationTree();
  }
}
