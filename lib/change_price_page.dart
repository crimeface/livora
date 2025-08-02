import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'theme.dart';

class ChangePricePage extends StatefulWidget {
  const ChangePricePage({Key? key}) : super(key: key);

  @override
  State<ChangePricePage> createState() => _ChangePricePageState();
}

class _ChangePricePageState extends State<ChangePricePage> {
  final List<String> services = [
    'list_hostelpg',
    'list_room',
    'room_request',
    'list_service',
  ];
  final List<String> premiumPlans = [
    'express_hunt',
    'prime_seeker',
    'precision_pro',
  ];
  final List<String> dayOptions = ['1 day', '7 days', '15 days', '1 month'];

  String? selectedService;
  String? selectedPremiumPlan;
  String? selectedDay;
  final actualPriceController = TextEditingController();
  final discountedPriceController = TextEditingController();
  bool isPremiumPlan = false;
  bool isLoading = false;

  Future<void> fetchPrices() async {
    if (isPremiumPlan && selectedPremiumPlan != null) {
      // Fetch premium plan prices
      final doc = await FirebaseFirestore.instance
          .collection('premium_plans')
          .doc(selectedPremiumPlan)
          .get();
      if (doc.exists) {
        final data = doc.data()!;
        actualPriceController.text = data['price']?.toString() ?? '';
        discountedPriceController.text = data['discounted_price']?.toString() ?? '';
      } else {
        actualPriceController.text = '';
        discountedPriceController.text = '';
      }
    } else if (selectedService != null && selectedDay != null) {
      // Fetch listing service prices
      final doc = await FirebaseFirestore.instance
              .collection('plan_prices')
              .doc(selectedService)
              .collection('day_wise_prices')
              .doc(selectedDay)
              .get();
      if (doc.exists) {
        final data = doc.data()!;
        actualPriceController.text = data['actual_price']?.toString() ?? '';
        discountedPriceController.text = data['discounted_price']?.toString() ?? '';
      } else {
        actualPriceController.text = '';
        discountedPriceController.text = '';
      }
    }
  }

  Future<void> savePrices() async {
    setState(() {
      isLoading = true;
    });

    try {
      if (isPremiumPlan) {
        if (selectedPremiumPlan == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Please select a premium plan'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
          return;
        }
        final price = double.tryParse(actualPriceController.text) ?? 0;
        final discountedPrice = double.tryParse(discountedPriceController.text) ?? 0;
        await FirebaseFirestore.instance
            .collection('premium_plans')
            .doc(selectedPremiumPlan)
            .set({
              'price': price,
              'discounted_price': discountedPrice,
            }, SetOptions(merge: true));
      } else {
        if (selectedService == null || selectedDay == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Please select service and days'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
          return;
        }
        final actualPrice = double.tryParse(actualPriceController.text) ?? 0;
        final discountedPrice = double.tryParse(discountedPriceController.text) ?? 0;
        await FirebaseFirestore.instance
            .collection('plan_prices')
            .doc(selectedService)
            .collection('day_wise_prices')
            .doc(selectedDay)
            .set({
              'actual_price': actualPrice,
              'discounted_price': discountedPrice,
            }, SetOptions(merge: true));
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Price updated successfully!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
      
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating price: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21), // Dark background
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1F35), // Dark blue app bar
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Change Price',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: BuddyTheme.primaryColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.price_change,
              color: BuddyTheme.primaryColor,
              size: 20,
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1A1F35), // Dark blue top
              Color(0xFF0A0E21), // Darker blue bottom
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Section
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2F45),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: BuddyTheme.primaryColor.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: BuddyTheme.primaryColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.admin_panel_settings,
                          color: BuddyTheme.primaryColor,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Price Management',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Update pricing for services and premium plans',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[400],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Type Selection Cards
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2F45),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: BuddyTheme.primaryColor.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              isPremiumPlan = false;
                              selectedService = null;
                              selectedPremiumPlan = null;
                              selectedDay = null;
                              actualPriceController.clear();
                              discountedPriceController.clear();
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                            decoration: BoxDecoration(
                              color: !isPremiumPlan 
                                  ? BuddyTheme.primaryColor 
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.list_alt,
                                  color: !isPremiumPlan 
                                      ? Colors.white 
                                      : Colors.grey[400],
                                  size: 24,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Listing Services',
                                  style: TextStyle(
                                    color: !isPremiumPlan 
                                        ? Colors.white 
                                        : Colors.grey[400],
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              isPremiumPlan = true;
                              selectedService = null;
                              selectedPremiumPlan = null;
                              selectedDay = null;
                              actualPriceController.clear();
                              discountedPriceController.clear();
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                            decoration: BoxDecoration(
                              color: isPremiumPlan 
                                  ? BuddyTheme.primaryColor 
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.star,
                                  color: isPremiumPlan 
                                      ? Colors.white 
                                      : Colors.grey[400],
                                  size: 24,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Premium Plans',
                                  style: TextStyle(
                                    color: isPremiumPlan 
                                        ? Colors.white 
                                        : Colors.grey[400],
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Service/Premium Plan Selection
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2F45),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: BuddyTheme.primaryColor.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isPremiumPlan ? 'Premium Plan Selection' : 'Service Selection',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      if (!isPremiumPlan) ...[
                        _buildDropdownField(
                          value: selectedService,
                          hint: 'Select Service',
                          items: services.map((s) => DropdownMenuItem(
                            value: s,
                            child: Text(s.replaceAll('_', ' ').toUpperCase()),
                          )).toList(),
                          onChanged: (val) {
                            setState(() {
                              selectedService = val;
                              selectedDay = null;
                              actualPriceController.clear();
                              discountedPriceController.clear();
                            });
                            if (val != null && selectedDay != null) {
                              fetchPrices().then((_) {
                                setState(() {});
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildDropdownField(
                          value: selectedDay,
                          hint: 'Select Days',
                          items: dayOptions.map((d) => DropdownMenuItem(
                            value: d,
                            child: Text(d),
                          )).toList(),
                          onChanged: (val) {
                            if (selectedService != null) {
                              setState(() {
                                selectedDay = val;
                              });
                              if (val != null) {
                                fetchPrices().then((_) {
                                  setState(() {});
                                });
                              }
                            }
                          },
                          disabledHint: 'Select Service First',
                        ),
                      ] else ...[
                        _buildDropdownField(
                          value: selectedPremiumPlan,
                          hint: 'Select Premium Plan',
                          items: premiumPlans.map((p) => DropdownMenuItem(
                            value: p,
                            child: Text(p.replaceAll('_', ' ').toUpperCase()),
                          )).toList(),
                          onChanged: (val) {
                            setState(() {
                              selectedPremiumPlan = val;
                              actualPriceController.clear();
                              discountedPriceController.clear();
                            });
                            if (val != null) {
                              fetchPrices().then((_) {
                                setState(() {});
                              });
                            }
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Price Input Fields
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2F45),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: BuddyTheme.primaryColor.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Price Configuration',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildPriceField(
                        controller: actualPriceController,
                        label: 'Actual Price',
                        icon: Icons.attach_money,
                        color: Colors.red[400]!,
                      ),
                      const SizedBox(height: 16),
                      _buildPriceField(
                        controller: discountedPriceController,
                        label: 'Discounted Price',
                        icon: Icons.local_offer,
                        color: Colors.green[400]!,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                
                // Action Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : savePrices,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BuddyTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Save Changes',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String? value,
    required String hint,
    required List<DropdownMenuItem<String>> items,
    required dynamic Function(String?) onChanged,
    String? disabledHint,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: BuddyTheme.primaryColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        hint: Text(
          hint,
          style: TextStyle(color: Colors.grey[400]),
        ),
        items: items,
        onChanged: onChanged,
        disabledHint: disabledHint != null ? Text(disabledHint) : null,
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        dropdownColor: const Color(0xFF1A1F35),
        icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey[400]),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildPriceField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: BuddyTheme.primaryColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[400]),
          prefixIcon: Icon(icon, color: color, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }
} 