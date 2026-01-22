import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// App bar variant types
enum CustomAppBarVariant {
  standard,
  centered,
  large,
  transparent,
}

/// Custom app bar widget for restaurant management app
/// Implements clean, professional design with contextual actions
/// Optimized for quick access to critical functions during operations
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final CustomAppBarVariant variant;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final PreferredSizeWidget? bottom;
  final SystemUiOverlayStyle? systemOverlayStyle;

  const CustomAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.variant = CustomAppBarVariant.standard,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.showBackButton = false,
    this.onBackPressed,
    this.bottom,
    this.systemOverlayStyle,
  });

  @override
  Size get preferredSize {
    final double height = variant == CustomAppBarVariant.large ? 120.0 : 56.0;
    final double bottomHeight = bottom?.preferredSize.height ?? 0.0;
    return Size.fromHeight(height + bottomHeight);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final effectiveBackgroundColor = backgroundColor ??
        (variant == CustomAppBarVariant.transparent
            ? Colors.transparent
            : theme.appBarTheme.backgroundColor);

    final effectiveForegroundColor = foregroundColor ??
        theme.appBarTheme.foregroundColor ??
        theme.colorScheme.onSurface;

    final effectiveElevation = variant == CustomAppBarVariant.transparent
        ? 0.0
        : (elevation ?? theme.appBarTheme.elevation ?? 2.0);

    // System overlay style for status bar
    final overlayStyle = systemOverlayStyle ??
        (isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
              ));

    return AppBar(
      systemOverlayStyle: overlayStyle,
      backgroundColor: effectiveBackgroundColor,
      foregroundColor: effectiveForegroundColor,
      elevation: effectiveElevation,
      shadowColor: theme.colorScheme.shadow.withValues(alpha: 0.2),
      centerTitle: variant == CustomAppBarVariant.centered ||
          variant == CustomAppBarVariant.large,
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: _buildLeading(context, effectiveForegroundColor),
      title: _buildTitle(context, effectiveForegroundColor),
      actions: _buildActions(context),
      bottom: bottom,
      toolbarHeight: variant == CustomAppBarVariant.large ? 120.0 : 56.0,
    );
  }

  Widget? _buildLeading(BuildContext context, Color foregroundColor) {
    if (leading != null) {
      return leading;
    }

    if (!automaticallyImplyLeading) {
      return null;
    }

    if (showBackButton || Navigator.of(context).canPop()) {
      return IconButton(
        icon: const Icon(Icons.arrow_back),
        color: foregroundColor,
        iconSize: 24,
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(
          minWidth: 48,
          minHeight: 48,
        ),
        onPressed: onBackPressed ?? () => Navigator.of(context).pop(),
        tooltip: 'Back',
      );
    }

    return null;
  }

  Widget? _buildTitle(BuildContext context, Color foregroundColor) {
    if (titleWidget != null) {
      return titleWidget;
    }

    if (title == null) {
      return null;
    }

    final textStyle = variant == CustomAppBarVariant.large
        ? GoogleFonts.inter(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: foregroundColor,
            letterSpacing: 0,
            height: 1.29,
          )
        : GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: foregroundColor,
            letterSpacing: 0.15,
            height: 1.27,
          );

    return Text(
      title!,
      style: textStyle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  List<Widget>? _buildActions(BuildContext context) {
    if (actions == null || actions!.isEmpty) {
      return null;
    }

    return actions!
        .map((action) => Padding(
              padding: const EdgeInsets.only(right: 4),
              child: action,
            ))
        .toList();
  }
}

/// Custom app bar with online/offline toggle for restaurant operations
class CustomAppBarWithStatus extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final bool isOnline;
  final ValueChanged<bool>? onStatusChanged;
  final List<Widget>? actions;
  final bool showBackButton;
  final VoidCallback? onBackPressed;

  const CustomAppBarWithStatus({
    super.key,
    required this.title,
    required this.isOnline,
    this.onStatusChanged,
    this.actions,
    this.showBackButton = false,
    this.onBackPressed,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56.0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CustomAppBar(
      title: title,
      showBackButton: showBackButton,
      onBackPressed: onBackPressed,
      actions: [
        _buildStatusToggle(context, theme),
        if (actions != null) ...actions!,
      ],
    );
  }

  Widget _buildStatusToggle(BuildContext context, ThemeData theme) {
    final statusColor = isOnline
        ? const Color(0xFF38A169) // Success color
        : const Color(0xFF718096); // Text secondary color

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            isOnline ? 'Online' : 'Offline',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: statusColor,
            ),
          ),
          const SizedBox(width: 4),
          Switch(
            value: isOnline,
            onChanged: onStatusChanged,
            activeColor: statusColor,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}

/// Custom app bar with search functionality
class CustomAppBarWithSearch extends StatefulWidget
    implements PreferredSizeWidget {
  final String title;
  final String searchHint;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onSearchSubmitted;
  final List<Widget>? actions;
  final bool showBackButton;
  final bool automaticallyImplyLeading;

  const CustomAppBarWithSearch({
    super.key,
    required this.title,
    this.searchHint = 'Search...',
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.actions,
    this.showBackButton = false,
    this.automaticallyImplyLeading = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56.0);

  @override
  State<CustomAppBarWithSearch> createState() => _CustomAppBarWithSearchState();
}

class _CustomAppBarWithSearchState extends State<CustomAppBarWithSearch> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _startSearch() {
    setState(() {
      _isSearching = true;
    });
    _searchFocusNode.requestFocus();
  }

  void _stopSearch() {
    setState(() {
      _isSearching = false;
      _searchController.clear();
    });
    _searchFocusNode.unfocus();
    if (widget.onSearchChanged != null) {
      widget.onSearchChanged!('');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CustomAppBar(
      titleWidget: _isSearching ? _buildSearchField(theme) : null,
      title: _isSearching ? null : widget.title,
      showBackButton: widget.showBackButton,
      automaticallyImplyLeading: widget.automaticallyImplyLeading,
      actions: [
        if (!_isSearching)
          IconButton(
            icon: const Icon(Icons.search),
            iconSize: 24,
            padding: const EdgeInsets.all(12),
            constraints: const BoxConstraints(
              minWidth: 48,
              minHeight: 48,
            ),
            onPressed: _startSearch,
            tooltip: 'Search',
          ),
        if (_isSearching)
          IconButton(
            icon: const Icon(Icons.close),
            iconSize: 24,
            padding: const EdgeInsets.all(12),
            constraints: const BoxConstraints(
              minWidth: 48,
              minHeight: 48,
            ),
            onPressed: _stopSearch,
            tooltip: 'Close search',
          ),
        if (!_isSearching && widget.actions != null) ...widget.actions!,
      ],
    );
  }

  Widget _buildSearchField(ThemeData theme) {
    return TextField(
      controller: _searchController,
      focusNode: _searchFocusNode,
      style: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: theme.colorScheme.onSurface,
      ),
      decoration: InputDecoration(
        hintText: widget.searchHint,
        hintStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
      ),
      onChanged: widget.onSearchChanged,
      onSubmitted: (_) {
        if (widget.onSearchSubmitted != null) {
          widget.onSearchSubmitted!();
        }
      },
      textInputAction: TextInputAction.search,
    );
  }
}
