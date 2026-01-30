class ApiResponse {
  final int code;
  final String message;
  final List<Section> data;

  ApiResponse({required this.code, required this.message, required this.data});

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      code: json['code'],
      message: json['message'] ?? '',
      data:
          (json['data'] as List?)?.map((e) => Section.fromJson(e)).toList() ??
          [],
    );
  }
}

class Section {
  final String id;
  final int lytId;
  final String lyt;
  final int grid;
  final int gridType;
  final String pId;
  final bool? shVwAll;
  final bool? autoScroll;
  final String? txt; // Title
  final String? ic; // Icon/Logo
  final List<ContentItem> cnt;

  Section({
    required this.id,
    required this.lytId,
    required this.lyt,
    required this.grid,
    required this.gridType,
    required this.pId,
    this.shVwAll,
    this.autoScroll,
    this.txt,
    this.ic,
    required this.cnt,
  });

  factory Section.fromJson(Map<String, dynamic> json) {
    return Section(
      id: json['id']?.toString() ?? '',
      lytId: json['lytId'] ?? 0,
      lyt: json['lyt'] ?? '',
      grid: json['grid'] ?? 0,
      gridType: json['gridType'] ?? 0,
      pId: json['pId']?.toString() ?? '',
      shVwAll: json['shVwAll'],
      autoScroll: json['autoScroll'],
      txt: json['txt'],
      ic: json['ic'],
      cnt:
          (json['cnt'] as List?)
              ?.map((e) => ContentItem.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class ContentItem {
  final int id;
  final String? img;
  final String? txt;
  final int? tpId;
  final bool? isPrm;
  final int? rId;
  final String? ff;
  final int? wtcDur;
  final int? videoDuration;
  final String? videoFile;
  final String? videoTitle;

  ContentItem({
    required this.id,
    this.img,
    this.txt,
    this.tpId,
    this.isPrm,
    this.rId,
    this.ff,
    this.wtcDur,
    this.videoDuration,
    this.videoFile,
    this.videoTitle,
  });

  factory ContentItem.fromJson(Map<String, dynamic> json) {
    return ContentItem(
      id: json['id'] ?? 0,
      img: json['img'] ?? json['ic'], // Map 'ic' to 'img' for categories
      txt: json['txt'],
      tpId: json['tpId'],
      isPrm: json['isPrm'],
      rId: json['rId'],
      ff: json['ff'],
      wtcDur: json['wtcDur'],
      videoDuration: json['videoDuration'],
      videoFile: json['video_file'],
      videoTitle: json['video_title'],
    );
  }
}
