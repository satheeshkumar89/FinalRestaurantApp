import 'package:dfd_restaurant_partner/widgets/custom_icon_widget.dart';
import 'package:dfd_restaurant_partner/widgets/custom_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

/// Widget for displaying a collapsible menu category section
class MenuCategorySection extends StatefulWidget {
  final String categoryName;
  final int itemCount;
  final bool isAvailable;
  final List<Map<String, dynamic>> items;
  final Function(bool) onAvailabilityToggle;
  final Function(Map<String, dynamic>) onItemEdit;
  final Function(Map<String, dynamic>) onItemDelete;
  final Function(Map<String, dynamic>) onItemOutOfStock;
  final Function(Map<String, dynamic>, bool) onItemAvailabilityToggle;
  final bool isExpanded;
  final VoidCallback onToggleExpand;

  const MenuCategorySection({
    super.key,
    required this.categoryName,
    required this.itemCount,
    required this.isAvailable,
    required this.items,
    required this.onAvailabilityToggle,
    required this.onItemEdit,
    required this.onItemDelete,
    required this.onItemOutOfStock,
    required this.onItemAvailabilityToggle,
    required this.isExpanded,
    required this.onToggleExpand,
  });

  @override
  State<MenuCategorySection> createState() => _MenuCategorySectionState();
}

class _MenuCategorySectionState extends State<MenuCategorySection> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.08),
            offset: const Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        children: [
          _buildCategoryHeader(theme),
          if (widget.isExpanded) _buildItemsList(theme),
        ],
      ),
    );
  }

  Widget _buildCategoryHeader(ThemeData theme) {
    return InkWell(
      onTap: widget.onToggleExpand,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: widget.isExpanded ? 'expand_more' : 'chevron_right',
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              size: 24,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.categoryName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    '${widget.itemCount} ${widget.itemCount == 1 ? 'item' : 'items'}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 12.w,
              child: Switch(
                value: widget.isAvailable,
                onChanged: widget.onAvailabilityToggle,
                activeColor: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsList(ThemeData theme) {
    if (widget.items.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          children: [
            CustomIconWidget(
              iconName: 'restaurant_menu',
              color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
              size: 48,
            ),
            SizedBox(height: 2.h),
            Text(
              'No items in this category',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Add your first item to get started',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      itemCount: widget.items.length,
      separatorBuilder: (context, index) => SizedBox(height: 1.h),
      itemBuilder: (context, index) {
        final item = widget.items[index];
        return _buildMenuItem(item, theme);
      },
    );
  }

  Widget _buildMenuItem(Map<String, dynamic> item, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              bottomLeft: Radius.circular(8),
            ),
            child: CustomImageWidget(
              imageUrl: item['image'] as String,
              width: 18.w, // Slightly reduced width
              height: 18.w,
              fit: BoxFit.cover,
              semanticLabel: item['semanticLabel'] as String,
            ),
          ),
          Expanded(
            flex: 3, // Give more weight to the middle section
            child: Padding(
              padding: EdgeInsets.all(3.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 2.w,
                          vertical: 0.5.h,
                        ),
                        decoration: BoxDecoration(
                          color: (item['isVeg'] as bool)
                              ? Colors.green.withValues(alpha: 0.1)
                              : Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: (item['isVeg'] as bool)
                                ? Colors.green
                                : Colors.red,
                            width: 1,
                          ),
                        ),
                        child: CustomIconWidget(
                          iconName: 'circle',
                          color: (item['isVeg'] as bool)
                              ? Colors.green
                              : Colors.red,
                          size: 8,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: Text(
                          item['name'] as String,
                          style: theme.textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    '₹${(item['price'] as double).toStringAsFixed(2)}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Row(
                    children: [
                      CustomIconWidget(
                        iconName: 'schedule',
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        size: 14,
                      ),
                      SizedBox(width: 1.w),
                      Text(
                        '${item['prepTime']} min',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(right: 3.w),
            child: Column(
              children: [
                SizedBox(
                  width: 12.w, // Constrain switch width
                  child: Switch(
                    value: item['isAvailable'] as bool,
                    onChanged: (value) =>
                        widget.onItemAvailabilityToggle(item, value),
                    activeColor: theme.colorScheme.primary,
                  ),
                ),
                PopupMenuButton<String>(
                  icon: CustomIconWidget(
                    iconName: 'more_vert',
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    size: 20,
                  ),
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        widget.onItemEdit(item);
                        break;

                      case 'delete':
                        widget.onItemDelete(item);
                        break;

                      case 'out_of_stock':
                        widget.onItemOutOfStock(item);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'edit',
                            color: theme.colorScheme.onSurface,
                            size: 20,
                          ),
                          SizedBox(width: 3.w),
                          Text('Edit', style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'delete',
                            color: theme.colorScheme.error,
                            size: 20,
                          ),
                          SizedBox(width: 3.w),
                          Text(
                            'Delete',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'out_of_stock',
                      child: Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'block',
                            color: theme.colorScheme.error,
                            size: 20,
                          ),
                          SizedBox(width: 3.w),
                          Text(
                            'Mark Out of Stock',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
