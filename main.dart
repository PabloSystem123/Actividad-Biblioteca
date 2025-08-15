import 'dart:io';

void main() {
  BibliotecaApp().iniciar();
}

class BibliotecaApp {
  List<Map<String, dynamic>> libros = [];

  void iniciar() {
    print('=== SISTEMA DE GESTIÓN DE BIBLIOTECA DE PABLO ===');
    
    while (true) {
      mostrarMenu();
      String? opcion = stdin.readLineSync()?.trim();
      
      switch (opcion) {
        case '1':
          agregarLibro();
          break;
        case '2':
          listarLibros();
          break;
        case '3':
          actualizarLibro();
          break;
        case '4':
          eliminarLibro();
          break;
        case '5':
          print('¡Gracias por usar el sistema de biblioteca!');
          return;
        default:
          print('❌ Opción inválida. Por favor, selecciona una opción del 1 al 5.');
      }
      
      print('\nPresiona ENTER para continuar...');
      stdin.readLineSync();
    }
  }

  void mostrarMenu() {
    print('\n=== MENÚ PRINCIPAL ===');
    print('1. Agregar libro');
    print('2. Listar libros');
    print('3. Actualizar libro');
    print('4. Eliminar libro');
    print('5. Salir');
    print('Selecciona una opción: ');
  }

  void agregarLibro() {
    print('\n=== AGREGAR NUEVO LIBRO ===');
    
    String titulo = solicitarDato('Título del libro', validarTexto);
    String autor = solicitarDato('Autor del libro', validarTexto);
    int anio = solicitarDato('Año de publicación', validarAnio);
    
    Map<String, dynamic> nuevoLibro = {
      'titulo': titulo,
      'autor': autor,
      'anio': anio
    };
    
    libros.add(nuevoLibro);
    print('✅ Libro agregado exitosamente!');
  }

  void listarLibros() {
    print('\n=== LISTA DE LIBROS ===');
    
    if (libros.isEmpty) {
      print('📚 No hay libros registrados.');
      return;
    }
    
    for (int i = 0; i < libros.length; i++) {
      print('${i + 1}. ${libros[i]['titulo']}');
      print('   Autor: ${libros[i]['autor']}');
      print('   Año: ${libros[i]['anio']}');
      print('   ${'-' * 30}');
    }
    
    print('📊 Total de libros: ${libros.length}');
  }

  void actualizarLibro() {
    print('\n=== ACTUALIZAR LIBRO ===');
    
    if (libros.isEmpty) {
      print('📚 No hay libros para actualizar.');
      return;
    }
    
    listarLibros();
    
    int indice = solicitarDato(
      'Índice del libro a actualizar (1-${libros.length})', 
      (valor) => validarIndice(valor, libros.length)
    );
    
    int indiceReal = indice - 1;
    
    print('\nLibro seleccionado:');
    print('Título: ${libros[indiceReal]['titulo']}');
    print('Autor: ${libros[indiceReal]['autor']}');
    print('Año: ${libros[indiceReal]['anio']}');
    
    print('\nPresiona ENTER para mantener el valor actual, o ingresa uno nuevo:');
    
    String nuevoTitulo = solicitarDatoOpcional('Nuevo título', libros[indiceReal]['titulo'], validarTexto);
    String nuevoAutor = solicitarDatoOpcional('Nuevo autor', libros[indiceReal]['autor'], validarTexto);
    int nuevoAnio = solicitarDatoOpcional('Nuevo año', libros[indiceReal]['anio'].toString(), validarAnio);
    
    libros[indiceReal] = {
      'titulo': nuevoTitulo,
      'autor': nuevoAutor,
      'anio': nuevoAnio
    };
    
    print('✅ Libro actualizado exitosamente!');
  }

  void eliminarLibro() {
    print('\n=== ELIMINAR LIBRO ===');
    
    if (libros.isEmpty) {
      print('📚 No hay libros para eliminar.');
      return;
    }
    
    listarLibros();
    
    int indice = solicitarDato(
      'Índice del libro a eliminar (1-${libros.length})', 
      (valor) => validarIndice(valor, libros.length)
    );
    
    int indiceReal = indice - 1;
    
    print('\n¿Estás seguro de que quieres eliminar este libro?');
    print('Título: ${libros[indiceReal]['titulo']}');
    print('Autor: ${libros[indiceReal]['autor']}');
    
    String? confirmacion = solicitarDato('Escribe "SI" para confirmar', validarConfirmacion);
    
    if (confirmacion.toUpperCase() == 'SI') {
      libros.removeAt(indiceReal);
      print('✅ Libro eliminado exitosamente!');
    } else {
      print('❌ Eliminación cancelada.');
    }
  }

  // Funciones de validación
  String validarTexto(String valor) {
    if (valor.trim().isEmpty) {
      throw FormatException('El valor no puede estar vacío');
    }
    return valor.trim();
  }

  int validarAnio(String valor) {
    int? anio = int.tryParse(valor);
    if (anio == null) {
      throw FormatException('Debes ingresar un número válido');
    }
    if (anio < 1000 || anio > DateTime.now().year) {
      throw FormatException('El año debe estar entre 1000 y ${DateTime.now().year}');
    }
    return anio;
  }

  int validarIndice(String valor, int maximo) {
    int? indice = int.tryParse(valor);
    if (indice == null) {
      throw FormatException('Debes ingresar un número válido');
    }
    if (indice < 1 || indice > maximo) {
      throw FormatException('El índice debe estar entre 1 y $maximo');
    }
    return indice;
  }

  String validarConfirmacion(String valor) {
    if (valor.trim().isEmpty) {
      throw FormatException('Debes ingresar una respuesta');
    }
    return valor.trim();
  }

  // Funciones auxiliares para solicitar datos
  T solicitarDato<T>(String mensaje, T Function(String) validador) {
    while (true) {
      try {
        print('$mensaje: ');
        String? entrada = stdin.readLineSync()?.trim();
        
        if (entrada == null || entrada.isEmpty) {
          print('❌ Este campo es obligatorio. Inténtalo de nuevo.');
          continue;
        }
        
        return validador(entrada);
      } catch (e) {
        print('❌ ${e.toString().replaceFirst('FormatException: ', '')}');
      }
    }
  }

  T solicitarDatoOpcional<T>(String mensaje, T valorActual, T Function(String) validador) {
    while (true) {
      try {
        print('$mensaje [$valorActual]: ');
        String? entrada = stdin.readLineSync()?.trim();
        
        if (entrada == null || entrada.isEmpty) {
          return valorActual;
        }
        
        return validador(entrada);
      } catch (e) {
        print('❌ ${e.toString().replaceFirst('FormatException: ', '')}');
      }
    }
  }
}
