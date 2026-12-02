import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/airport_model.dart';

/// Bottom Sheet airport selector supporting IATA code, city, and name search.
class AirportPickerSheet extends StatefulWidget {
  final String title;
  final List<AirportModel> airports;
  final String? excludeCode;

  const AirportPickerSheet({
    super.key,
    required this.title,
    required this.airports,
    this.excludeCode,
  });

  static Future<AirportModel?> show(
    BuildContext context, {
    required String title,
    required List<AirportModel> airports,
    String? excludeCode,
  }) {
    return showModalBottomSheet<AirportModel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AirportPickerSheet(
        title: title,
        airports: airports,
        excludeCode: excludeCode,
      ),
    );
  }

  @override
  State<AirportPickerSheet> createState() => _AirportPickerSheetState();
}

class _AirportPickerSheetState extends State<AirportPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.airports.where((a) {
      if (a.code == widget.excludeCode) return false;
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return a.code.toLowerCase().contains(q) ||
          a.city.toLowerCase().contains(q) ||
          a.name.toLowerCase().contains(q);
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    autofocus: true,
                    onChanged: (val) => setState(() => _query = val),
                    decoration: const InputDecoration(
                      hintText: 'Cari kode IATA (CGK, KNO, DPS, SUB) atau kota',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(
                      child: Text('Bandara tidak ditemukan'),
                    )
                  : ListView.separated(
                      controller: scrollController,
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const Divider(),
                      itemBuilder: (context, index) {
                        final airport = filtered[index];
                        return ListTile(
                          onTap: () => Navigator.pop(context, airport),
                          leading: Container(
                            width: 50,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              airport.code,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          title: Text(
                            '${airport.city} (${airport.code})',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${airport.name} • ${airport.country}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
