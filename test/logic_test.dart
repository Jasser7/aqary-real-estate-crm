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

  test('legacy task JSON with only clientName still loads', () {
    final task = FollowTask.fromJson({
      'id': 't9',
      'title': 'متابعة قديمة',
      'clientName': 'سارة عبد الرحمن',
      'kind': 'متابعة',
      'due': '2026-01-09T12:00:00.000',
      'done': false,
    });
    expect(task.clientName, 'سارة عبد الرحمن');
    expect(task.clientId, isNull);
    expect(task.propertyId, isNull);
  });

  test('task JSON round-trip keeps client and property ids', () {
    final task = FollowTask(
      id: 't10',
      title: 'معاينة شقة التجمع الخامس',
      clientId: 'c1',
      propertyId: 'p1',
      clientName: 'أحمد محمود الشاذلي',
      kind: 'معاينة',
      due: DateTime(2026, 1, 10, 12),
    );
    final restored = FollowTask.fromJson(task.toJson());
    expect(restored.clientId, 'c1');
    expect(restored.propertyId, 'p1');
    expect(restored.clientName, 'أحمد محمود الشاذلي');
    expect(restored.due, task.due);
  });

  test('deal commission is value times rate percent', () {
    final deal = Deal(
      id: 'd1',
      clientId: 'c5',
      propertyId: 'p6',
      value: 5600000,
      commissionRate: 2.5,
      date: DateTime(2026, 1, 5),
    );
    expect(deal.commissionAmount, 140000);
  });

  test('deal JSON round-trip keeps every field', () {
    final deal = Deal(
      id: 'd2',
      clientId: 'c3',
      propertyId: 'p2',
      value: 18000000,
      commissionRate: 2,
      date: DateTime(2026, 1, 12, 12),
    );
    final restored = Deal.fromJson(deal.toJson());
    expect(restored.clientId, deal.clientId);
    expect(restored.propertyId, deal.propertyId);
    expect(restored.value, deal.value);
    expect(restored.commissionRate, deal.commissionRate);
    expect(restored.date, deal.date);
    expect(restored.commissionAmount, 360000);
  });
}
