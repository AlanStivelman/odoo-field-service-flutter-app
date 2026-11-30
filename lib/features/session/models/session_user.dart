import '../../../core/utils/json_utils.dart';

class SessionUser {
  const SessionUser({required this.id, required this.name, this.email = '', this.employeeId, this.teamIds = const [], this.imageUrl = ''});

  final int id;
  final String name;
  final String email;
  final int? employeeId;
  final List<int> teamIds;
  final String imageUrl;

  factory SessionUser.fromJson(Map<String, dynamic> j) => SessionUser(
        id: asInt(j['id']),
        name: asString(j['name']),
        email: asString(j['email']),
        employeeId: asIntOrNull(j['employee_id']),
        teamIds: asList(j['team_ids']).map((e) => asInt(e)).toList(),
        imageUrl: asString(j['image_url']),
      );
}
