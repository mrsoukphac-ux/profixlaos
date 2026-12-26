import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/core/network/api_client.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('ProfixLaos Login screen renders Lao branding and role selector',
      (WidgetTester tester) async {
    await tester.pumpWidget(ProfixLaosApp(apiClient: ApiClient()));
    await tester.pumpAndSettle();

    expect(find.text('ProfixLaos'), findsOneWidget);
    expect(find.text('ຜູ້ຄົ້ນຫາຊ່າງ (ລູກຄ້າ)'), findsOneWidget);
    expect(find.text('ຊ່າງສ້ອມແປງ (ຊ່າງ)'), findsOneWidget);
  });
}
