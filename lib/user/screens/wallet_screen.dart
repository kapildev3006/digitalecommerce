import 'package:flutter/material.dart';
import 'dart:ui';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  double _balance = 1234.56;
  int _points = 5420;
  int _selectedTab = 0;

  final List<Map<String, dynamic>> _transactions = [
    {
      'id': 'TXN001',
      'type': 'purchase',
      'title': 'Premium UI Kit',
      'date': '18 Dec 2024',
      'time': '10:30 AM',
      'amount': -49.0,
      'icon': Icons.shopping_bag_rounded,
      'color': const Color(0xFF6366F1),
    },
    {
      'id': 'TXN002',
      'type': 'credit',
      'title': 'Wallet Top-up',
      'date': '17 Dec 2024',
      'time': '2:15 PM',
      'amount': 500.0,
      'icon': Icons.add_circle_rounded,
      'color': const Color(0xFF2DD4BF),
    },
    {
      'id': 'TXN003',
      'type': 'purchase',
      'title': 'Website Template',
      'date': '16 Dec 2024',
      'time': '4:45 PM',
      'amount': -39.0,
      'icon': Icons.desktop_windows_rounded,
      'color': const Color(0xFFF43F5E),
    },
    {
      'id': 'TXN004',
      'type': 'refund',
      'title': 'Order Refund',
      'date': '15 Dec 2024',
      'time': '11:20 AM',
      'amount': 29.0,
      'icon': Icons.refresh_rounded,
      'color': const Color(0xFFFB923C),
    },
    {
      'id': 'TXN005',
      'type': 'purchase',
      'title': 'Icon Pack Pro',
      'date': '14 Dec 2024',
      'time': '9:00 AM',
      'amount': -19.0,
      'icon': Icons.grid_view_rounded,
      'color': const Color(0xFF8B5CF6),
    },
    {
      'id': 'TXN006',
      'type': 'withdraw',
      'title': 'Bank Withdrawal',
      'date': '13 Dec 2024',
      'time': '3:30 PM',
      'amount': -200.0,
      'icon': Icons.account_balance_rounded,
      'color': const Color(0xFF64748B),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                backgroundColor: Colors.transparent,
                expandedHeight: 120,
                floating: true,
                pinned: true,
                elevation: 0,
                leadingWidth: 80,
                leading: Padding(
                  padding: const EdgeInsets.only(left: 20, top: 8, bottom: 8),
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withOpacity(0.05),
                      foregroundColor: const Color(0xFF1E293B),
                      side: BorderSide(color: Colors.black.withOpacity(0.1)),
                    ),
                  ),
                ),
                title: const Text(
                  'My Digital Wallet',
                  style: TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                centerTitle: true,
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(
                      right: 20,
                      top: 8,
                      bottom: 8,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.black.withOpacity(0.1),
                        ),
                      ),
                      child: PopupMenuButton<String>(
                        onSelected: (value) {
                          switch (value) {
                            case 'cards':
                              _showCardsDialog();
                              break;
                            case 'limits':
                              _showLimitsDialog();
                              break;
                            case 'support':
                              _showSupportDialog();
                              break;
                          }
                        },
                        icon: const Icon(
                          Icons.more_horiz_rounded,
                          color: Color(0xFF1E293B),
                        ),
                        offset: const Offset(0, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        itemBuilder: (context) => [
                          _buildPopupItem(
                            'cards',
                            Icons.credit_card_rounded,
                            'Manage Cards',
                          ),
                          _buildPopupItem(
                            'limits',
                            Icons.speed_rounded,
                            'Limits',
                          ),
                          _buildPopupItem(
                            'support',
                            Icons.help_outline_rounded,
                            'Support',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBalanceSection(),
                      const SizedBox(height: 32),
                      _buildQuickActions(),
                      const SizedBox(height: 32),
                      _buildSpendingAnalysis(),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _TransactionHeaderDelegate(
                  onTabChanged: (index) => setState(() => _selectedTab = index),
                  selectedIndex: _selectedTab,
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.only(bottom: 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final filteredTransactions = _transactions.where((txn) {
                        if (_selectedTab == 0) return true;
                        if (_selectedTab == 1)
                          return (txn['amount'] as double) < 0;
                        if (_selectedTab == 2)
                          return (txn['amount'] as double) > 0;
                        if (_selectedTab == 3) return txn['type'] == 'withdraw';
                        return true;
                      }).toList();

                      if (index >= filteredTransactions.length) return null;

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _buildTransactionItem(
                          filteredTransactions[index],
                        ),
                      );
                    },
                    childCount: _transactions.where((txn) {
                      if (_selectedTab == 0) return true;
                      if (_selectedTab == 1)
                        return (txn['amount'] as double) < 0;
                      if (_selectedTab == 2)
                        return (txn['amount'] as double) > 0;
                      if (_selectedTab == 3) return txn['type'] == 'withdraw';
                      return true;
                    }).length,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _buildPopupItem(
    String value,
    IconData icon,
    String label,
  ) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF64748B)),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -20,
            right: -20,
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.black.withOpacity(0.05),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Available Balance',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.shield_rounded,
                          color: Color(0xFF2DD4BF),
                          size: 14,
                        ),
                        SizedBox(width: 4),
                        const Text(
                          'Secure',
                          style: TextStyle(
                            color: Color(0xFF2DD4BF),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '\$${_balance.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Color(0xFF1E293B),
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.black.withOpacity(0.1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Loyalty PTS',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 10,
                          ),
                        ),
                        Text(
                          '$_points',
                          style: const TextStyle(
                            color: Color(0xFF1E293B),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Account Number',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 12,
                        ),
                      ),
                      const Text(
                        '**** **** **** 1234',
                        style: TextStyle(
                          color: Color(0xFF1E293B),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.copy_rounded,
                      color: Color(0xFF64748B),
                      size: 18,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withOpacity(0.05),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildActionItem(
          'Top Up',
          Icons.add_rounded,
          const Color(0xFF2DD4BF),
          _showTopUpDialog,
        ),
        _buildActionItem(
          'Pay',
          Icons.payment_rounded,
          const Color(0xFFF43F5E),
          _showTransferDialog,
        ),
        _buildActionItem(
          'Withdraw',
          Icons.south_west_rounded,
          const Color(0xFF6366F1),
          _showWithdrawDialog,
        ),
        _buildActionItem(
          'Swap',
          Icons.swap_horiz_rounded,
          const Color(0xFFFB923C),
          _showSwapDialog,
        ),
      ],
    );
  }

  Widget _buildActionItem(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: color.withOpacity(0.2)),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpendingAnalysis() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Spending Analysis',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildAnalysisCard(
                'Income',
                '\$2,450',
                Icons.north_east_rounded,
                const Color(0xFF2DD4BF),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildAnalysisCard(
                'Expenses',
                '\$1,215',
                Icons.south_west_rounded,
                const Color(0xFFF43F5E),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAnalysisCard(
    String label,
    String amount,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
              ),
              Text(
                amount,
                style: const TextStyle(
                  color: Color(0xFF1E293B),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(Map<String, dynamic> transaction) {
    final bool isDebit = transaction['amount'] < 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: (transaction['color'] as Color).withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              transaction['icon'] as IconData,
              color: transaction['color'] as Color,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction['title'],
                  style: const TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${transaction['date']} • ${transaction['time']}',
                  style: TextStyle(
                    color: Colors.black.withOpacity(0.4),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${isDebit ? '' : '+'}\$${transaction['amount'].abs().toStringAsFixed(2)}',
            style: TextStyle(
              color: isDebit
                  ? const Color(0xFF1E293B)
                  : const Color(0xFF2DD4BF),
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  void _showTopUpDialog() {
    int currentStep = 0;
    String selectedMethod = '';
    String? selectedUPIApp;
    final TextEditingController amountController = TextEditingController();
    final TextEditingController upiIdController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          Widget buildHeader(String title) {
            return Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    if (currentStep > 0)
                      IconButton(
                        onPressed: () => setModalState(() => currentStep--),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFF1E293B),
                          size: 18,
                        ),
                      ),
                    Expanded(
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF1E293B),
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    if (currentStep > 0) const SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            );
          }

          Widget stepAmount() {
            return Column(
              children: [
                _buildAmountInput(amountController),
                const SizedBox(height: 24),
                _buildQuickAmountGrid(amountController),
                const SizedBox(height: 40),
                _buildPrimaryButton('Continue', () {
                  if (amountController.text.isNotEmpty)
                    setModalState(() => currentStep = 1);
                }),
              ],
            );
          }

          Widget stepPaymentMethod() {
            return Column(
              children: [
                _buildSelectionTile(
                  icon: Icons.credit_card_rounded,
                  title: 'Debit / Credit Card',
                  subtitle: 'Visa, Mastercard, etc.',
                  isSelected: selectedMethod == 'card',
                  onTap: () => setModalState(() => selectedMethod = 'card'),
                ),
                const SizedBox(height: 16),
                _buildSelectionTile(
                  icon: Icons.account_balance_rounded,
                  title: 'UPI Payment',
                  subtitle: 'Google Pay, PhonePe, Paytm',
                  isSelected: selectedMethod == 'upi',
                  onTap: () => setModalState(() => selectedMethod = 'upi'),
                ),
                const SizedBox(height: 40),
                _buildPrimaryButton(
                  'Proceed to Pay',
                  () {
                    if (selectedMethod == 'card')
                      setModalState(() => currentStep = 4);
                    else if (selectedMethod == 'upi')
                      setModalState(() => currentStep = 2);
                  },
                  color: selectedMethod.isEmpty ? Colors.grey : null,
                ),
              ],
            );
          }

          Widget stepUPIOptions() {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Popular UPI Apps',
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildUPIApp(
                      'Google Pay',
                      Icons.g_mobiledata_rounded,
                      Colors.blue,
                      () => setModalState(() => selectedUPIApp = 'GPay'),
                      selectedUPIApp == 'GPay',
                    ),
                    _buildUPIApp(
                      'PhonePe',
                      Icons.payment_rounded,
                      Colors.purple,
                      () => setModalState(() => selectedUPIApp = 'PhonePe'),
                      selectedUPIApp == 'PhonePe',
                    ),
                    _buildUPIApp(
                      'Paytm',
                      Icons.wallet_rounded,
                      Colors.blue.shade900,
                      () => setModalState(() => selectedUPIApp = 'Paytm'),
                      selectedUPIApp == 'Paytm',
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                const Text(
                  'Or Pay via UPI ID',
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildModernInput(
                  upiIdController,
                  'Enter UPI ID (e.g. user@okaxis)',
                  Icons.alternate_email_rounded,
                ),
                const SizedBox(height: 40),
                _buildPrimaryButton('Verify & Pay', () {
                  if (upiIdController.text.isNotEmpty ||
                      selectedUPIApp != null) {
                    setModalState(() => currentStep = 3);
                    Future.delayed(const Duration(seconds: 2), () {
                      if (context.mounted) setModalState(() => currentStep = 4);
                    });
                  }
                }),
              ],
            );
          }

          Widget stepProcessing() {
            return const Column(
              children: [
                SizedBox(height: 40),
                CircularProgressIndicator(color: Color(0xFFF43F5E)),
                SizedBox(height: 24),
                Text(
                  'Verifying your payment...',
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
                SizedBox(height: 40),
              ],
            );
          }

          Widget stepSuccess() {
            return Column(
              children: [
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2DD4BF).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF2DD4BF),
                    size: 60,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Top Up Successful!',
                  style: TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '\$${amountController.text} added to your wallet.',
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 40),
                _buildPrimaryButton('Done', () {
                  final amount = double.tryParse(amountController.text) ?? 0;
                  setState(() => _balance += amount);
                  Navigator.pop(context);
                  _showSuccessSnackBar('Wallet updated successfully');
                }),
              ],
            );
          }

          return Container(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 12,
              bottom: MediaQuery.of(context).viewInsets.bottom + 40,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (currentStep == 0)
                  buildHeader('Top Up Wallet')
                else if (currentStep == 1)
                  buildHeader('Select Payment')
                else if (currentStep == 2)
                  buildHeader('UPI Payment')
                else if (currentStep == 3)
                  buildHeader('Processing')
                else if (currentStep == 4)
                  buildHeader('Success'),
                IndexedStack(
                  index: currentStep,
                  children: [
                    stepAmount(),
                    stepPaymentMethod(),
                    stepUPIOptions(),
                    stepProcessing(),
                    stepSuccess(),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showWithdrawDialog() {
    int currentStep = 0;
    final TextEditingController amountController = TextEditingController();
    final TextEditingController upiIdController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          Widget buildHeader(String title) {
            return Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    if (currentStep > 0 && currentStep < 3)
                      IconButton(
                        onPressed: () => setModalState(() => currentStep--),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFF1E293B),
                          size: 18,
                        ),
                      ),
                    Expanded(
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF1E293B),
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    if (currentStep > 0 && currentStep < 3)
                      const SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            );
          }

          Widget stepAmount() {
            return Column(
              children: [
                Text(
                  'Available: \$${_balance.toStringAsFixed(2)}',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                ),
                const SizedBox(height: 16),
                _buildAmountInput(amountController),
                const SizedBox(height: 24),
                _buildQuickAmountGrid(amountController),
                const SizedBox(height: 40),
                _buildPrimaryButton('Continue', () {
                  if (amountController.text.isNotEmpty) {
                    final amount = double.tryParse(amountController.text) ?? 0;
                    if (amount > _balance) {
                      _showErrorSnackBar('Insufficient balance');
                    } else if (amount <= 0) {
                      _showErrorSnackBar('Enter a valid amount');
                    } else {
                      setModalState(() => currentStep = 1);
                    }
                  }
                }),
              ],
            );
          }

          Widget stepRecipient() {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Withdraw to UPI',
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildModernInput(
                  upiIdController,
                  'Enter your UPI ID',
                  Icons.account_balance_rounded,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.security_rounded,
                        color: Color(0xFF2DD4BF),
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Your withdrawal will be processed and sent to this UPI ID within 24 hours.',
                          style: TextStyle(
                            color: Colors.black.withOpacity(0.4),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                _buildPrimaryButton('Request Withdrawal', () {
                  if (upiIdController.text.isNotEmpty) {
                    setModalState(() => currentStep = 2);
                    Future.delayed(const Duration(seconds: 2), () {
                      if (context.mounted) setModalState(() => currentStep = 3);
                    });
                  }
                }),
              ],
            );
          }

          Widget stepProcessing() {
            return const Column(
              children: [
                SizedBox(height: 40),
                CircularProgressIndicator(color: Color(0xFF6366F1)),
                SizedBox(height: 24),
                Text(
                  'Processing your request...',
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
                SizedBox(height: 40),
              ],
            );
          }

          Widget stepSuccess() {
            return Column(
              children: [
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2DD4BF).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF2DD4BF),
                    size: 60,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Request Submitted!',
                  style: TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '\$${amountController.text} withdrawal initiated to ${upiIdController.text}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 40),
                _buildPrimaryButton('Done', () {
                  final amount = double.tryParse(amountController.text) ?? 0;
                  setState(() => _balance -= amount);
                  Navigator.pop(context);
                  _showSuccessSnackBar('Withdrawal request successful');
                }),
              ],
            );
          }

          return Container(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 12,
              bottom: MediaQuery.of(context).viewInsets.bottom + 40,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (currentStep == 0)
                  buildHeader('Withdraw Funds')
                else if (currentStep == 1)
                  buildHeader('Withdrawal Details')
                else if (currentStep == 2)
                  buildHeader('Processing')
                else if (currentStep == 3)
                  buildHeader('Success'),
                IndexedStack(
                  index: currentStep,
                  children: [
                    stepAmount(),
                    stepRecipient(),
                    stepProcessing(),
                    stepSuccess(),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showTransferDialog() {
    int currentStep = 0;
    final TextEditingController upiIdController = TextEditingController();
    final TextEditingController amountController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          Widget buildHeader(String title) {
            return Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    if (currentStep > 0 && currentStep < 3)
                      IconButton(
                        onPressed: () => setModalState(() => currentStep--),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFF1E293B),
                          size: 18,
                        ),
                      ),
                    Expanded(
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF1E293B),
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    if (currentStep > 0 && currentStep < 3)
                      const SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            );
          }

          Widget stepAmount() {
            return Column(
              children: [
                _buildAmountInput(amountController),
                const SizedBox(height: 24),
                _buildQuickAmountGrid(amountController),
                const SizedBox(height: 40),
                _buildPrimaryButton('Continue', () {
                  if (amountController.text.isNotEmpty) {
                    final amount = double.tryParse(amountController.text) ?? 0;
                    if (amount > _balance) {
                      _showErrorSnackBar('Insufficient balance');
                    } else {
                      setModalState(() => currentStep = 1);
                    }
                  }
                }),
              ],
            );
          }

          Widget stepRecipient() {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recipient Details',
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildModernInput(
                  upiIdController,
                  'Enter UPI ID',
                  Icons.alternate_email_rounded,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: Colors.black.withOpacity(0.3),
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Ensure the UPI ID is correct. Transfers are instant and irreversible.',
                          style: TextStyle(
                            color: Colors.black.withOpacity(0.4),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                _buildPrimaryButton('Confirm & Pay', () {
                  if (upiIdController.text.isNotEmpty) {
                    setModalState(() => currentStep = 2);
                    Future.delayed(const Duration(seconds: 2), () {
                      if (context.mounted) setModalState(() => currentStep = 3);
                    });
                  }
                }),
              ],
            );
          }

          Widget stepProcessing() {
            return const Column(
              children: [
                SizedBox(height: 40),
                CircularProgressIndicator(color: Color(0xFFF43F5E)),
                SizedBox(height: 24),
                Text(
                  'Transferring funds safely...',
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
                SizedBox(height: 40),
              ],
            );
          }

          Widget stepSuccess() {
            return Column(
              children: [
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2DD4BF).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF2DD4BF),
                    size: 60,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Transfer Successful!',
                  style: TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '\$${amountController.text} has been sent to ${upiIdController.text}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 40),
                _buildPrimaryButton('Done', () {
                  final amount = double.tryParse(amountController.text) ?? 0;
                  setState(() => _balance -= amount);
                  Navigator.pop(context);
                  _showSuccessSnackBar('Transfer completed successfully');
                }),
              ],
            );
          }

          return Container(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 12,
              bottom: MediaQuery.of(context).viewInsets.bottom + 40,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (currentStep == 0)
                  buildHeader('Transfer Money')
                else if (currentStep == 1)
                  buildHeader('Confirm Recipient')
                else if (currentStep == 2)
                  buildHeader('Processing')
                else if (currentStep == 3)
                  buildHeader('Success'),
                IndexedStack(
                  index: currentStep,
                  children: [
                    stepAmount(),
                    stepRecipient(),
                    stepProcessing(),
                    stepSuccess(),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showCardsDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildModernSheet(
        title: 'Payment Methods',
        child: Column(
          children: [
            _buildCreditCard(
              'Visa Platinum',
              '**** 4242',
              const Color(0xFF1E293B),
            ),
            const SizedBox(height: 16),
            _buildCreditCard(
              'Mastercard Gold',
              '**** 8888',
              const Color(0xFF7C2D12),
            ),
            const SizedBox(height: 24),
            DottedBorderButton(onTap: () {}, label: 'Add New Card'),
          ],
        ),
      ),
    );
  }

  void _showLimitsDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildModernSheet(
        title: 'Transaction Limits',
        child: Column(
          children: [
            _buildLimitItem('Daily Transfer', r'$5,000.00', 0.65),
            const SizedBox(height: 20),
            _buildLimitItem('Weekly Withdrawal', r'$20,000.00', 0.3),
            const SizedBox(height: 20),
            _buildLimitItem('Monthly Spending', r'$50,000.00', 0.8),
            const SizedBox(height: 32),
            _buildPrimaryButton('Request Limit Increase', () {}, outline: true),
          ],
        ),
      ),
    );
  }

  void _showSupportDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildModernSheet(
        title: 'Wallet Support',
        child: Column(
          children: [
            _buildSupportTile(
              'Live Chat',
              'Wait time: ~2 mins',
              Icons.chat_bubble_rounded,
              Colors.blue,
            ),
            const SizedBox(height: 12),
            _buildSupportTile(
              'Email Support',
              'Response in 24h',
              Icons.mail_rounded,
              Colors.purple,
            ),
            const SizedBox(height: 12),
            _buildSupportTile(
              'FAQ Center',
              'Search articles',
              Icons.help_center_rounded,
              Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernSheet({required String title, required Widget child}) {
    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 40,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF1E293B),
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 32),
          child,
        ],
      ),
    );
  }

  Widget _buildAmountInput(TextEditingController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.1)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: const TextStyle(
          color: Color(0xFF1E293B),
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          prefixText: r'$ ',
          prefixStyle: const TextStyle(color: Color(0xFFF43F5E), fontSize: 24),
          hintText: '0.00',
          hintStyle: TextStyle(color: Colors.black.withOpacity(0.2)),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildQuickAmountGrid(TextEditingController controller) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [50, 100, 500, 1000]
          .map(
            (amount) => GestureDetector(
              onTap: () => controller.text = amount.toString(),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black.withOpacity(0.1)),
                ),
                child: Text(
                  '\$$amount',
                  style: const TextStyle(
                    color: Color(0xFF1E293B),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildModernInput(
    TextEditingController controller,
    String hint,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withOpacity(0.1)),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Color(0xFF1E293B)),
        decoration: InputDecoration(
          icon: Icon(icon, color: Colors.black.withOpacity(0.3), size: 20),
          hintText: hint,
          hintStyle: TextStyle(color: Colors.black.withOpacity(0.3)),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildPrimaryButton(
    String label,
    VoidCallback onTap, {
    Color? color,
    bool outline = false,
  }) {
    if (outline) {
      return OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 60),
          side: const BorderSide(color: Color(0xFFF43F5E)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xFFF43F5E),
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? const Color(0xFFF43F5E),
        minimumSize: const Size(double.infinity, 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 0,
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _buildSelectionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFF43F5E).withOpacity(0.1)
              : Colors.black.withOpacity(0.03),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFF43F5E)
                : Colors.black.withOpacity(0.05),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected
                    ? const Color(0xFFF43F5E)
                    : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF1E293B),
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFFF43F5E),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUPIApp(
    String name,
    IconData icon,
    Color color,
    VoidCallback onTap,
    bool isSelected,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: isSelected
                  ? Border.all(color: color, width: 2)
                  : Border.all(color: Colors.transparent),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreditCard(String brand, String number, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.credit_card_rounded, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  brand,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  number,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle_rounded, color: Color(0xFF2DD4BF)),
        ],
      ),
    );
  }

  Widget _buildLimitItem(String label, String amount, double progress) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF1E293B),
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              amount,
              style: const TextStyle(
                color: Color(0xFF2DD4BF),
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.black.withOpacity(0.05),
            color: const Color(0xFFF43F5E),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildSupportTile(
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF1E293B),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: Color(0xFF64748B),
          ),
        ],
      ),
    );
  }

  void _showSwapDialog() {
    int currentStep = 0;
    String swapDirection = 'balance_to_points'; // or 'points_to_balance'
    final TextEditingController amountController = TextEditingController();
    double rate = 100.0; // $1 = 100 Points

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          Widget buildHeader(String title) {
            return Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    if (currentStep > 0 && currentStep < 3)
                      IconButton(
                        onPressed: () => setModalState(() => currentStep--),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFF1E293B),
                          size: 18,
                        ),
                      ),
                    Expanded(
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF1E293B),
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    if (currentStep > 0 && currentStep < 3)
                      const SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            );
          }

          Widget stepSelection() {
            return Column(
              children: [
                _buildSelectionTile(
                  icon: Icons.account_balance_wallet_rounded,
                  title: 'Balance to Points',
                  subtitle: r'$1.00 = 100 PTS',
                  isSelected: swapDirection == 'balance_to_points',
                  onTap: () =>
                      setModalState(() => swapDirection = 'balance_to_points'),
                ),
                const SizedBox(height: 16),
                _buildSelectionTile(
                  icon: Icons.stars_rounded,
                  title: 'Points to Balance',
                  subtitle: r'100 PTS = $1.00',
                  isSelected: swapDirection == 'points_to_balance',
                  onTap: () =>
                      setModalState(() => swapDirection = 'points_to_balance'),
                ),
                const SizedBox(height: 40),
                _buildPrimaryButton('Continue', () {
                  setModalState(() => currentStep = 1);
                }),
              ],
            );
          }

          Widget stepAmount() {
            bool isBtoP = swapDirection == 'balance_to_points';
            return Column(
              children: [
                Text(
                  isBtoP
                      ? 'Available Balance: \$${_balance.toStringAsFixed(2)}'
                      : 'Available Points: $_points PTS',
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),
                _buildAmountInput(amountController),
                const SizedBox(height: 24),
                if (amountController.text.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFB923C).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFFB923C).withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          color: Color(0xFFFB923C),
                          size: 18,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          isBtoP
                              ? 'You will receive ${(double.tryParse(amountController.text) ?? 0) * rate} PTS'
                              : 'You will receive \$${((double.tryParse(amountController.text) ?? 0) / rate).toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Color(0xFFFB923C),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 40),
                _buildPrimaryButton('Confirm Swap', () {
                  if (amountController.text.isNotEmpty) {
                    final val = double.tryParse(amountController.text) ?? 0;
                    if (isBtoP && val > _balance) {
                      _showErrorSnackBar('Insufficient balance');
                    } else if (!isBtoP && val > _points) {
                      _showErrorSnackBar('Insufficient points');
                    } else if (val <= 0) {
                      _showErrorSnackBar('Enter a valid amount');
                    } else {
                      setModalState(() => currentStep = 2);
                      Future.delayed(const Duration(seconds: 2), () {
                        if (context.mounted)
                          setModalState(() => currentStep = 3);
                      });
                    }
                  }
                }),
              ],
            );
          }

          Widget stepProcessing() {
            return const Column(
              children: [
                SizedBox(height: 40),
                CircularProgressIndicator(color: Color(0xFFFB923C)),
                SizedBox(height: 24),
                Text(
                  'Swapping your assets...',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 15),
                ),
                SizedBox(height: 40),
              ],
            );
          }

          Widget stepSuccess() {
            bool isBtoP = swapDirection == 'balance_to_points';
            final val = double.tryParse(amountController.text) ?? 0;
            return Column(
              children: [
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2DD4BF).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF2DD4BF),
                    size: 60,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Swap Successful!',
                  style: TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  isBtoP
                      ? '\$$val converted to ${val * rate} PTS'
                      : '$val PTS converted to \$${(val / rate).toStringAsFixed(2)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 40),
                _buildPrimaryButton('Done', () {
                  setState(() {
                    if (isBtoP) {
                      _balance -= val;
                      _points += (val * rate).toInt();
                    } else {
                      _points -= val.toInt();
                      _balance += (val / rate);
                    }
                  });
                  Navigator.pop(context);
                  _showSuccessSnackBar('Assets swapped successfully');
                }),
              ],
            );
          }

          return Container(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 12,
              bottom: MediaQuery.of(context).viewInsets.bottom + 40,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (currentStep == 0)
                  buildHeader('Swap Assets')
                else if (currentStep == 1)
                  buildHeader('Enter Amount')
                else if (currentStep == 2)
                  buildHeader('Processing')
                else if (currentStep == 3)
                  buildHeader('Success'),
                IndexedStack(
                  index: currentStep,
                  children: [
                    stepSelection(),
                    stepAmount(),
                    stepProcessing(),
                    stepSuccess(),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showSuccessSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF2DD4BF),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showErrorSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFF43F5E),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class _TransactionHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Function(int) onTabChanged;
  final int selectedIndex;

  _TransactionHeaderDelegate({
    required this.onTabChanged,
    required this.selectedIndex,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: const Color(0xFFF8FAFC),
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Activities',
                  style: TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text(
                    'View All',
                    style: TextStyle(color: Color(0xFFF43F5E)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _buildTab('All Logs', 0),
                const SizedBox(width: 8),
                _buildTab('Sent', 1),
                const SizedBox(width: 8),
                _buildTab('Received', 2),
                const SizedBox(width: 8),
                _buildTab('Withdraws', 3),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    final bool isSelected = selectedIndex == index;
    return GestureDetector(
      onTap: () => onTabChanged(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFF43F5E)
              : Colors.black.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : Colors.black.withOpacity(0.05),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF64748B),
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  @override
  double get maxExtent => 130.0;
  @override
  double get minExtent => 130.0;
  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}

class DottedBorderButton extends StatelessWidget {
  final VoidCallback onTap;
  final String label;

  const DottedBorderButton({
    super.key,
    required this.onTap,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.black.withOpacity(0.1),
            style: BorderStyle.solid,
          ),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_rounded, color: Color(0xFF1E293B)),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF1E293B),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
