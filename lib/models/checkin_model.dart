class CheckInModel {
  final String id;
  final String cacheId;
  final String username;
  final String note;
  final DateTime createdAt;

  const CheckInModel({
    required this.id,
    required this.cacheId,
    required this.username,
    required this.note,
    required this.createdAt,
  });

  factory CheckInModel.fromJson(Map<String, dynamic> j) => CheckInModel(
    id:        j['_id']      as String,
    cacheId:   j['cacheId']  as String,
    username:  j['username'] as String,
    note:      j['note']     as String? ?? '',
    createdAt: DateTime.fromMillisecondsSinceEpoch(
                 (j['createdAt'] as num).toInt()),
  );
}
