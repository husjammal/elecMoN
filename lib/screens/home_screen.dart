import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/electricity_provider.dart';
import '../widgets/consumption_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/consumption_chart.dart';
import '../utils/constants.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: AppConstants.animationDurationSlow,
      vsync: this,
    );
    _slideController = AnimationController(
      duration: AppConstants.animationDuration,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<ElectricityProvider>(
        builder: (context, provider, child) {
          return CustomScrollView(
            slivers: [
              _buildAppBar(provider),
              SliverPadding(
                padding: const EdgeInsets.all(AppConstants.paddingMedium),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildWelcomeSection(),
                    const SizedBox(height: AppConstants.paddingLarge),
                    _buildQuickActions(),
                    const SizedBox(height: AppConstants.paddingLarge),
                    _buildConsumptionOverview(provider),
                    const SizedBox(height: AppConstants.paddingLarge),
                    _buildConsumptionChart(provider),
                    const SizedBox(height: AppConstants.paddingLarge),
                    _buildBillResetInfo(provider),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAppBar(ElectricityProvider provider) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: AppConstants.primaryColor,
      flexibleSpace: FlexibleSpaceBar(
        title: FadeTransition(
          opacity: _fadeAnimation,
          child: const Text(
            'ElecMon',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppConstants.primaryColor, AppConstants.secondaryColor],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.paddingLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppConstants.paddingMedium),
                      decoration: BoxDecoration(
                        color: AppConstants.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(
                          AppConstants.borderRadius,
                        ),
                      ),
                      child: const Icon(
                        Icons.electric_bolt,
                        color: AppConstants.primaryColor,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: AppConstants.paddingMedium),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome to ElecMon',
                            style: AppConstants.headingStyle.copyWith(
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Monitor your electricity consumption',
                            style: AppConstants.captionStyle,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Quick Actions', style: AppConstants.subheadingStyle),
            const SizedBox(height: AppConstants.paddingMedium),
            Row(
              children: [
                Expanded(
                  child: QuickActionCard(
                    icon: Icons.camera_alt,
                    title: 'Photo Reading',
                    subtitle: 'Take a photo of your meter',
                    color: AppConstants.primaryColor,
                    onTap: () {
                      // Navigate to photo reading
                    },
                  ),
                ),
                const SizedBox(width: AppConstants.paddingMedium),
                Expanded(
                  child: QuickActionCard(
                    icon: Icons.edit,
                    title: 'Manual Entry',
                    subtitle: 'Enter reading manually',
                    color: AppConstants.successColor,
                    onTap: () {
                      // Navigate to manual entry
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConsumptionOverview(ElectricityProvider provider) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Consumption Overview', style: AppConstants.subheadingStyle),
            const SizedBox(height: AppConstants.paddingMedium),
            Row(
              children: [
                Expanded(
                  child: ConsumptionCard(
                    title: 'Current Period',
                    value: provider.formatConsumption(
                      provider.getTotalConsumptionForPeriod(),
                    ),
                    subtitle: 'Total consumption',
                    icon: Icons.trending_up,
                    color: AppConstants.primaryColor,
                  ),
                ),
                const SizedBox(width: AppConstants.paddingMedium),
                Expanded(
                  child: ConsumptionCard(
                    title: 'Total Cost',
                    value: provider.formatCurrency(
                      provider.getTotalCostForPeriod(),
                    ),
                    subtitle: 'Current period cost',
                    icon: Icons.attach_money,
                    color: AppConstants.successColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            ConsumptionCard(
              title: 'Daily Average',
              value: provider.formatConsumption(
                provider.getAverageDailyConsumption(),
              ),
              subtitle: 'Average daily consumption',
              icon: Icons.analytics,
              color: AppConstants.warningColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConsumptionChart(ElectricityProvider provider) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Consumption Trend', style: AppConstants.subheadingStyle),
            const SizedBox(height: AppConstants.paddingMedium),
            ConsumptionChart(readings: provider.getReadingsForPeriod()),
          ],
        ),
      ),
    );
  }

  Widget _buildBillResetInfo(ElectricityProvider provider) {
    final nextResetDate = provider.getNextBillResetDate();
    final isTodayReset = provider.isTodayBillResetDate();

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Card(
          color:
              isTodayReset ? AppConstants.warningColor.withOpacity(0.1) : null,
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.paddingLarge),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppConstants.paddingMedium),
                  decoration: BoxDecoration(
                    color:
                        isTodayReset
                            ? AppConstants.warningColor.withOpacity(0.2)
                            : AppConstants.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadius,
                    ),
                  ),
                  child: Icon(
                    isTodayReset ? Icons.warning : Icons.schedule,
                    color:
                        isTodayReset
                            ? AppConstants.warningColor
                            : AppConstants.primaryColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppConstants.paddingMedium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isTodayReset ? 'Bill Reset Today!' : 'Next Bill Reset',
                        style: AppConstants.bodyStyle.copyWith(
                          fontWeight: FontWeight.w600,
                          color:
                              isTodayReset ? AppConstants.warningColor : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isTodayReset
                            ? 'Your billing period resets today'
                            : DateFormat('dd MMM yyyy').format(nextResetDate),
                        style: AppConstants.captionStyle,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
