class FlipkartApiConfig {
  /// Get this from: Flipkart Affiliate Dashboard > Developer > API Credentials
  static const String affiliateId = 'aneesrahm';

  /// Get this from: Flipkart Affiliate Dashboard > Developer > API Credentials
  static const String affiliateToken = '7ab4e8f576264fc58287c2f06ce06766';

  /// Flipkart Affiliate API base URL
  static const String baseUrl =
      'https://affiliate-api.flipkart.net/affiliate/1.0';

  /// Validate if credentials are properly configured
  static bool get isConfigured {
    return affiliateId != 'your_affiliate_id_here' &&
        affiliateToken != 'your_affiliate_token_here' &&
        affiliateId.isNotEmpty &&
        affiliateToken.isNotEmpty;
  }
}
