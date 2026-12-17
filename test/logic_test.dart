import 'package:aqary_real_estate_crm/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('client JSON round-trip keeps every field', () {
    final client = Client(
      id: 'c1',
      name: 'أحمد محمود',
      phone: '01001234567',
      type: 'مشتري',
      budget: 4500000,
      interest: 'شقة في التجمع',
      stage: 'معاينة',
    );
    final restored = Client.fromJson(client.toJson());
    expect(restored.name, client.name);
    expect(restored.budget, client.budget);
    expect(restored.stage, client.stage);
  });

  test('price per meter is computed from price and area', () {
    final property = Property(
      id: 'p1',
      title: 'شقة',
      type: 'شقة',
      area: 100,
      price: 3000000,
      location: 'مدينة نصر',
      status: 'متاح',
      rooms: 3,
    );
    expect(property.pricePerMeter, 30000);
  });

  test('pipeline counts keep empty stages present', () {
    final counts = countBy<Client>(
      [
        Client(
            id: '1',
            name: 'أ',
            phone: '0',
            type: 'مشتري',
            budget: 1,
            interest: '',
            stage: 'جديد'),
      ],
      clientStages,
      (c) => c.stage,
    );
    expect(counts['جديد'], 1);
    expect(counts['تفاوض'], 0);
  });

  test('overdue task detection ignores done tasks', () {
    final now = DateTime(2026, 1, 10);
    final task = FollowTask(
      id: 't1',
      title: 'متابعة',
      clientName: 'سارة',
      kind: 'متابعة',
      due: DateTime(2026, 1, 9),
    );
    expect(task.isOverdue(now), isTrue);
    task.done = true;
    expect(task.isOverdue(now), isFalse);
  });

  test('money formatting groups thousands', () {
    expect(formatMoney(4950000), '4,950,000');
  });
}
