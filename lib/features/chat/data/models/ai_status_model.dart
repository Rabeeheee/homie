/// AI status response from /aistatus endpoint.
class AiStatusModel {
  final bool thinking;
  final bool hasResponse;
  final String response;
  final String animType;
  final String provider;

  const AiStatusModel({
    required this.thinking,
    required this.hasResponse,
    required this.response,
    required this.animType,
    required this.provider,
  });

  factory AiStatusModel.fromJson(Map<String, dynamic> json) {
    return AiStatusModel(
      thinking: json['thinking'] == true || json['thinking'] == 1,
      hasResponse: json['hasResponse'] == true || json['hasResponse'] == 1,
      response: json['response']?.toString() ?? '',
      animType: json['animType']?.toString() ?? 'normal',
      provider: json['provider']?.toString() ?? '',
    );
  }
}
