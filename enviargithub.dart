import 'dart:io';

void main() async {
  print('=======================================');
  print('   AUTOMATIZACIÓN DE GITHUB (DART)     ');
  print('=======================================');

  // 1. Verificar si git está instalado
  try {
    await Process.run('git', ['--version']);
  } catch (e) {
    print('Error: Git no está instalado o no se encuentra en el PATH.');
    return;
  }

  // 2. Solicitar URL del repositorio
  stdout.write('\n[1/4] Introduce la URL del repositorio de GitHub: ');
  String? repoUrl = stdin.readLineSync()?.trim();

  if (repoUrl == null || repoUrl.isEmpty) {
    print('Error: La URL del repositorio es obligatoria.');
    return;
  }

  // 3. Solicitar mensaje de commit
  stdout.write('[2/4] Introduce el mensaje del commit (Enter para "Actualización"): ');
  String? commitMsg = stdin.readLineSync()?.trim();
  if (commitMsg == null || commitMsg.isEmpty) {
    commitMsg = 'Actualización';
  }

  // 4. Solicitar nombre de la rama
  stdout.write('[3/4] Introduce el nombre de la rama (Enter para "main"): ');
  String? branch = stdin.readLineSync()?.trim();
  if (branch == null || branch.isEmpty) {
    branch = 'main';
  }

  print('\n[4/4] Iniciando proceso de subida...');

  try {
    // Inicializar git si no existe
    if (!Directory('.git').existsSync()) {
      print('-> Inicializando repositorio Git local...');
      await _runCommand('git', ['init']);
    }

    // Agregar archivos
    print('-> Agregando archivos...');
    await _runCommand('git', ['add', '.']);

    // Commit
    print('-> Realizando commit...');
    await _runCommand('git', ['commit', '-m', commitMsg]);

    // Renombrar rama
    print('-> Configurando rama principal a "$branch"...');
    await _runCommand('git', ['branch', '-M', branch]);

    // Configurar remoto
    print('-> Configurando remoto "origin"...');
    // Intentamos eliminar el remoto origin si ya existe para evitar conflictos
    await Process.run('git', ['remote', 'remove', 'origin']);
    await _runCommand('git', ['remote', 'add', 'origin', repoUrl]);

    // Push
    print('-> Subiendo cambios a GitHub (esto puede tardar un momento)...');
    print('NOTA: Si es la primera vez, es posible que se abra una ventana de autenticación.');
    
    // Usamos inheritStdio para que el usuario pueda interactuar si git pide credenciales
    final process = await Process.start('git', ['push', '-u', 'origin', branch], mode: ProcessStartMode.inheritStdio);
    final exitCode = await process.exitCode;

    if (exitCode == 0) {
      print('\n=======================================');
      print('   ¡PROYECTO SUBIDO CON ÉXITO!         ');
      print('=======================================');
      print('Repositorio: $repoUrl');
      print('Rama: $branch');
    } else {
      print('\n[!] El comando "git push" terminó con código de error $exitCode.');
    }

  } catch (e) {
    print('\n[!] Ocurrió un error inesperado:');
    print(e);
  }
}

/// Ejecuta un comando y espera a que termine. Lanza una excepción si falla.
Future<void> _runCommand(String command, List<String> arguments) async {
  final result = await Process.run(command, arguments);
  if (result.exitCode != 0) {
    // Si el error es de commit por no haber cambios, lo ignoramos amigablemente
    if (command == 'git' && arguments.contains('commit') && result.stdout.toString().contains('nothing to commit')) {
      print('   (No hay cambios nuevos para confirmar)');
      return;
    }
    throw Exception('Fallo en: $command ${arguments.join(' ')}\nError: ${result.stderr}');
  }
}
