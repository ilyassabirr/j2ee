class Meeting {
  final int id;
  final String roomName;
  final String hostUsername;
  final String createdAt;
  final bool isActive;

  Meeting({
    required this.id,
    required this.roomName,
    required this.hostUsername,
    required this.createdAt,
    required this.isActive,
  });

  factory Meeting.fromJson(Map<String, dynamic> json) {
    return Meeting(
      id: json['id'] ?? 0,
      roomName: json['roomName'] ?? 'Unknown',
      hostUsername: json['hostUsername'] ?? 'Unknown',
      createdAt: json['createdAt'] ?? '', 
      isActive: json['isActive'] ?? false,
    );
  }
}
