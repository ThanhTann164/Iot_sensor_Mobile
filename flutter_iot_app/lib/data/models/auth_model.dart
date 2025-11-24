class AuthModel {
  final String accessToken;
  final String? refreshToken;
  final int userId;
  final String username;
  final String? email;

  AuthModel({
    required this.accessToken,
    this.refreshToken,
    required this.userId,
    required this.username,
    this.email,
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    return AuthModel(
      accessToken: json['access_token'] as String? ?? json['token'] as String,
      refreshToken: json['refresh_token'] as String?,
      userId: json['user_id'] as int? ?? json['id'] as int,
      username: json['username'] as String,
      email: json['email'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'user_id': userId,
      'username': username,
      'email': email,
    };
  }
}


