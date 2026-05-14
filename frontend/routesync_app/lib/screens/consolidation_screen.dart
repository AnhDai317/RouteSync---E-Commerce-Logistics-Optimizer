// ============================================================
//  RouteSync Flutter App — screens/consolidation_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/consolidation_models.dart';
import '../services/consolidation_service.dart';

/// Sample dataset — simulates orders from multiple sellers
final List<OrderInput> _sampleOrders = [
  const OrderInput(sellerId: 'seller_001', destinationZipCode: '10001', weightKg: 4.5, shippingCost: 18.0),
  const OrderInput(sellerId: 'seller_002', destinationZipCode: '10001', weightKg: 3.8, shippingCost: 15.5),
  const OrderInput(sellerId: 'seller_003', destinationZipCode: '10001', weightKg: 2.9, shippingCost: 12.0),
  const OrderInput(sellerId: 'seller_004', destinationZipCode: '90210', weightKg: 1.2, shippingCost: 8.0),
  const OrderInput(sellerId: 'seller_005', destinationZipCode: '90210', weightKg: 0.8, shippingCost: 6.5),
  const OrderInput(sellerId: 'seller_006', destinationZipCode: '60601', weightKg: 5.5, shippingCost: 22.0),
  const OrderInput(sellerId: 'seller_007', destinationZipCode: '60601', weightKg: 6.0, shippingCost: 24.0),
  const OrderInput(sellerId: 'seller_008', destinationZipCode: '77001', weightKg: 0.5, shippingCost: 5.0),
];

class ConsolidationScreen extends StatefulWidget {
  const ConsolidationScreen({super.key});

  @override
  State<ConsolidationScreen> createState() => _ConsolidationScreenState();
}

class _ConsolidationScreenState extends State<ConsolidationScreen>
    with TickerProviderStateMixin {
  final _service = ConsolidationService();
  final _currency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

  ConsolidationResult? _result;
  bool _loading = false;
  String? _error;

  late AnimationController _buttonPulse;
  late AnimationController _resultsSlide;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _buttonPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _resultsSlide = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _resultsSlide, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _buttonPulse.dispose();
    _resultsSlide.dispose();
    super.dispose();
  }

  Future<void> _runConsolidation() async {
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    _resultsSlide.reset();

    try {
      final result = await _service.runConsolidation(_sampleOrders);
      setState(() {
        _result = result;
        _loading = false;
      });
      _resultsSlide.forward();
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: CustomScrollView(
        slivers: [
          // ── App Bar ──────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: const Color(0xFF0D0D1A),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6C63FF), Color(0xFF9D50BB)],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.route_rounded,
                        color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 10),
                  const Text('RouteSync',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 22,
                          color: Colors.white)),
                ],
              ),
              background: _buildAppBarBackground(),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Headline ───────────────────────────────────
                  _buildHeadline(),
                  const SizedBox(height: 24),

                  // ── Order Preview Cards ────────────────────────
                  _buildOrdersPreview(),
                  const SizedBox(height: 28),

                  // ── Run Button ─────────────────────────────────
                  _buildRunButton(scheme),
                  const SizedBox(height: 32),

                  // ── Results ───────────────────────────────────
                  if (_loading) _buildLoadingState(),
                  if (_error != null) _buildErrorCard(_error!),
                  if (_result != null)
                    SlideTransition(
                      position: _slideAnimation,
                      child: FadeTransition(
                        opacity: _resultsSlide,
                        child: _buildResults(_result!),
                      ),
                    ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Widgets ──────────────────────────────────────────────────────────────────

  Widget _buildAppBarBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A1A3E), Color(0xFF0D0D1A)],
        ),
      ),
      child: Opacity(
        opacity: 0.08,
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 8),
          itemCount: 64,
          itemBuilder: (_, __) => const Icon(Icons.local_shipping_outlined,
              color: Colors.white, size: 20),
        ),
      ),
    );
  }

  Widget _buildHeadline() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF6C63FF), Color(0xFFE040FB)],
          ).createShader(bounds),
          child: const Text(
            'Consolidate & Save',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Group shipments by zip code. Reach 10 kg → unlock a 40% wholesale discount automatically.',
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withOpacity(0.55),
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildOrdersPreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SAMPLE ORDERS (${_sampleOrders.length})',
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF6C63FF),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 90,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _sampleOrders.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (ctx, i) {
              final o = _sampleOrders[i];
              return _OrderMiniCard(order: o, index: i);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRunButton(ColorScheme scheme) {
    return AnimatedBuilder(
      animation: _buttonPulse,
      builder: (context, child) {
        final glow = _loading
            ? 0.0
            : (_buttonPulse.value * 18).clamp(0.0, 18.0);
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6C63FF).withOpacity(0.5),
                blurRadius: glow,
                spreadRadius: glow * 0.2,
              ),
            ],
          ),
          child: child,
        );
      },
      child: ElevatedButton.icon(
        onPressed: _loading ? null : _runConsolidation,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6C63FF),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFF6C63FF).withOpacity(0.5),
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        icon: _loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.5))
            : const Icon(Icons.bolt_rounded, size: 22),
        label: Text(_loading ? 'Optimising Routes…' : 'Run Consolidation'),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Column(
          children: [
            CircularProgressIndicator(color: Color(0xFF6C63FF)),
            SizedBox(height: 16),
            Text('Crunching the numbers…',
                style: TextStyle(color: Colors.white54)),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard(String error) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade900.withOpacity(0.3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.red.shade700, width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Could not reach API. Make sure the .NET server is running on port 5000.\n$error',
              style: const TextStyle(color: Colors.redAccent, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(ConsolidationResult result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Total Savings Banner ─────────────────────────────────
        _TotalSavingsBanner(
            totalSaved: result.totalSavedAmount, currency: _currency),
        const SizedBox(height: 24),

        const Text(
          'CONSOLIDATED BATCHES',
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF6C63FF),
          ),
        ),
        const SizedBox(height: 14),

        ...result.batches.asMap().entries.map((entry) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _BatchCard(
                batch: entry.value,
                index: entry.key,
                currency: _currency,
              ),
            )),
      ],
    );
  }
}

// ── Sub-Widgets ───────────────────────────────────────────────────────────────

class _OrderMiniCard extends StatelessWidget {
  final OrderInput order;
  final int index;

  const _OrderMiniCard({required this.order, required this.index});

  static const _zipColors = [
    Color(0xFF6C63FF),
    Color(0xFFE040FB),
    Color(0xFF00BFA5),
    Color(0xFFFF6D00),
  ];

  @override
  Widget build(BuildContext context) {
    final color = _zipColors[index % _zipColors.length];
    return Container(
      width: 120,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [
            Icon(Icons.location_on_rounded, size: 12, color: color),
            const SizedBox(width: 4),
            Text(order.destinationZipCode,
                style: TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w700, color: color)),
          ]),
          Text(order.sellerId,
              style: const TextStyle(fontSize: 10, color: Colors.white54),
              overflow: TextOverflow.ellipsis),
          Text('${order.weightKg} kg · \$${order.shippingCost.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 11, color: Colors.white70)),
        ],
      ),
    );
  }
}

class _TotalSavingsBanner extends StatelessWidget {
  final double totalSaved;
  final NumberFormat currency;

  const _TotalSavingsBanner(
      {required this.totalSaved, required this.currency});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFF9D50BB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C63FF).withOpacity(0.4),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Money Saved',
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                Text(
                  currency.format(totalSaved),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.savings_rounded,
                color: Colors.white, size: 32),
          ),
        ],
      ),
    );
  }
}

class _BatchCard extends StatelessWidget {
  final ConsolidatedBatch batch;
  final int index;
  final NumberFormat currency;

  const _BatchCard(
      {required this.batch, required this.index, required this.currency});

  @override
  Widget build(BuildContext context) {
    final discountColor =
        batch.discountApplied ? const Color(0xFF00E676) : Colors.white38;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF13132B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: batch.discountApplied
              ? const Color(0xFF00E676).withOpacity(0.3)
              : Colors.white10,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Header row
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on_rounded,
                        size: 14, color: Color(0xFF6C63FF)),
                    const SizedBox(width: 4),
                    Text(
                      batch.destinationZipCode,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: Color(0xFF6C63FF)),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (batch.discountApplied)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00E676).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: const Color(0xFF00E676).withOpacity(0.4)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.local_offer_rounded,
                          size: 12, color: Color(0xFF00E676)),
                      SizedBox(width: 4),
                      Text(
                        '40% OFF',
                        style: TextStyle(
                            color: Color(0xFF00E676),
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(color: Colors.white10),
          const SizedBox(height: 12),

          // Stats grid
          Row(
            children: [
              _Stat(
                  label: 'Orders',
                  value: '${batch.orderCount}',
                  icon: Icons.inventory_2_rounded),
              _Stat(
                  label: 'Total Weight',
                  value: '${batch.totalWeightKg.toStringAsFixed(1)} kg',
                  icon: Icons.scale_rounded),
              _Stat(
                  label: 'You Pay',
                  value: currency.format(batch.discountedShippingTotal),
                  icon: Icons.payments_rounded,
                  valueColor: discountColor),
            ],
          ),

          if (batch.discountApplied) ...[
            const SizedBox(height: 14),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF00E676).withOpacity(0.07),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.trending_down_rounded,
                      color: Color(0xFF00E676), size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Saved ${currency.format(batch.savedAmount)}',
                    style: const TextStyle(
                      color: Color(0xFF00E676),
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'was ${currency.format(batch.originalShippingTotal)}',
                    style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 12,
                        decoration: TextDecoration.lineThrough),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color valueColor;

  const _Stat({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 18, color: Colors.white38),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(label,
              style:
                  const TextStyle(fontSize: 11, color: Colors.white38)),
        ],
      ),
    );
  }
}
