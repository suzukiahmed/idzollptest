# Flipkart Stock Checking Integration

This feature automatically checks product stock status on Flipkart for card deals where the service provider is "Flipkart".

## Setup Instructions

### 1. Configure Flipkart Affiliate Credentials

1. **Register as Flipkart Affiliate:**

   - Visit: https://affiliate.flipkart.com/
   - Sign up for a Flipkart affiliate account
   - Complete the registration process

2. **Get API Credentials:**

   - Log into your Flipkart affiliate dashboard
   - Navigate to: **Developer** > **API Credentials**
   - Copy your Affiliate ID and Affiliate Token

3. **Update Configuration:**
   - Open: `lib/app/core/config/flipkart_config.dart`
   - Replace placeholder values:
   ```dart
   static const String affiliateId = 'your_actual_affiliate_id';
   static const String affiliateToken = 'your_actual_affiliate_token';
   ```

### 2. How It Works

- **Automatic Detection:** When viewing a card deal with service = "flipkart", the app automatically checks stock status
- **Real-time Updates:** Stock status is fetched from Flipkart's API when the detail screen loads
- **Visual Indicators:**
  - 🔴 Red badge: "Out of Stock on Flipkart"
  - 🟢 Green badge: "In Stock on Flipkart"
  - 🔄 Loading spinner while checking
  - ⚠️ Warning icon if check fails

### 3. Implementation Details

**Files Created/Modified:**

- `lib/app/core/services/flipkart_service.dart` - API service for Flipkart
- `lib/app/core/config/flipkart_config.dart` - Configuration file
- `lib/app/screens/card_deals/provider/flipkart_stock_provider.dart` - State management
- `lib/app/screens/card_deals/widgets/flipkart_stock_widget.dart` - UI component
- `lib/app/screens/card_deals/view/card_deal_detail_scrn.dart` - Integration point

**API Methods:**

- `checkProductStock(productUrl)` - Primary method using product URL
- `searchProductStock(productName)` - Fallback method using product search
- `validateCredentials()` - Check if API credentials are valid

### 4. Error Handling

The system gracefully handles various error scenarios:

- Invalid or missing API credentials
- Network connectivity issues
- Invalid product URLs
- API rate limiting
- Product not found on Flipkart

### 5. Performance Considerations

- **Caching:** Results could be cached for a few minutes to reduce API calls
- **Rate Limiting:** Flipkart API has rate limits - avoid excessive calls
- **Timeout:** Requests timeout after 10 seconds to avoid blocking UI
- **Async Loading:** Stock check runs asynchronously without blocking the UI

### 6. Testing

To test the implementation:

1. Ensure credentials are configured in `flipkart_config.dart`
2. Navigate to a card deal with service = "flipkart"
3. Observe the stock status widget below the product details
4. Check app logs for API request/response details

### 7. Security Notes

- **Credentials:** Store API credentials securely (consider using env variables for production)
- **Rate Limiting:** Implement proper rate limiting to avoid API abuse
- **Error Messages:** Don't expose sensitive API details in user-facing error messages

## API Response Format

The Flipkart API returns product information including:

```json
{
  "productInfoList": [
    {
      "productBaseInfoV1": {
        "title": "Product Name",
        "inStock": true,
        "availability": "In Stock",
        "flipkartSellingPrice": 999
      }
    }
  ]
}
```

## Troubleshooting

**Stock check not working:**

1. Verify Flipkart credentials in config file
2. Check network connectivity
3. Ensure product URL is valid Flipkart link
4. Check app logs for detailed error messages

**API errors:**

- 401: Invalid credentials
- 404: Product not found
- 429: Rate limit exceeded
- 500: Flipkart server error

For support, check the Flipkart Affiliate API documentation: https://affiliate.flipkart.com/api-docs
