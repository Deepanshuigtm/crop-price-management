import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/theme.dart';

class FilterModalController extends GetxController {
  // Crop Type selections
  final selectedCropTypes = <String>[].obs;
  final cropTypes = ['Grains', 'Legumes', 'Oilseeds', 'Fruits'];

  // Price Range
  final priceRange = RangeValues(240, 850).obs;
  final minPrice = 0.0;
  final maxPrice = 1000.0;

  // Location Radius
  final selectedRadius = '50km'.obs;
  final radiusOptions = ['10km', '50km', '100km', '500km'];

  // Quality Grade (collapsed)
  final isQualityExpanded = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Default selection
    selectedCropTypes.add('Grains');
  }

  void toggleCropType(String type) {
    if (selectedCropTypes.contains(type)) {
      selectedCropTypes.remove(type);
    } else {
      selectedCropTypes.add(type);
    }
  }

  void updatePriceRange(RangeValues values) {
    priceRange.value = values;
  }

  void selectRadius(String radius) {
    selectedRadius.value = radius;
  }

  void clearAll() {
    selectedCropTypes.clear();
    priceRange.value = RangeValues(240, 850);
    selectedRadius.value = '50km';
  }

  void applyFilters() {
    // Apply filters logic here
    Get.back();
    Get.snackbar(
      'Filters Applied',
      'Showing ${selectedCropTypes.length} crop type(s), \$${priceRange.value.start.toInt()}-\$${priceRange.value.end.toInt()}, ${selectedRadius.value} radius',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primary,
      colorText: Colors.white,
    );
  }
}

class FilterModal extends StatelessWidget {
  const FilterModal({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FilterModalController());

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag Handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 48,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'FILTER PARAMETERS',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    color: AppColors.primary,
                  ),
                ),
                TextButton(
                  onPressed: () => controller.clearAll(),
                  child: const Text(
                    'Clear All',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Crop Type Section
                  _buildCropTypeSection(controller),
                  const SizedBox(height: 20),

                  // Price Range Section
                  _buildPriceRangeSection(controller),
                  const SizedBox(height: 20),

                  // Location Radius Section
                  _buildLocationRadiusSection(controller),
                  const SizedBox(height: 20),

                  // Quality Grade Section
                  _buildQualityGradeSection(controller),
                  const SizedBox(height: 32),

                  // Apply Button
                  _buildApplyButton(controller),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCropTypeSection(FilterModalController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.onSurface.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Crop Type',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.onSurfaceVariant,
                size: 24,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Obx(() => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: controller.cropTypes.map((type) {
                  final isSelected = controller.selectedCropTypes.contains(type);
                  return _buildChip(
                    label: type,
                    isSelected: isSelected,
                    onTap: () => controller.toggleCropType(type),
                  );
                }).toList(),
              )),
        ],
      ),
    );
  }

  Widget _buildPriceRangeSection(FilterModalController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.onSurface.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Price Range (\$/ton)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.onSurfaceVariant,
                size: 24,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Obx(() => Column(
                children: [
                  SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: AppColors.primary,
                      inactiveTrackColor: AppColors.surfaceContainer,
                      thumbColor: AppColors.primaryContainer,
                      overlayColor: AppColors.primary.withValues(alpha: 0.1),
                      trackHeight: 4,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 8,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 16,
                      ),
                    ),
                    child: RangeSlider(
                      values: controller.priceRange.value,
                      min: controller.minPrice,
                      max: controller.maxPrice,
                      onChanged: (values) => controller.updatePriceRange(values),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '\$${controller.priceRange.value.start.toInt()}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          '\$${controller.priceRange.value.end.toInt()}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )),
        ],
      ),
    );
  }

  Widget _buildLocationRadiusSection(FilterModalController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.onSurface.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Location Radius',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.onSurfaceVariant,
                size: 24,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Obx(() => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: controller.radiusOptions.map((radius) {
                  final isSelected = controller.selectedRadius.value == radius;
                  return _buildChip(
                    label: radius,
                    isSelected: isSelected,
                    onTap: () => controller.selectRadius(radius),
                  );
                }).toList(),
              )),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on,
                  size: 16,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  'Currently filtering: Midwest Region, US',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQualityGradeSection(FilterModalController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.onSurface.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Quality Grade',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          Icon(
            Icons.keyboard_arrow_right,
            color: AppColors.onSurfaceVariant,
            size: 24,
          ),
        ],
      ),
    );
  }

  Widget _buildApplyButton(FilterModalController controller) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => controller.applyFilters(),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.filter_list, size: 20),
            SizedBox(width: 10),
            Text(
              'Apply Filters',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondary : AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isSelected ? AppColors.onSecondary : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
