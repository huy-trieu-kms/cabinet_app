class Meeting {
  final String name;
  final String? code;
  final String? chuTriId;
  final int? dmPhongHopId;

  final String chuanBiNoiDung;
  final String? urlMeet;

  final DateTime thoiGianBatDau;

  final String? thoiGianDuTinh;

  final Duration? thoiGianDuTinhDuration;

  final bool isPhatTrucTiep;
  final bool isGhiHinh;
  final bool isSMS;
  final bool isEmail;

  final String videoQuality;
  final String hinhThuc;
  final String trangThai;
  final String? fileId;
  final String? id;
  final DateTime? createdDate;

  Meeting({
    required this.name,
    this.code,
    this.chuTriId,
    this.dmPhongHopId,
    required this.chuanBiNoiDung,
    this.urlMeet,
    required this.thoiGianBatDau,
    this.thoiGianDuTinh, // legacy string
    this.thoiGianDuTinhDuration, // new Duration
    required this.isPhatTrucTiep,
    required this.isGhiHinh,
    required this.isSMS,
    required this.isEmail,
    required this.videoQuality,
    required this.hinhThuc,
    required this.trangThai,
    this.fileId,
    this.id,
    this.createdDate,
  });

  factory Meeting.fromJson(Map<String, dynamic> json) {
    final startUtc = DateTime.tryParse(json['thoiGianBatDau'] ?? '');
    final startLocal = (startUtc ?? DateTime.now()).toLocal();

    final rawDur = (json['thoiGianDuTinh'] ?? '').toString();

    bool safeBool(dynamic v) {
      if (v is bool) return v;
      if (v is String) return v.toLowerCase() == 'true';
      if (v is num) return v != 0;
      return false;
    }

    return Meeting(
      name: json['name'] ?? '',
      code: json['code'],
      chuTriId: json['chuTriId'],
      dmPhongHopId: json['dmPhongHopId'],
      chuanBiNoiDung: (json['chuanBiNoiDung'] ?? '').toString(),
      urlMeet: json['urlMeet'],
      thoiGianBatDau: startLocal,
      thoiGianDuTinh: rawDur.isEmpty ? null : rawDur, // giữ nguyên
      thoiGianDuTinhDuration: _parseDuration(rawDur), // parse sẵn
      isPhatTrucTiep: safeBool(json['isPhatTrucTiep']),
      isGhiHinh: safeBool(json['isGhiHinh']),
      isSMS: safeBool(json['isSMS'] ?? json['issms']),
      isEmail: safeBool(json['isEmail']),
      videoQuality: (json['videoQuality'] ?? '').toString(),
      hinhThuc: (json['hinhThuc'] ?? '').toString(),
      trangThai: (json['trangThai'] ?? '').toString(),
      fileId: json['fileId'],
      id: json['id'],
      createdDate: DateTime.tryParse(json['createdDate'] ?? ''),
    );
  }

  /// Chuẩn hóa: luôn trả về Duration dùng cho UI
  Duration get durationVi {
    if (thoiGianDuTinhDuration != null) return thoiGianDuTinhDuration!;
    return _parseDuration(thoiGianDuTinh);
  }

  String get trangThaiVi => mapTrangThaiVi(trangThai);
  String get hinhThucVi => mapHinhThucVi(hinhThuc);

  String get gioVaThoiLuongLabel {
    final hh = thoiGianBatDau.hour.toString().padLeft(2, '0');
    final mm = thoiGianBatDau.minute.toString().padLeft(2, '0');
    return "$hh:$mm • ${formatDurationVi(durationVi)}";
  }

  StatusTone get statusTone => toneForStatus(trangThai);
}

// -------- Helpers --------

Duration _parseDuration(dynamic raw) {
  if (raw == null) return Duration.zero;
  final s = raw.toString();
  if (s.isEmpty) return Duration.zero;
  final main = s.split('.').first; // bỏ fraction nếu có
  final parts = main.split(':'); // [HH, mm, ss?]
  int h = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 0 : 0;
  int m = parts.length >= 2 ? int.tryParse(parts[1]) ?? 0 : 0;
  int sec = parts.length >= 3 ? int.tryParse(parts[2]) ?? 0 : 0;
  return Duration(hours: h, minutes: m, seconds: sec);
}

String formatDurationVi(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  if (h > 0 && m > 0) return "$h giờ $m phút";
  if (h > 0) return "$h giờ";
  return "$m phút";
}

String mapTrangThaiVi(String raw) {
  switch (raw.toUpperCase()) {
    case 'APPROVED':
      return 'Được duyệt';
    case 'WAITING':
      return 'Chờ duyệt';
    case 'REJECTED':
      return 'Từ chối';
    default:
      return raw;
  }
}

String mapHinhThucVi(String raw) {
  switch (raw.toUpperCase()) {
    case 'DISCUSS':
      return 'Thảo luận';
    case 'EXECUTIVE':
      return 'Hội nghị';
    default:
      if (raw.isEmpty) return '';
      return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }
}

enum StatusTone { success, warning, danger, neutral }

StatusTone toneForStatus(String raw) {
  switch (raw.toUpperCase()) {
    case 'APPROVED':
      return StatusTone.success;
    case 'WAITING':
      return StatusTone.warning;
    case 'REJECTED':
      return StatusTone.danger;
    default:
      return StatusTone.neutral;
  }
}

class MeetingDetailModel extends Meeting {
  final String? odataContext;

  MeetingDetailModel({
    this.odataContext,
    required super.name,
    super.code,
    super.chuTriId,
    super.dmPhongHopId,
    required super.chuanBiNoiDung,
    super.urlMeet,
    required super.thoiGianBatDau,
    super.thoiGianDuTinh,
    super.thoiGianDuTinhDuration,
    required super.isPhatTrucTiep,
    required super.isGhiHinh,
    required super.isSMS,
    required super.isEmail,
    required super.videoQuality,
    required super.hinhThuc,
    required super.trangThai,
    super.fileId,
    super.id,
    super.createdDate,
  });

  factory MeetingDetailModel.fromJson(Map<String, dynamic> json) {
    return MeetingDetailModel(
      odataContext: json['@odata.context'],
      name: json['name'] ?? '',
      code: json['code'],
      chuTriId: json['chuTriId'],
      dmPhongHopId: json['dmPhongHopId'],
      chuanBiNoiDung: (json['chuanBiNoiDung'] ?? '').toString(),
      urlMeet: json['urlMeet'],
      thoiGianBatDau:
          DateTime.tryParse(json['thoiGianBatDau'] ?? '')?.toLocal() ??
          DateTime.now(),
      thoiGianDuTinh: (json['thoiGianDuTinh'] ?? '').toString(),
      thoiGianDuTinhDuration: _parseDuration(json['thoiGianDuTinh']),
      isPhatTrucTiep: json['isPhatTrucTiep'] == true,
      isGhiHinh: json['isGhiHinh'] == true,
      isSMS: json['isSMS'] == true || json['issms'] == true,
      isEmail: json['isEmail'] == true,
      videoQuality: (json['videoQuality'] ?? '').toString(),
      hinhThuc: (json['hinhThuc'] ?? '').toString(),
      trangThai: (json['trangThai'] ?? '').toString(),
      fileId: json['fileId'],
      id: json['id'],
      createdDate: DateTime.tryParse(json['createdDate'] ?? ''),
    );
  }
}
