String? getLastFourDigits(String? input) {
  if (input == null || input.length < 4) {
    return input; // Return the input itself if it's null or less than 4 characters
  }
  return input.substring(input.length - 4);
}
