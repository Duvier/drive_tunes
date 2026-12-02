import 'package:drive_tunes/shared/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: DSTheme.dark,
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  testWidgets('DSPrimaryButton llama onPressed y no actúa si está cargando',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(DSPrimaryButton(label: 'Play', onPressed: () => taps++)),
    );
    await tester.tap(find.text('Play'));
    expect(taps, 1);

    await tester.pumpWidget(
      _wrap(
        DSPrimaryButton(label: 'Play', onPressed: () => taps++, isLoading: true),
      ),
    );
    await tester.tap(find.byType(DSPrimaryButton));
    expect(taps, 1);
  });

  testWidgets('DSSecondaryButton es sólido #2C2C30 sin glow', (tester) async {
    await tester.pumpWidget(
      _wrap(DSSecondaryButton(label: 'Cancelar', onPressed: () {})),
    );
    final box = tester
        .widgetList<DecoratedBox>(find.descendant(
          of: find.byType(DSSecondaryButton),
          matching: find.byType(DecoratedBox),
        ))
        .map((d) => d.decoration)
        .whereType<BoxDecoration>()
        .first;
    expect(box.color, DSColors.elevated);
    expect(box.boxShadow, isNull);
  });

  testWidgets('DSSwitch alterna valor', (tester) async {
    bool? result;
    await tester.pumpWidget(
      _wrap(DSSwitch(value: false, onChanged: (v) => result = v)),
    );
    await tester.tap(find.byType(DSSwitch));
    expect(result, isTrue);
  });

  testWidgets('DSRadio notifica su valor', (tester) async {
    int? result;
    await tester.pumpWidget(
      _wrap(DSRadio<int>(value: 2, groupValue: 1, onChanged: (v) => result = v)),
    );
    await tester.tap(find.byType(DSRadio<int>));
    expect(result, 2);
  });

  testWidgets('DSSegmentedControl cambia de pestaña', (tester) async {
    String? result;
    await tester.pumpWidget(
      _wrap(
        DSSegmentedControl<String>(
          segments: const {'a': 'Canciones', 'b': 'Álbumes'},
          selected: 'a',
          onChanged: (v) => result = v,
        ),
      ),
    );
    await tester.tap(find.text('Álbumes'));
    expect(result, 'b');
  });

  testWidgets('DSTextField muestra error inline', (tester) async {
    await tester.pumpWidget(
      _wrap(const DSTextField(label: 'Nombre', errorText: 'Requerido')),
    );
    expect(find.text('Requerido'), findsOneWidget);
    expect(find.byType(DSInlineError), findsOneWidget);
    final style = tester.widget<Text>(find.text('Requerido')).style!;
    expect(style.color, DSColors.errorText);
    expect(style.fontSize, 12);
  });

  testWidgets('DSAlertBanner ejecuta su acción', (tester) async {
    var pressed = false;
    await tester.pumpWidget(
      _wrap(
        DSAlertBanner(
          message: 'Sin permisos',
          type: DSSemantic.warning,
          actionLabel: 'Abrir',
          onAction: () => pressed = true,
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    expect(pressed, isTrue);
  });

  testWidgets('showDSToast muestra y oculta el toast', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      _wrap(Builder(builder: (c) {
        ctx = c;
        return const SizedBox();
      })),
    );
    showDSToast(ctx, message: 'Guardado', type: DSSemantic.success);
    await tester.pump();
    expect(find.text('Guardado'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Guardado'), findsNothing);
  });

  testWidgets('showDSModal muestra título y acciones', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      _wrap(Builder(builder: (c) {
        ctx = c;
        return const SizedBox();
      })),
    );
    showDSModal<void>(
      ctx,
      builder: (context) => DSModal(
        title: 'Eliminar playlist',
        message: '¿Seguro?',
        actions: [
          DSDestructiveButton(label: 'Eliminar', onPressed: () {}),
          DSSecondaryButton(label: 'Cancelar', onPressed: () {}),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Eliminar playlist'), findsOneWidget);
    expect(find.byType(DSDestructiveButton), findsOneWidget);
    final title = tester.widget<Text>(find.text('Eliminar playlist'));
    expect(title.style!.fontFamily, DSTypography.serifFamily);
  });
}
