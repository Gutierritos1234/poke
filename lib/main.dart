// 1. Importar los paquetes necesarios
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Paquete para peticiones HTTP
import 'dart:convert'; // Para decodificar la respuesta JSON

// 2. Punto de entrada de la app
void main() {
  runApp(const MyApp());
}

// 3. Widget raíz (Stateless)
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Demo HTTP',
      debugShowCheckedModeBanner: false, // Quita la banda de "Debug"
      home: PokemonPage(), // La pantalla principal será nuestro widget Stateful
    );
  }
}

// 4. Widget de la pantalla principal (Stateful)
// (Usamos Stateful porque los datos cambiarán después de la carga)
class PokemonPage extends StatefulWidget {
  const PokemonPage({super.key});

  @override
  State<PokemonPage> createState() => _PokemonPageState();
}

// 5. El Estado de nuestra pantalla
class _PokemonPageState extends State<PokemonPage> {
  // --- Variables de Estado ---
  String _pokemonName = "Cargando..."; // Valor inicial
  String? _pokemonImageUrl; // La URL de la imagen, puede ser nula
  bool _isLoading = true; // Para mostrar un spinner mientras carga
  // -------------------------

  // 6. Este método se llama UNA SOLA VEZ cuando se crea el widget
  @override
  void initState() {
    super.initState();
    // Aquí iniciamos la petición de datos
    fetchPokemonData();
  }

  // 7. La función ASÍNCRONA que hace la petición HTTP
  Future<void> fetchPokemonData() async {
    // Definimos la URL de la API que consultaremos
    final url = Uri.parse('https://pokeapi.co/api/v2/pokemon/ditto');

    try {
      // Hacemos la petición GET y esperamos (await) la respuesta
      final response = await http.get(url);

      // Verificamos si la respuesta fue exitosa (código 200)
      if (response.statusCode == 200) {
        // Si fue exitosa, decodificamos el texto (JSON) a un Mapa de Dart
        final data = jsonDecode(response.body);

        // Extraemos los datos específicos que queremos
        final name = data['name'];
        final imageUrl = data['sprites']['front_default'];

        // ACTUALIZAMOS EL ESTADO para redibujar la pantalla
        setState(() {
          _pokemonName = name.toString().toUpperCase(); // "ditto" -> "DITTO"
          _pokemonImageUrl = imageUrl;
          _isLoading = false; // Dejamos de cargar
        });
      } else {
        // Si el servidor nos dio un error (ej. 404 No Encontrado)
        setState(() {
          _pokemonName = "Error: ${response.statusCode}";
          _isLoading = false;
        });
      }
    } catch (e) {
      // Si hay un error de conexión (ej. no hay internet)
      setState(() {
        _pokemonName = "Error de conexión";
        _isLoading = false;
      });
    }
  }

  // 8. El método que construye la interfaz de usuario
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Pokedex'),
        backgroundColor: Colors.red,
      ),
      body: Center(
        // Usamos un operador ternario:
        // SI _isLoading es true...
        child: _isLoading
            ? const CircularProgressIndicator() // ...muestra el círculo de carga
            : Column(
                // ...SI NO, muestra la columna con los datos
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Solo mostramos la imagen si la URL no es nula
                  if (_pokemonImageUrl != null)
                    Image.network(
                      _pokemonImageUrl!, // El '!' es para decirle a Dart "confía, no es nulo"
                      height: 250,
                      width: 250,
                      fit: BoxFit.cover,
                    ),
                  const SizedBox(height: 20), // Un espacio
                  Text(
                    _pokemonName, // El nombre del Pokémon
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ],
              ),
      ),
    );
  }
}