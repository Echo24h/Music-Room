import 'dart:async';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:build/build.dart';
import 'package:glob/glob.dart';

Builder hydrationParserBuilder(BuilderOptions options) => HydrationParserBuilder();

class HydrationParserBuilder implements Builder {
  @override
  final buildExtensions = const {
    r'$lib$': ['core/hydration/src/gen/screen.hydration.dart'],
  };

  @override
  Future<void> build(BuildStep buildStep) async {
    final annotatedElements = <String, _WidgetHydrationInfo>{};
    final classChildrenMap = <String, Set<String>>{};
    final routeScreens = <String>{};

    final dartFiles = Glob('lib/**.dart');
    await for (final input in buildStep.findAssets(dartFiles)) {
      if (input.path.endsWith('.g.dart')) continue;

      final unit = await buildStep.resolver.compilationUnitFor(input);

      for (final declaration in unit.declarations) {
        if (declaration is! ClassDeclaration) continue;
        String className = '';
        try {
          className =
              (declaration as dynamic).name?.lexeme ??
              (declaration as dynamic).namePart?.lexeme ??
              '';
        } catch (_) {}
        if (className.isEmpty) continue;

        // Check if class is marked as a Route / Entry screen
        final isRoute = declaration.metadata.any((m) => m.name.name == 'HydratedRoute');
        if (isRoute) {
          routeScreens.add(className);
        }

        // Check @RequireDatabaseFields
        for (final meta in declaration.metadata) {
          if (meta.name.name == 'RequireDatabaseFields') {
            final args = meta.arguments?.arguments ?? [];
            if (args.isEmpty) continue;

            final fieldsArg = args.first;
            final fields = <String>[];

            if (fieldsArg is SetOrMapLiteral) {
              for (final el in fieldsArg.elements) {
                fields.add(el.toSource());
              }
            }

            var mode = 'PatchFetchMode.atScreenMount';
            for (final dynamic arg in args) {
              try {
                if (arg.name?.label?.name == 'mode') {
                  mode = arg.expression.toSource();
                }
              } catch (_) {}
            }

            annotatedElements[className] = _WidgetHydrationInfo(fields: fields, mode: mode);
          }
        }

        // Collect child widget references inside this class
        final visitor = _WidgetInstantiationVisitor();
        declaration.accept(visitor);
        classChildrenMap[className] = visitor.instantiatedWidgets;
      }
    }

    // Resolve tree for each route: aggregate all descendant fields where mode == atScreenMount
    final routeFieldManifest = <String, Set<String>>{};

    for (final route in routeScreens) {
      final collectedFields = <String>{};
      final visited = <String>{};

      void traverse(String currentClass) {
        if (visited.contains(currentClass)) return;
        visited.add(currentClass);

        final info = annotatedElements[currentClass];
        if (info != null && info.mode.contains('atScreenMount')) {
          collectedFields.addAll(info.fields);
        }

        final children = classChildrenMap[currentClass] ?? {};
        for (final child in children) {
          traverse(child);
        }
      }

      traverse(route);
      routeFieldManifest[route] = collectedFields;
    }

    // Generate output file
    final buffer = StringBuffer()
      ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND')
      ..writeln()
      ..writeln("import 'package:hydration/hydration.dart';")
      ..writeln()
      ..writeln('/// Generated screen hydration registry for immediate route mounting.')
      ..writeln('class AppScreenHydrationRegistry implements ScreenHydrationRegistry {')
      ..writeln('  @override')
      ..writeln('  final Map<Type, Set<DatabaseField>> routeImmediateFields = {');

    for (final entry in routeFieldManifest.entries) {
      buffer.writeln('    ${entry.key}: {');
      for (final f in entry.value) {
        buffer.writeln('      $f,');
      }
      buffer.writeln('    },');
    }

    buffer
      ..writeln('  };')
      ..writeln('}');

    final outputId = AssetId(
      buildStep.inputId.package,
      'lib/core/hydration/src/gen/screen.hydration.dart',
    );

    await buildStep.writeAsString(outputId, buffer.toString());
  }
}

class _WidgetHydrationInfo {
  final List<String> fields;
  final String mode;
  _WidgetHydrationInfo({required this.fields, required this.mode});
}

class _WidgetInstantiationVisitor extends RecursiveAstVisitor<void> {
  final Set<String> instantiatedWidgets = {};

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final dynamic typeNode = node.constructorName.type;
    final typeName =
        typeNode?.name?.lexeme?.toString() ??
        typeNode?.name2?.lexeme?.toString() ??
        typeNode?.toSource() ??
        '';
    if (typeName.isNotEmpty) {
      instantiatedWidgets.add(typeName);
    }
    super.visitInstanceCreationExpression(node);
  }
}
