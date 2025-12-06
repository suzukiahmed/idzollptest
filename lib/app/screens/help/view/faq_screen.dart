import 'package:flutter/material.dart';
import 'package:idzo_lite/app/screens/help/model/faq_data_model.dart';

class FAQScreen extends StatefulWidget {
  const FAQScreen({Key? key}) : super(key: key);

  @override
  State<FAQScreen> createState() => _FAQScreenState();
}

class _FAQScreenState extends State<FAQScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int? _expandedIndex;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  final List<FAQItem> _allFaqItems = [
    FAQItem(
      question: 'Why You Should Use IDZO',
      answer: '''
IDZO is not about having us place personal orders for you on sites like Flipkart or Amazon. Instead, we offer you a way to earn significant benefits by placing orders for our partners using your own payment methods. When you complete these orders, you receive:

• Cash Rewards: A reward amount is added directly to your original transaction value.
• Credit Card Points: Earn reward points on your credit card, which you can later redeem for cash or other benefits.
• Credit Score Improvement: A major advantage is the potential to improve your CIBIL score, making it easier for you to secure loans in the future.
''',
    ),
    FAQItem(
      question: 'What Kind of Orders Will I Be Asked to Place?',
      answer: '''
The majority of order requests will be for smartphones across various categories and price points. We may also occasionally post requests for other high-value electronics like televisions, laptops, and home appliances.
''',
    ),
    FAQItem(
      question: 'Why Buy a Gift Card on IDZO?',
      answer: '''
Why pay full price when you can get a discount? IDZO is a marketplace where sellers can list their unused or unwanted gift cards and vouchers at a discounted price. This allows buyers to save money and gives sellers a way to liquidate their unwanted cards. All transactions are managed directly by our verified team, ensuring safety and security. We also handle any disputes that may arise on your behalf.
''',
    ),
    FAQItem(
      question: 'What Types of Gift Cards Are Available?',
      answer: '''
IDZO features gift cards from almost all popular brands. Our app prominently highlights the gift cards available at the highest discounts.
''',
    ),
    FAQItem(
      question: 'Why Do I See the Same Brand with Different Prices?',
      answer: '''
Each listing on our platform is posted by an individual seller. Therefore, you will see multiple listings for the same brand gift card, each with its own price. You are free to choose the listing that offers the best price and terms for you.
''',
    ),
    FAQItem(
      question: 'Why Do I See the Same Deal Listed Multiple Times?',
      answer: '''
You may notice the same card deal listed more than once, sometimes with the same commission. This is because our partners are located in different areas and require deliveries to different addresses. We list them multiple times to match these specific location needs.
''',
    ),
    FAQItem(
      question: 'Are There Any Hidden Fees?',
      answer: '''
No. The price you see in the post is the final price you pay. There are no additional taxes, processing fees, or transaction charges. Furthermore, 100% of the amount is paid to the seller, as IDZO does not charge them any processing fees.
''',
    ),
    FAQItem(
      question: 'Can I Communicate Directly with Buyers or Sellers?',
      answer: '''
To protect the privacy of all our users, we do not share contact details for buyers or sellers. For any questions, please reach out directly to our dedicated support team.
''',
    ),
    FAQItem(
      question: 'When Will I Receive My Payment?',
      answer: '''
Your earnings are transferred directly to the bank account you have registered with us.

• For credit card deals, payment is typically released within 48 hours of the order being marked "out for delivery" in our app. Please note that this 48-hour period excludes bank holidays.
''',
    ),
    FAQItem(
      question: 'What is the Gifting Platform?',
      answer: '''
The Gifting Platform is a dedicated space within IDZO that connects sellers of online gift cards and coupons with buyers. You can list your coupons and gift cards for free; a platform fee is only deducted once a sale is completed. Every transaction on the Gifting Platform is backed and verified by the IDZO team for your security.
''',
    ),
  ];

  List<FAQItem> get _filteredFaqItems {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _allFaqItems;
    return _allFaqItems
        .where((item) =>
            item.question.toLowerCase().contains(q) ||
            item.answer.toLowerCase().contains(q))
        .toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Text(
                      'Frequently Asked Questions',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search your questions...',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    prefixIcon: Icon(Icons.search,
                        color: Theme.of(context).primaryColor),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, color: Colors.grey[600]),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: false,
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: Theme.of(context).primaryColor.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQCard(BuildContext context, FAQItem item, int index) {
    final isExpanded = _expandedIndex == index;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              setState(() {
                _expandedIndex = isExpanded ? null : index;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color:
                                Theme.of(context).primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.help_outline_rounded,
                            color: Theme.of(context).primaryColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            item.question,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        AnimatedRotation(
                          duration: const Duration(milliseconds: 300),
                          turns: isExpanded ? 0.5 : 0,
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Theme.of(context).primaryColor,
                            size: 28,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedCrossFade(
                    firstChild: const SizedBox.shrink(),
                    secondChild: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 1,
                            color: Colors.grey[200],
                            margin: const EdgeInsets.only(bottom: 16),
                          ),
                          Text(
                            item.answer.trim(),
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.grey[700],
                              height: 1.6,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    crossFadeState: isExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 300),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredFaqItems;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 80,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No results found',
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try searching with different keywords',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      return _buildFAQCard(context, items[index], index);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
