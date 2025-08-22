import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/electricity_provider.dart';
import '../models/pricing_tier.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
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
      appBar: AppBar(title: const Text('Settings')),
      body: Consumer<ElectricityProvider>(
        builder: (context, provider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            child: SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPricingTiersSection(provider),
                    const SizedBox(height: AppConstants.paddingLarge),
                    _buildBillingInfoSection(provider),
                    const SizedBox(height: AppConstants.paddingLarge),
                    _buildAppInfoSection(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPricingTiersSection(ElectricityProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.attach_money,
                  color: AppConstants.primaryColor,
                  size: 24,
                ),
                const SizedBox(width: AppConstants.paddingSmall),
                Text('Pricing Tiers', style: AppConstants.subheadingStyle),
              ],
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            Text(
              'Configure electricity pricing tiers (SYP per 1000 kW)',
              style: AppConstants.captionStyle,
            ),
            const SizedBox(height: AppConstants.paddingLarge),
            ...provider.pricingTiers.map(
              (tier) => _buildPricingTierCard(tier, provider),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPricingTierCard(PricingTier tier, ElectricityProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppConstants.paddingMedium),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _getTierColor(tier.id).withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          ),
          child: Center(
            child: Text(
              tier.id.toString(),
              style: AppConstants.bodyStyle.copyWith(
                fontWeight: FontWeight.bold,
                color: _getTierColor(tier.id),
              ),
            ),
          ),
        ),
        title: Text(
          tier.name,
          style: AppConstants.bodyStyle.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${tier.minConsumption.toStringAsFixed(0)} - ${tier.maxConsumption > 0 ? tier.maxConsumption.toStringAsFixed(0) : '∞'} kW',
              style: AppConstants.captionStyle,
            ),
            const SizedBox(height: 2),
            Text(
              '${tier.pricePer1000kW.toStringAsFixed(2)} SYP per 1000 kW',
              style: AppConstants.captionStyle.copyWith(
                fontWeight: FontWeight.w600,
                color: _getTierColor(tier.id),
              ),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () => _showEditPricingTierDialog(tier, provider),
        ),
      ),
    );
  }

  Widget _buildBillingInfoSection(ElectricityProvider provider) {
    final nextResetDate = provider.getNextBillResetDate();
    final isTodayReset = provider.isTodayBillResetDate();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.schedule,
                  color: AppConstants.warningColor,
                  size: 24,
                ),
                const SizedBox(width: AppConstants.paddingSmall),
                Text(
                  'Billing Information',
                  style: AppConstants.subheadingStyle,
                ),
              ],
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            _buildInfoRow(
              'Billing Period',
              'Every 2 months (1st of even months)',
              Icons.calendar_today,
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            _buildInfoRow(
              'Next Bill Reset',
              isTodayReset
                  ? 'Today!'
                  : '${nextResetDate.day}/${nextResetDate.month}/${nextResetDate.year}',
              isTodayReset ? Icons.warning : Icons.schedule,
              color: isTodayReset ? AppConstants.warningColor : null,
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            _buildInfoRow('Currency', 'Syrian Pound (SYP)', Icons.attach_money),
          ],
        ),
      ),
    );
  }

  Widget _buildAppInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info, color: AppConstants.primaryColor, size: 24),
                const SizedBox(width: AppConstants.paddingSmall),
                Text('App Information', style: AppConstants.subheadingStyle),
              ],
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            _buildInfoRow('App Name', AppConstants.appName, Icons.apps),
            const SizedBox(height: AppConstants.paddingMedium),
            _buildInfoRow(
              'Version',
              AppConstants.appVersion,
              Icons.info_outline,
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            _buildInfoRow(
              'Description',
              AppConstants.appDescription,
              Icons.description,
            ),
            const SizedBox(height: AppConstants.paddingLarge),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              decoration: BoxDecoration(
                color: AppConstants.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                border: Border.all(
                  color: AppConstants.primaryColor.withOpacity(0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Features',
                    style: AppConstants.bodyStyle.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppConstants.primaryColor,
                    ),
                  ),
                  const SizedBox(height: AppConstants.paddingSmall),
                  _buildFeatureItem('Manual meter reading entry'),
                  _buildFeatureItem('Photo-based OCR reading'),
                  _buildFeatureItem('Five-tier pricing system'),
                  _buildFeatureItem('Interactive consumption charts'),
                  _buildFeatureItem('Bill reset on 1st of even months'),
                  _buildFeatureItem('Editable date-stamped entries'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value,
    IconData icon, {
    Color? color,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color ?? AppConstants.textSecondaryColor),
        const SizedBox(width: AppConstants.paddingSmall),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppConstants.captionStyle.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                value,
                style: AppConstants.bodyStyle.copyWith(
                  color: color ?? AppConstants.textPrimaryColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureItem(String feature) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(Icons.check_circle, size: 16, color: AppConstants.successColor),
          const SizedBox(width: AppConstants.paddingSmall),
          Expanded(child: Text(feature, style: AppConstants.captionStyle)),
        ],
      ),
    );
  }

  Color _getTierColor(int tierId) {
    if (tierId <= AppConstants.tierColors.length) {
      return AppConstants.tierColors[tierId - 1];
    }
    return AppConstants.primaryColor;
  }

  void _showEditPricingTierDialog(
    PricingTier tier,
    ElectricityProvider provider,
  ) {
    final minController = TextEditingController(
      text: tier.minConsumption.toString(),
    );
    final maxController = TextEditingController(
      text: tier.maxConsumption > 0 ? tier.maxConsumption.toString() : '',
    );
    final priceController = TextEditingController(
      text: tier.pricePer1000kW.toString(),
    );

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Edit ${tier.name}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: minController,
                  decoration: const InputDecoration(
                    labelText: 'Minimum Consumption (kW)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: AppConstants.paddingMedium),
                TextField(
                  controller: maxController,
                  decoration: const InputDecoration(
                    labelText:
                        'Maximum Consumption (kW) - Leave empty for unlimited',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: AppConstants.paddingMedium),
                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(
                    labelText: 'Price per 1000 kW (SYP)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final minConsumption = double.tryParse(minController.text);
                  final maxConsumption =
                      maxController.text.isEmpty
                          ? 0.0
                          : double.tryParse(maxController.text);
                  final price = double.tryParse(priceController.text);

                  if (minConsumption != null && price != null) {
                    final updatedTier = tier.copyWith(
                      minConsumption: minConsumption,
                      maxConsumption: maxConsumption ?? 0.0,
                      pricePer1000kW: price,
                    );

                    final success = await provider.updatePricingTier(
                      updatedTier,
                    );
                    if (success && mounted) {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Pricing tier updated successfully'),
                          backgroundColor: AppConstants.successColor,
                        ),
                      );
                    }
                  }
                },
                child: const Text('Save'),
              ),
            ],
          ),
    );
  }
}
