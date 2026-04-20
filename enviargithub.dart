import 'dart:io';

void main() async {
  print('==================================================');
  print('🤖 Agente Interactivo: Subir a GitHub 🚀');
  print('==================================================\n');

  // 1: Pedir el link del nuevo repositorio
  stdout.write('1. Ingresa el link de tu nuevo repositorio en GitHub: ');
  String? repoLink = stdin.readLineSync();
  if (repoLink == null || repoLink.trim().isEmpty) {
    print('❌ Error: El link del repositorio es obligatorio.');
    return;
  }

  // 2: Pedir el mensaje del commit
  stdout.write('2. Ingresa un mensaje para tu commit (ej. "Mi primer proyecto"): ');
  String? commitMessage = stdin.readLineSync();
  if (commitMessage == null || commitMessage.trim().isEmpty) {
    print('❌ Error: El mensaje del commit no puede estar vacío.');
    return;
  }

  // 3: Pedir la rama, con 'main' por default
  stdout.write('3. Ingresa el nombre de la rama (Presiona ENTER para usar "main"): ');
  String? branch = stdin.readLineSync();
  if (branch == null || branch.trim().isEmpty) {
    branch = 'main';
  }

  print('\n⏳ Iniciando el proceso... por favor espera.\n');

  try {
    // Revisar si ya es un repositorio de git
    var statusResult = await Process.run('git', ['status']);
    if (statusResult.exitCode != 0) {
      print('📦 Inicializando repositorio Git...');
      await runGitCommand(['init']);
    }

    print('➕ Añadiendo todos los archivos al área de preparación...');
    await runGitCommand(['add', '.']);

    print('💾 Guardando los cambios locales (Commit)...');
    await runGitCommand(['commit', '-m', commitMessage]);

    print('🌿 Configurando la rama principal a "$branch"...');
    await runGitCommand(['branch', '-M', branch]);

    // Manejar el control de remotos (origin)
    var remoteResult = await Process.run('git', ['remote']);
    if (remoteResult.stdout.toString().contains('origin')) {
       print('🔄 Actualizando la URL del repositorio remoto...');
       await runGitCommand(['remote', 'set-url', 'origin', repoLink.trim()]);
    } else {
       print('🔗 Conectando con tu repositorio remoto de GitHub...');
       await runGitCommand(['remote', 'add', 'origin', repoLink.trim()]);
    }

    print('🚀 Subiendo todo a GitHub... esto puede tardar unos segundos.');
    await Process.start('git', ['push', '-u', 'origin', branch], mode: ProcessStartMode.inheritStdio);

    print('\n✅ ¡Felicidades! Tu proyecto se ha subido exitosamente a GitHub. 🎉');
  } catch (e) {
    print('\n❌ Ocurrió un error: $e');
    print('Asegúrate de tener Git instalado y de haber iniciado sesión.');
  }
}

// Función auxiliar para ejecutar comandos de Git
Future<void> runGitCommand(List<String> args) async {
  var result = await Process.run('git', args);
  if (result.exitCode != 0) {
    throw Exception('\nFalló el comando: git ${args.join(' ')}\nDetalle del error:\n${result.stderr}');
  }
}
