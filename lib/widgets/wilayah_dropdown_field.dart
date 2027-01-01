import 'package:flutter/material.dart';
import '../services/wilayah_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';

class WilayahDropdownField extends StatelessWidget {
  final String label;
  final String hint;
  final IconData icon;
  final WilayahItem? selectedItem;
  final bool isEnabled;
  final bool isLoading;
  final List<WilayahItem> items;
  final String disabledMessage;
  final ValueChanged<WilayahItem?> onChanged;

  const WilayahDropdownField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.selectedItem,
    required this.isEnabled,
    required this.isLoading,
    required this.items,
    required this.disabledMessage,
    required this.onChanged,
  });

  void _showSearchSheet(BuildContext context) {
    if (!isEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(disabledMessage),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (isLoading) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sedang memuat data wilayah...'),
          duration: Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    showModalBottomSheet<WilayahItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _WilayahSearchSheet(
        title: label,
        items: items,
        selectedItem: selectedItem,
      ),
    ).then((result) {
      if (result != null) {
        onChanged(result);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasSelection = selectedItem != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: isEnabled ? () => _showSearchSheet(context) : () => _showSearchSheet(context),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: isEnabled ? Colors.white : const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isEnabled
                  ? (hasSelection ? AppColors.primary.withValues(alpha: 0.5) : const Color(0xFFE5E7EB))
                  : const Color(0xFFEEEEEE),
              width: hasSelection ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isEnabled
                    ? (hasSelection ? AppColors.primary : AppColors.teksAbu)
                    : const Color(0xFF9CA3AF).withValues(alpha: 0.5),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: AppFonts.body(
                        size: 11,
                        color: isEnabled ? AppColors.teksAbu : const Color(0xFF9CA3AF),
                        weight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasSelection ? selectedItem!.formattedName : hint,
                      style: AppFonts.body(
                        size: 14,
                        color: hasSelection
                            ? AppColors.teks
                            : (isEnabled ? const Color(0xFF9CA3AF) : const Color(0xFFD1D5DB)),
                        weight: hasSelection ? FontWeight.w600 : FontWeight.normal,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                )
              else
                Icon(
                  Icons.arrow_drop_down,
                  color: isEnabled ? AppColors.teksAbu : const Color(0xFFD1D5DB),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WilayahSearchSheet extends StatefulWidget {
  final String title;
  final List<WilayahItem> items;
  final WilayahItem? selectedItem;

  const _WilayahSearchSheet({
    required this.title,
    required this.items,
    this.selectedItem,
  });

  @override
  State<_WilayahSearchSheet> createState() => _WilayahSearchSheetState();
}

class _WilayahSearchSheetState extends State<_WilayahSearchSheet> {
  final TextEditingController _searchC = TextEditingController();
  late List<WilayahItem> _filteredItems;

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
    _searchC.addListener(_onSearch);
  }

  @override
  void dispose() {
    _searchC.removeListener(_onSearch);
    _searchC.dispose();
    super.dispose();
  }

  void _onSearch() {
    final query = _searchC.text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredItems = widget.items;
      } else {
        _filteredItems = widget.items
            .where((item) =>
                item.name.toLowerCase().contains(query) ||
                item.formattedName.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.78,
      ),
      margin: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: AppFonts.heading(size: 17),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),

          // Search Field
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: TextField(
              controller: _searchC,
              style: AppFonts.body(),
              decoration: InputDecoration(
                hintText: 'Cari ${widget.title}...',
                hintStyle: AppFonts.body(color: AppColors.teksAbu, size: 13),
                prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.teksAbu),
                suffixIcon: _searchC.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () => _searchC.clear(),
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                filled: true,
                fillColor: const Color(0xFFF3F4F6),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // List Items
          Flexible(
            child: _filteredItems.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 40,
                            color: AppColors.teksAbu,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tidak ditemukan hasil yang cocok',
                            style: AppFonts.body(color: AppColors.teksAbu),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    itemCount: _filteredItems.length,
                    separatorBuilder: (context, index) => const Divider(
                      height: 1,
                      color: Color(0xFFF3F4F6),
                    ),
                    itemBuilder: (context, index) {
                      final item = _filteredItems[index];
                      final isSelected = widget.selectedItem?.id == item.id;

                      return ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        tileColor: isSelected ? AppColors.primarySoft : null,
                        title: Text(
                          item.formattedName,
                          style: AppFonts.body(
                            size: 14,
                            weight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            color: isSelected ? AppColors.primary : AppColors.teks,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_rounded,
                                color: AppColors.primary,
                                size: 20,
                              )
                            : null,
                        onTap: () => Navigator.pop(context, item),
                      );
                    },
                  ),
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
