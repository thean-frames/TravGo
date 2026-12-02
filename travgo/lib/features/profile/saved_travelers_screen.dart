import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/models/passenger_model.dart';
import '../../data/repositories/providers.dart';

/// Saved Travelers Management Screen: Add, Edit, and Delete traveler profiles
/// stored persistently in Hive for 1-tap autofill during checkout.
class SavedTravelersScreen extends ConsumerWidget {
  const SavedTravelersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final travelers = ref.watch(savedTravelersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Penumpang Tersimpan')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.secondaryCta,
        foregroundColor: Colors.white,
        onPressed: () => _openTravelerForm(context, ref),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text(
          'Tambah',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: travelers.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.group_add_outlined,
                      size: 52,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Belum ada profil penumpang tersimpan',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Simpan data keluarga atau rekan perjalanan untuk pengisian formulir 1-tap.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: travelers.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final p = travelers[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColors.primaryLight,
                          child: Text(
                            p.fullName.isNotEmpty
                                ? p.fullName[0].toUpperCase()
                                : 'T',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      p.displayName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  StatusBadge(
                                    label: p.passengerType,
                                    tone: StatusBadgeTone.info,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'NIK/Paspor: ${p.idNumber}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              Text(
                                'Lahir: ${p.birthDate} • ${p.nationality}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          onSelected: (action) async {
                            if (action == 'edit') {
                              await _openTravelerForm(
                                context,
                                ref,
                                existing: p,
                              );
                            } else if (action == 'delete') {
                              await ref
                                  .read(savedTravelersProvider.notifier)
                                  .deleteTraveler(p.id);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit_outlined, size: 18),
                                  SizedBox(width: 8),
                                  Text('Ubah'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                    color: AppColors.error,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Hapus',
                                    style: TextStyle(color: AppColors.error),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _openTravelerForm(
    BuildContext context,
    WidgetRef ref, {
    PassengerModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    var title = existing?.title ?? 'Tn.';
    var paxType = existing?.passengerType ?? 'Dewasa';
    final nameCtrl = TextEditingController(text: existing?.fullName ?? '');
    final idCtrl = TextEditingController(text: existing?.idNumber ?? '');
    final birthCtrl = TextEditingController(text: existing?.birthDate ?? '');
    final natCtrl =
        TextEditingController(text: existing?.nationality ?? 'Indonesia');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                24 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        existing == null
                            ? 'Tambah Penumpang Tersimpan'
                            : 'Ubah Data Penumpang',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: title,
                              decoration:
                                  const InputDecoration(labelText: 'Titel'),
                              items: const ['Tn.', 'Ny.', 'Nn.']
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setSheetState(() => title = v ?? 'Tn.'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: paxType,
                              decoration:
                                  const InputDecoration(labelText: 'Kategori'),
                              items: const ['Dewasa', 'Anak', 'Bayi']
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setSheetState(() => paxType = v ?? 'Dewasa'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: nameCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Nama Lengkap'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nama wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: idCtrl,
                        decoration: const InputDecoration(
                          labelText: 'NIK / Nomor Paspor',
                        ),
                        validator: (v) => (v == null || v.trim().length < 6)
                            ? 'Minimal 6 karakter'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: birthCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Tanggal Lahir',
                                hintText: '12 Mei 1994',
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Wajib diisi'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: natCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Kewarganegaraan',
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Wajib diisi'
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: PrimaryButton(
                          label: existing == null
                              ? 'Simpan Penumpang'
                              : 'Simpan Perubahan',
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;
                            final model = PassengerModel(
                              id: existing?.id ??
                                  'TRV-${DateTime.now().millisecondsSinceEpoch}',
                              title: title,
                              fullName: nameCtrl.text.trim(),
                              idNumber: idCtrl.text.trim(),
                              birthDate: birthCtrl.text.trim(),
                              nationality: natCtrl.text.trim(),
                              passengerType: paxType,
                            );
                            await ref
                                .read(savedTravelersProvider.notifier)
                                .upsertTraveler(model);
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
