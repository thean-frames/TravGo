import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/primary_button.dart';

/// Interactive Seat Selection Grid Bottom Sheet for flight add-on selection.
class SeatSelectionSheet extends StatefulWidget {
  final int passengerCount;
  final List<String> initialSeats;

  const SeatSelectionSheet({
    super.key,
    required this.passengerCount,
    required this.initialSeats,
  });

  static Future<List<String>?> show(
    BuildContext context, {
    required int passengerCount,
    required List<String> initialSeats,
  }) {
    return showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SeatSelectionSheet(
        passengerCount: passengerCount,
        initialSeats: initialSeats,
      ),
    );
  }

  /// Calculates total seat selection surcharge from seat codes (e.g., 1A, 4C).
  static int calculateSeatsFee(List<String> seats) {
    var total = 0;
    for (final seat in seats) {
      final row = int.tryParse(seat.replaceAll(RegExp(r'[^0-9]'), '')) ?? 5;
      total += row <= 2
          ? AppConstants.extraLegroomSeatFee
          : AppConstants.standardSeatFee;
    }
    return total;
  }

  @override
  State<SeatSelectionSheet> createState() => _SeatSelectionSheetState();
}

class _SeatSelectionSheetState extends State<SeatSelectionSheet> {
  static const _columns = ['A', 'B', 'C', 'D', 'E', 'F'];
  static const _occupiedSeats = {
    '1B',
    '1E',
    '2C',
    '3A',
    '3D',
    '4E',
    '5B',
    '5F',
    '6C',
    '7D',
    '8A',
    '9E',
    '10B',
  };

  late List<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = List<String>.from(widget.initialSeats);
  }

  void _toggleSeat(String seatCode) {
    if (_occupiedSeats.contains(seatCode)) return;
    setState(() {
      if (_selected.contains(seatCode)) {
        _selected.remove(seatCode);
      } else {
        if (_selected.length >= widget.passengerCount) {
          _selected.removeAt(0);
        }
        _selected.add(seatCode);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final fee = SeatSelectionSheet.calculateSeatsFee(_selected);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DraggableScrollableSheet(
      initialChildSize: 0.86,
      minChildSize: 0.6,
      maxChildSize: 0.95,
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
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pilih Kursi Pesawat',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Pilih hingga ${widget.passengerCount} kursi (${_selected.length}/${widget.passengerCount} dipilih)',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (_selected.isNotEmpty)
                    TextButton(
                      onPressed: () => setState(() => _selected.clear()),
                      child: const Text('Reset'),
                    ),
                ],
              ),
            ),
            // Legend
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  _LegendItem(
                    color: AppColors.primary,
                    label: 'Dipilih',
                  ),
                  _LegendItem(
                    color: AppColors.secondaryCtaLight,
                    borderColor: AppColors.secondaryCta,
                    label: 'Extra Legroom (${Formatters.formatCompactIdr(AppConstants.extraLegroomSeatFee)})',
                  ),
                  _LegendItem(
                    color: isDark
                        ? AppColors.darkElevatedSurface
                        : AppColors.backgroundSurface,
                    borderColor: isDark ? AppColors.darkBorder : AppColors.border,
                    label: 'Standar (${Formatters.formatCompactIdr(AppConstants.standardSeatFee)})',
                  ),
                  _LegendItem(
                    color: Colors.grey.shade400,
                    label: 'Terisi',
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                itemCount: 12,
                itemBuilder: (context, rowIdx) {
                  final row = rowIdx + 1;
                  final isExtra = row <= 2;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (int colIdx = 0; colIdx < _columns.length; colIdx++) ...[
                          if (colIdx == 3)
                            SizedBox(
                              width: 34,
                              child: Center(
                                child: Text(
                                  '$row',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          _SeatBox(
                            code: '$row${_columns[colIdx]}',
                            isOccupied:
                                _occupiedSeats.contains('$row${_columns[colIdx]}'),
                            isSelected:
                                _selected.contains('$row${_columns[colIdx]}'),
                            isExtraLegroom: isExtra,
                            onTap: () => _toggleSeat('$row${_columns[colIdx]}'),
                          ),
                          if (colIdx != 2 && colIdx != 5)
                            const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                border: Border(
                  top: BorderSide(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selected.isEmpty
                              ? 'Belum pilih kursi'
                              : 'Kursi: ${_selected.join(', ')}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                        Text(
                          'Biaya kursi: ${Formatters.formatIdr(fee)}',
                          style: const TextStyle(
                            color: AppColors.secondaryCta,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  PrimaryButton(
                    label: 'Simpan Kursi',
                    onPressed: () => Navigator.pop(context, _selected),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SeatBox extends StatelessWidget {
  final String code;
  final bool isOccupied;
  final bool isSelected;
  final bool isExtraLegroom;
  final VoidCallback onTap;

  const _SeatBox({
    required this.code,
    required this.isOccupied,
    required this.isSelected,
    required this.isExtraLegroom,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Color bg;
    Color fg;
    Color border;

    if (isOccupied) {
      bg = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
      fg = Colors.grey.shade500;
      border = Colors.transparent;
    } else if (isSelected) {
      bg = AppColors.primary;
      fg = Colors.white;
      border = AppColors.primaryDark;
    } else if (isExtraLegroom) {
      bg = isDark
          ? AppColors.secondaryCta.withValues(alpha: 0.2)
          : AppColors.secondaryCtaLight;
      fg = AppColors.secondaryCta;
      border = AppColors.secondaryCta;
    } else {
      bg = isDark ? AppColors.darkElevatedSurface : Colors.white;
      fg = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
      border = isDark ? AppColors.darkBorder : AppColors.border;
    }

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: isOccupied ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border),
        ),
        child: isOccupied
            ? Icon(Icons.close_rounded, size: 16, color: fg)
            : Text(
                code,
                style: TextStyle(
                  color: fg,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final Color? borderColor;
  final String label;

  const _LegendItem({
    required this.color,
    this.borderColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: borderColor != null ? Border.all(color: borderColor!) : null,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
