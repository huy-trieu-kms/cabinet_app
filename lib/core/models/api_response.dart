class ApiResponse<T> {
  final bool isSuccessful;
  final T? resultObj;
  final String? message;

  ApiResponse({required this.isSuccessful, this.resultObj, this.message});

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) {
    return ApiResponse(
      isSuccessful: json['isSuccessed'] as bool,
      resultObj: json['resultObj'] != null
          ? fromJsonT(json['resultObj'])
          : null,
      message: json['message'] as String?,
    );
  }
}
