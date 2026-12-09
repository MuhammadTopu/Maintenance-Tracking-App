enum UserRole {
  normal('normal'),
  premium('premium');

  const UserRole(this.apiValue);

  final String apiValue;

  bool get isPremium => this == UserRole.premium;

  static UserRole fromApi(String? value) {
    return value?.trim().toLowerCase() == 'premium'
        ? UserRole.premium
        : UserRole.normal;
  }
}

enum AppFeature {
  upcomingService(UserRole.normal),
  serviceIntervals(UserRole.normal),
  taskGeneration(UserRole.premium),
  receiptAttachments(UserRole.premium),
  forumSuggestions(UserRole.premium),
  shopSuggestions(UserRole.premium),
  seasonalSuggestions(UserRole.premium);

  const AppFeature(this.minimumRole);

  final UserRole minimumRole;
}