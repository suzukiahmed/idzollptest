import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Model for credit card
class CreditCard {
  final String id;
  final String bankName;
  final String cardNumber;
  final String holderName;
  final String expiryDate;
  final String cardType; // Visa, Mastercard, etc.
  final Color cardColor;

  CreditCard({
    required this.id,
    required this.bankName,
    required this.cardNumber,
    required this.holderName,
    required this.expiryDate,
    required this.cardType,
    required this.cardColor,
  });
}

// Provider for user's credit cards
final userCardsProvider = Provider<List<CreditCard>>((ref) {
  // Mock data - in a real app, this would come from an API or database
  return [
    CreditCard(
      id: '1',
      bankName: 'HDFC Bank',
      cardNumber: '•••• •••• •••• 4582',
      holderName: 'John Doe',
      expiryDate: '05/28',
      cardType: 'Visa',
      cardColor: const Color(0xFF1E3A8A),
    ),
    CreditCard(
      id: '2',
      bankName: 'ICICI Bank',
      cardNumber: '•••• •••• •••• 7865',
      holderName: 'John Doe',
      expiryDate: '09/27',
      cardType: 'Mastercard',
      cardColor: const Color(0xFF8A1E3A),
    ),
    CreditCard(
      id: '3',
      bankName: 'SBI Card',
      cardNumber: '•••• •••• •••• 2345',
      holderName: 'John Doe',
      expiryDate: '11/26',
      cardType: 'RuPay',
      cardColor: const Color(0xFF3A8A1E),
    ),
  ];
});

class MyCardsScreen extends ConsumerStatefulWidget {
  const MyCardsScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _MyCardsScreenState();
}

class _MyCardsScreenState extends ConsumerState<MyCardsScreen> {
  @override
  Widget build(BuildContext context) {
    final cards = ref.watch(userCardsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cards'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () {
              // TODO: Navigate to add new card screen
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Add new card functionality coming soon')),
              );
            },
          ),
        ],
      ),
      body: cards.isEmpty
          ? const _EmptyCardsView()
          : _CardsListView(cards: cards),
    );
  }
}

class _EmptyCardsView extends StatelessWidget {
  const _EmptyCardsView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.credit_card_off,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No cards added yet',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first credit card to start',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Add New Card'),
            onPressed: () {
              // TODO: Navigate to add card screen
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Add new card functionality coming soon')),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CardsListView extends StatelessWidget {
  final List<CreditCard> cards;

  const _CardsListView({required this.cards});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Credit Cards',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Manage all your credit cards in one place',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: cards.length,
              itemBuilder: (context, index) {
                final card = cards[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: _CreditCardWidget(card: card),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CreditCardWidget extends StatelessWidget {
  final CreditCard card;

  const _CreditCardWidget({required this.card});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // TODO: Navigate to card details
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Card details for ${card.bankName}')),
        );
      },
      child: Container(
        height: 204,
        decoration: BoxDecoration(
          color: card.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Card decoration elements
            Positioned(
              right: -50,
              top: -20,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
            ),
            Positioned(
              left: -30,
              bottom: -30,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
            ),
            // Card content
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        card.bankName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        card.cardType,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Text(
                    card.cardNumber,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'CARD HOLDER',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            card.holderName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'EXPIRES',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "XX/XX",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
