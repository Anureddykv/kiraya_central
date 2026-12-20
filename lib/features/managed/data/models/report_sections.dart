import 'package:kiraya_central/features/managed/data/models/managed_models.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

/// One titled block of a report: label and value rows, then free text.
class ReportSection {
  const ReportSection(this.title, {this.rows = const [], this.text = ''});

  final String title;
  final List<(String, String)> rows;
  final String text;
}

const _conditions = {
  'good': 'Good', 'fair': 'Fair', 'attention': 'Needs attention', 'na': 'Not checked',
};
const _rooms = {
  'exterior': 'Exterior & entrance',
  'living': 'Living & dining',
  'kitchen': 'Kitchen',
  'bedrooms': 'Bedrooms',
  'bathrooms': 'Bathrooms',
  'utilities': 'Water, power & plumbing',
};
const _stages = {
  'foundation': 'Foundation',
  'structure': 'Structure / slabs',
  'masonry': 'Brickwork',
  'plastering': 'Plastering',
  'services': 'Electrical & plumbing',
  'flooring': 'Flooring & tiling',
  'finishing': 'Painting & finishing',
  'handover': 'Ready for handover',
};
const _paidBy = {'upi': 'UPI', 'bank': 'Bank transfer', 'cash': 'Cash', 'cheque': 'Cheque'};
const _categories = {
  'plumbing': 'Plumbing',
  'electrical': 'Electrical',
  'carpentry': 'Carpentry',
  'painting': 'Painting',
  'appliance': 'Appliance',
  'pest': 'Pest control',
  'other': 'Other',
};
const _jobStatus = {
  'reported': 'Reported',
  'quoted': 'Quote received',
  'approved': 'Approved',
  'in_progress': 'In progress',
  'completed': 'Completed',
};
const _approval = {
  'pending': 'Awaiting owner',
  'approved': 'Owner approved',
  'declined': 'Owner declined',
  'not_needed': 'Not needed',
};

/// A report in the words and order of the website (components/report-view.tsx).
/// Empty values are left out.
List<ReportSection> reportSections(String kind, Map<String, dynamic> d) {
  String text(String key) => '${d[key] ?? ''}'.trim();
  int amount(String key) => (d[key] as num?)?.toInt() ?? 0;
  String rupees(int n) => DemoListing.formatRupees(n);
  String money(String key) => amount(key) == 0 ? '' : rupees(amount(key));

  final sections = switch (kind) {
    'statement' => () {
        final deductions = amount('managementFee') +
            amount('repairs') +
            amount('societyCharges') +
            amount('utilityBills') +
            amount('otherAmount');
        final net = amount('rentReceived') - deductions;
        final paid = amount('paidToOwner');
        final balance = net - paid;
        // Deductions can be more than the rent: then the owner owes the
        // difference, which must never read as "paid in advance".
        final balanceLabel = balance > 0
            ? 'Still to be paid to you'
            : balance == 0
                ? null
                : net >= 0
                    ? 'Paid in advance'
                    : paid > 0
                        ? 'Total due from you'
                        : null;
        return [
          ReportSection('Rent', rows: [
            ('Tenant', text('tenantName')),
            ('Rent due', money('rentDue')),
            ('Rent received', rupees(amount('rentReceived'))),
            ('Received on', dayLabel(d['receivedOn'])),
            ('Paid by', _paidBy[d['paymentMode']] ?? ''),
          ]),
          if (deductions > 0)
            ReportSection('Deductions', rows: [
              ('Management fee', money('managementFee')),
              ('Repairs & maintenance', money('repairs')),
              ('Society / maintenance charges', money('societyCharges')),
              ('Utility bills', money('utilityBills')),
              (text('otherLabel').isEmpty ? 'Other' : text('otherLabel'), money('otherAmount')),
              ('Total deductions', rupees(deductions)),
            ]),
          ReportSection('Summary', rows: [
            (net < 0 ? 'Due from you' : 'Net amount for you', rupees(net.abs())),
            if (net >= 0 || paid > 0) ('Paid to you', rupees(paid)),
            ('Paid on', dayLabel(d['paidOn'])),
            ('Reference', text('reference')),
            if (balanceLabel != null) (balanceLabel, rupees(balance.abs())),
          ]),
          ReportSection('Notes', text: text('notes')),
        ];
      }(),
    'inspection' => [
        ReportSection('Overview', rows: [
          ('Overall condition', _conditions[d['overall']] ?? ''),
          ('Inspected by', text('inspectedBy')),
          ('Electricity meter', text('meterElectricity')),
          ('Water meter', text('meterWater')),
        ]),
        for (final MapEntry(key: room, value: name) in _rooms.entries)
          if ((d['areas'] as Map?)?[room] case final Map area)
            ReportSection(
              name,
              rows: [('Condition', _conditions[area['condition']] ?? '')],
              text: '${area['notes'] ?? ''}'.trim(),
            ),
        ReportSection('Issues found', text: text('issues')),
        ReportSection('What we recommend', text: text('actions')),
      ],
    'construction' => [
        ReportSection('Progress', rows: [
          ('Stage', _stages[d['stage']] ?? ''),
          ('Complete', '${amount('percent')}%'),
          ('Inspected by', text('inspectedBy')),
          ('Expected completion', text('expectedCompletion')),
        ]),
        ReportSection('Work done since the last visit', text: text('workDone')),
        ReportSection('Quality observations', text: text('quality')),
        ReportSection('Concerns', text: text('concerns')),
        ReportSection('Next steps', text: text('nextSteps')),
      ],
    'maintenance' => [
        ReportSection('Job', rows: [
          ('Issue', text('issue')),
          ('Category', _categories[d['category']] ?? ''),
          ('Status', _jobStatus[d['status']] ?? ''),
          ('Vendor', text('vendor')),
          ('Quote', money('quoteAmount')),
          ('Owner approval', _approval[d['ownerApproval']] ?? ''),
          ('Completed on', dayLabel(d['completedOn'])),
          ('Final cost', money('finalCost')),
        ]),
        ReportSection('Notes', text: text('notes')),
      ],
    _ => const <ReportSection>[],
  };
  return [
    for (final s in sections)
      if (s.text.isNotEmpty || s.rows.any((r) => r.$2.isNotEmpty))
        ReportSection(
          s.title,
          rows: [for (final r in s.rows) if (r.$2.isNotEmpty) r],
          text: s.text,
        ),
  ];
}
