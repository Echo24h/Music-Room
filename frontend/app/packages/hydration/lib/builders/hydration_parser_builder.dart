import 'dart:async';
import 'dart:io';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:build/build.dart';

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
    final routeImportMap = <String, String>{};

    final dartFiles = <File>[];
    final libDir = Directory('lib');
    if (libDir.existsSync()) {
      for (final entity in libDir.listSync(recursive: true)) {
        if (entity is File &&
            entity.path.endsWith('.dart') &&
            !entity.path.endsWith('.g.dart') &&
            !entity.path.endsWith('screen.hydration.dart')) {
          dartFiles.add(entity);
        }
      }
    }

    for (final file in dartFiles) {
      try {
        final content = file.readAsStringSync();
        if (!content.contains('HydratedRoute') && !content.contains('RequireDatabaseFields')) {
          continue;
        }

        final parseResult = parseString(content: content);
        final unit = parseResult.unit;
        final relPath = file.path.replaceAll('\\', '/');
        final packageUri = relPath.startsWith('lib/')
            ? 'package:app/${relPath.substring(4)}'
            : 'package:app/$relPath';

        for (final declaration in unit.declarations) {
          if (declaration is! ClassDeclaration) continue;
          final className = declaration.namePart.typeName.lexeme;
          if (className.isEmpty) continue;

          // Check @HydratedRoute
          final isRoute = declaration.metadata.any((m) => m.name.name == 'HydratedRoute');
          if (isRoute) {
            routeScreens.add(className);
            routeImportMap[className] = packageUri;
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
              for (final arg in args) {
                try {
                  if ((arg as dynamic).name?.label?.name == 'mode') {
                    mode = (arg as dynamic).expression.toSource();
                  }
                } catch (_) {}
              }

              annotatedElements[className] = _WidgetHydrationInfo(fields: fields, mode: mode);
            }
          }

          // Collect child widget references inside this class
          final visitor = _WidgetInstantiationVisitor();
          try {
            declaration.accept(visitor);
            classChildrenMap[className] = visitor.instantiatedWidgets;
          } catch (_) {}
        }
      } catch (_) {}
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
      ..writeln("import 'package:app/core/database/database.dart';");

    final neededImports = routeFieldManifest.keys
        .map((k) => routeImportMap[k])
        .whereType<String>()
        .toSet()
        .toList()
      ..sort();

    for (final uri in neededImports) {
      buffer.writeln("import '$uri';");
    }

    buffer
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
