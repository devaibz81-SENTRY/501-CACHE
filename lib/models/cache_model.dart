import 'package:latlong2/latlong.dart';

class CacheModel {
  final String id;
  final String username;
  final double lat;
  final double lng;
  final String message;
  final String emoji;
  final String? photo;
  final String? serverId;
  final int checkInCount;
  final DateTime createdAt;

  const CacheModel({
    required this.id,
    required this.username,
    required this.lat,
    required this.lng,
    required this.message,
    required this.emoji,
    this.photo,
    this.serverId,
    required this.checkInCount,
    required this.createdAt,
  });

  LatLng get location => LatLng(lat, lng);

  factory CacheModel.fromJson(Map<String, dynamic> j) => CacheModel(
    id:           j['_id']          as String,
    username:     j['username']     as String,
    lat:          (j['lat'] as num).toDouble(),
    lng:          (j['lng'] as num).toDouble(),
    message:      j['message']      as String,
    emoji:        j['emoji']        as String? ?? '🌴',
    photo:        j['photo']        as String?,
    serverId:     j['serverId']     as String?,
    checkInCount: (j['checkInCount'] as num?)?.toInt() ?? 0,
    createdAt:    DateTime.fromMillisecondsSinceEpoch(
                    (j['createdAt'] as num).toInt()),
  );

  Map<String, dynamic> toJson() => {
    '_id':          id,
    'username':     username,
    'lat':          lat,
    'lng':          lng,
    'message':      message,
    'emoji':        emoji,
    if (photo != null) 'photo': photo,
    'checkInCount': checkInCount,
    'createdAt':    createdAt.millisecondsSinceEpoch,
  };
}
