import 'package:flutter/material.dart';

import '../providers/configurator_provider.dart';
import '../theme/design_tokens.dart';
import 'visual.dart';

/// Rincian daya yang menempel pada catu daya. Bisa dilipat supaya tidak
/// menghabiskan ruang daftar komponen.
class PanelDaya extends StatefulWidget {
  const PanelDaya({super.key, required this.prov});

  final ConfiguratorProvider prov;

  @override
  State<PanelDaya> createState() => _PanelDayaState();
}

class _PanelDayaState extends State<PanelDaya> {
  bool _buka = false;

  @override
  Widget build(BuildContext context) {
    final prov = widget.prov;
    return Container(
      margin: const EdgeInsets.fromLTRB(RgSpace.s4, RgSpace.s3, RgSpace.s4, 0),
      decoration: BoxDecoration(
        color: RgColors.surfaceRaised,
        borderRadius: BorderRadius.circular(RgRadius.sm),
        border: Border.all(color: RgColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _buka = !_buka),
            borderRadius: BorderRadius.circular(RgRadius.sm),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: RgSpace.s3,
                vertical: RgSpace.s2,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PERKIRAAN DAYA SISTEM', style: RgType.micro),
                        const SizedBox(height: 2),
                        Text(
                          '${prov.dayaSistem} W terpakai · '
                          'PSU ${prov.rentangPsuSistem}',
                          style: RgType.caption,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _buka ? Icons.expand_less : Icons.expand_more,
                    size: RgSize.iconMd,
                    color: RgColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (_buka) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(RgSpace.s3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (label, watt) in prov.rincianDaya)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Expanded(child: Text(label, style: RgType.caption)),
                          Text('$watt W', style: RgType.caption),
                        ],
                      ),
                    ),
                  const Divider(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text('Total terpakai', style: RgType.body),
                      ),
                      Text('${prov.dayaSistem} W', style: RgType.numeric),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Expanded(
                        child: Text('Anjuran catu daya', style: RgType.caption),
                      ),
                      Text(prov.rentangPsuSistem, style: RgType.caption),
                    ],
                  ),
                  const SizedBox(height: RgSpace.s2),
                  Wrap(
                    spacing: RgSpace.s2,
                    children: [
                      for (final pilihan in const [0, 25, 40, 60])
                        ChipSaring(
                          label: pilihan == 0
                              ? 'Tanpa periferal'
                              : '+$pilihan W',
                          aktif: prov.config.periferalWatt == pilihan,
                          onTap: () => prov.aturPeriferal(pilihan),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
