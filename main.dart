import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();
  String email = '';
  String password = '';
  int age = 0;

  void registerUser() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      if (age < 18) {
        showDialog(
            context: context,
            builder: (context) => AlertDialog(
                  title: Text("Edad no permitida"),
                  content: Text("Debes ser mayor de 18 años para jugar Parques."),
                  actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text("OK"))],
                ));
        return;
      }
      try {
        await _auth.createUserWithEmailAndPassword(email: email, password: password);
        Navigator.pushReplacementNamed(context, '/profile');
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Registro Parques")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: "Correo electrónico"),
                onSaved: (value) => email = value ?? '',
                validator: (value) => value!.contains('@') ? null : "Correo inválido",
              ),
              TextFormField(
                decoration: InputDecoration(labelText: "Contraseña"),
                obscureText: true,
                onSaved: (value) => password = value ?? '',
                validator: (value) => value!.length >= 6 ? null : "Mínimo 6 caracteres",
              ),
              TextFormField(
                decoration: InputDecoration(labelText: "Edad"),
                keyboardType: TextInputType.number,
                onSaved: (value) => age = int.tryParse(value ?? '') ?? 0,
                validator: (value) => int.tryParse(value ?? '') != null ? null : "Ingresa una edad válida",
              ),
              SizedBox(height: 20),
              ElevatedButton(onPressed: registerUser, child: Text("Registrarse")),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  final String email;
  final int level;
  final int balance;

  ProfileScreen({required this.email, required this.level, required this.balance});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Perfil del Jugador")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Correo: $email", style: TextStyle(fontSize: 18)),
            SizedBox(height: 10),
            Text("Nivel: $level", style: TextStyle(fontSize: 18)),
            SizedBox(height: 10),
            Text("Saldo: \$${balance.toString()}", style: TextStyle(fontSize: 18)),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/matchmaking'),
              child: Text("Buscar partida")
            ),
          ],
        ),
      ),
    );
  }
}

class MatchmakingScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Emparejamiento")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Buscando un oponente...", style: TextStyle(fontSize: 20)),
            SizedBox(height: 30),
            CircularProgressIndicator(),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancelar")
            )
          ],
        ),
      ),
    );
  }
}

ESTRUCTURA DE LA APP

import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(ParquesApp());
}

class ParquesApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Parques',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: GamePage(),
    );
  }
}

class GamePage extends StatefulWidget {
  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  static const int totalCasillas = 20; // ejemplo para tablero simple
  int currentPlayer = 0; // 0 = jugador amarillo, 1 = jugador rojo
  List<int> fichaPosJugador0 = List.filled(4, -1); // -1 = casa
  List<int> fichaPosJugador1 = List.filled(4, -1);
  int dado = 1;
  int saldo = 1000; // saldo simulado para comprar atajos
  bool esperandoMovimiento = false;

  Random random = Random();

  void lanzarDado() {
    if (esperandoMovimiento) return; // esperar que mueva ficha antes de tirar otra vez
    setState(() {
      dado = random.nextInt(6) + 1;
      esperandoMovimiento = true;
    });
  }

  void moverFicha(int fichaIndex) {
    List<int> fichaPos = currentPlayer == 0 ? fichaPosJugador0 : fichaPosJugador1;

    if (fichaPos[fichaIndex] == -1 && dado != 6) {
      // Solo puede salir de casa con dado 6
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Necesitas un 6 para sacar ficha de casa')),
      );
      return;
    }

    setState(() {
      if (fichaPos[fichaIndex] == -1 && dado == 6) {
        fichaPos[fichaIndex] = 0; // saca ficha de casa
      } else {
        fichaPos[fichaIndex] = (fichaPos[fichaIndex] + dado) % totalCasillas;
      }
      esperandoMovimiento = false;
      // Cambia turno
      currentPlayer = 1 - currentPlayer;
    });
  }

  void comprarAtajo() {
    const int costoAtajo = 200;
    if (saldo < costoAtajo) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saldo insuficiente para comprar atajo')),
      );
      return;
    }
    setState(() {
      saldo -= costoAtajo;
      dado = random.nextInt(6) + 1;
      esperandoMovimiento = true;
    });
  }

  Color colorJugador(int jugador) {
    switch (jugador) {
      case 0:
        return Colors.yellow;
      case 1:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget fichaWidget(int jugador, int fichaIndex) {
    List<int> fichaPos = jugador == 0 ? fichaPosJugador0 : fichaPosJugador1;
    int pos = fichaPos[fichaIndex];
    return GestureDetector(
      onTap: currentPlayer == jugador && esperandoMovimiento && pos != -1
          ? () => moverFicha(fichaIndex)
          : null,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: colorJugador(jugador),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black),
        ),
        child: Center(
          child: Text('${fichaIndex + 1}'),
        ),
      ),
    );
  }

  Widget casilla(int index) {
    Color? bgColor;
    if (currentPlayer == 0 && fichaPosJugador0.contains(index)) {
      bgColor = Colors.yellow.shade100;
    } else if (currentPlayer == 1 && fichaPosJugador1.contains(index)) {
      bgColor = Colors.red.shade100;
    }
    return Container(
      width: 40,
      height: 40,
      margin: EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: bgColor ?? Colors.grey.shade300,
        border: Border.all(color: Colors.black),
      ),
      child: Center(child: Text('$index')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Parques - Jugador ${currentPlayer + 1}'),
      ),
      body: Column(
        children: [
          SizedBox(height: 20),
          Text('Saldo: \$${saldo}', style: TextStyle(fontSize: 20)),
          SizedBox(height: 10),
          ElevatedButton(onPressed: lanzarDado, child: Text('Lanzar dado')),
          ElevatedButton(onPressed: comprarAtajo, child: Text('Comprar atajo - 200')),
          SizedBox(height: 20),
          Text('Dado: $dado', style: TextStyle(fontSize: 40)),
          SizedBox(height: 20),
          Wrap(
            children: List.generate(totalCasillas, (index) => casilla(index)),
          ),
          SizedBox(height: 20),
          Text('Fichas jugador 1 (amarillo)'),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (i) => fichaWidget(0, i)),
          ),
          SizedBox(height: 20),
          Text('Fichas jugador 2 (rojo)'),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (i) => fichaWidget(1, i)),
          ),
        ],
      ),
    );
  }
}

VALIDACION DE VICTORIA
// (Solo agrego las partes relevantes, el resto es igual)

class _GamePageState extends State<GamePage> {
  static const int totalCasillas = 20;
  int currentPlayer = 0;
  List<int> fichaPosJugador0 = List.filled(4, -1);
  List<int> fichaPosJugador1 = List.filled(4, -1);
  int dado = 1;
  int saldo = 1000;
  bool esperandoMovimiento = false;
  bool partidaTerminada = false;

  Random random = Random();

  void lanzarDado() {
    if (esperandoMovimiento || partidaTerminada) return;
    setState(() {
      dado = random.nextInt(6) + 1;
      esperandoMovimiento = true;
    });
  }

  bool verificarVictoria(List<int> posiciones) {
    // Victoria: todas las fichas en meta (ejemplo aquí = posición 19)
    return posiciones.every((pos) => pos == totalCasillas - 1);
  }

  void moverFicha(int fichaIndex) {
    if (partidaTerminada) return;

    List<int> fichaPos = currentPlayer == 0 ? fichaPosJugador0 : fichaPosJugador1;

    if (fichaPos[fichaIndex] == -1 && dado != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Necesitas un 6 para sacar ficha de casa')),
      );
      return;
    }

    setState(() {
      if (fichaPos[fichaIndex] == -1 && dado == 6) {
        fichaPos[fichaIndex] = 0;
      } else {
        int nuevaPos = fichaPos[fichaIndex] + dado;
        if (nuevaPos >= totalCasillas) {
          // No puede pasar de la meta, se queda en la posición
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Movimiento inválido, sobrepasa la meta')),
          );
          esperandoMovimiento = true; // aún espera movimiento válido
          return;
        } else {
          fichaPos[fichaIndex] = nuevaPos;
        }
      }

      if (verificarVictoria(fichaPos)) {
        partidaTerminada = true;
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text('¡Victoria!'),
            content: Text('El jugador ${currentPlayer + 1} ha ganado la partida.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  reiniciarPartida();
                },
                child: Text('Reiniciar'),
              ),
            ],
          ),
        );
      } else {
        esperandoMovimiento = false;
        currentPlayer = 1 - currentPlayer;
      }
    });
  }

  void reiniciarPartida() {
    setState(() {
      fichaPosJugador0 = List.filled(4, -1);
      fichaPosJugador1 = List.filled(4, -1);
      dado = 1;
      esperandoMovimiento = false;
      partidaTerminada = false;
      currentPlayer = 0;
      saldo = 1000;
    });
  }

  // ... resto del código igual
}
CODIGO CLAVE CON ANIMACION BASICA DE MOVIMIENTO

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(ParquesApp());
}

class ParquesApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Parques',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: GamePage(),
    );
  }
}

class GamePage extends StatefulWidget {
  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  static const int totalCasillas = 20;
  int currentPlayer = 0;
  List<int> fichaPosJugador0 = List.filled(4, -1);
  List<int> fichaPosJugador1 = List.filled(4, -1);
  int dado = 1;
  int saldo = 1000;
  bool esperandoMovimiento = false;
  bool partidaTerminada = false;

  Random random = Random();

  // Posiciones X,Y de cada casilla en pantalla (ejemplo simple en línea)
  List<Offset> posicionesCasillas = List.generate(
    totalCasillas,
    (i) => Offset(20.0 + i * 40, 150),
  );

  // Estado animación: ficha moviéndose
  Map<String, Offset> posicionesAnimadas = {};

  void lanzarDado() {
    if (esperandoMovimiento || partidaTerminada) return;
    setState(() {
      dado = random.nextInt(6) + 1;
      esperandoMovimiento = true;
    });
  }

  bool verificarVictoria(List<int> posiciones) {
    return posiciones.every((pos) => pos == totalCasillas - 1);
  }

  Future<void> moverFichaAnimado(int fichaIndex) async {
    if (partidaTerminada) return;

    List<int> fichaPos = currentPlayer == 0 ? fichaPosJugador0 : fichaPosJugador1;

    if (fichaPos[fichaIndex] == -1 && dado != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Necesitas un 6 para sacar ficha de casa')),
      );
      return;
    }

    int inicio = fichaPos[fichaIndex];
    int destino;

    if (inicio == -1 && dado == 6) {
      destino = 0;
    } else {
      destino = inicio + dado;
      if (destino >= totalCasillas) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Movimiento inválido, sobrepasa la meta')),
        );
        return;
      }
    }

    // Animar casilla por casilla
    for (int pos = inicio + 1; pos <= destino; pos++) {
      setState(() {
        posicionesAnimadas['${currentPlayer}_$fichaIndex'] = posicionesCasillas[pos];
      });
      await Future.delayed(Duration(milliseconds: 300));
    }

    setState(() {
      fichaPos[fichaIndex] = destino;
      posicionesAnimadas.remove('${currentPlayer}_$fichaIndex');
    });

    if (verificarVictoria(fichaPos)) {
      partidaTerminada = true;
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('¡Victoria!'),
          content: Text('El jugador ${currentPlayer + 1} ha ganado la partida.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                reiniciarPartida();
              },
              child: Text('Reiniciar'),
            ),
          ],
        ),
      );
    } else {
      esperandoMovimiento = false;
      currentPlayer = 1 - currentPlayer;
    }
  }

  void reiniciarPartida() {
    setState(() {
      fichaPosJugador0 = List.filled(4, -1);
      fichaPosJugador1 = List.filled(4, -1);
      dado = 1;
      esperandoMovimiento = false;
      partidaTerminada = false;
      currentPlayer = 0;
      saldo = 1000;
      posicionesAnimadas.clear();
    });
  }

  Color colorJugador(int jugador) {
    switch (jugador) {
      case 0:
        return Colors.yellow;
      case 1:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget fichaWidget(int jugador, int fichaIndex) {
    List<int> fichaPos = jugador == 0 ? fichaPosJugador0 : fichaPosJugador1;
    int pos = fichaPos[fichaIndex];

    String key = '${jugador}_$fichaIndex';
    Offset? posAnimada = posicionesAnimadas[key];

    Offset posicionFinal = posAnimada ??
        (pos == -1 ? Offset(20, jugador == 0 ? 250 + fichaIndex * 40 : 300 + fichaIndex * 40) : posicionesCasillas[pos]);

    return AnimatedPositioned(
      duration: Duration(milliseconds: 250),
      left: posicionFinal.dx,
      top: posicionFinal.dy,
      child: GestureDetector(
        onTap: currentPlayer == jugador && esperandoMovimiento && !partidaTerminada
            ? () => moverFichaAnimado(fichaIndex)
            : null,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: colorJugador(jugador),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black),
          ),
          child: Center(child: Text('${fichaIndex + 1}')),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Parques - Jugador ${currentPlayer + 1}'),
      ),
      body: Stack(
        children: [
          // Tablero: casillas
          Positioned(
            left: 0,
            top: 150,
            right: 0,
            height: 50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                totalCasillas,
                (index) => Container(
                  width: 40,
                  height: 40,
                  margin: EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    border: Border.all(color: Colors.black),
                  ),
                  child: Center(child: Text('$index')),
                ),
              ),
            ),
          ),
          // Fichas jugador 0
          fichaWidget(0, 0),
          fichaWidget(0, 1),
          fichaWidget(0, 2),
          fichaWidget(0, 3),

          // Fichas jugador 1
          fichaWidget(1, 0),
          fichaWidget(1, 1),
          fichaWidget(1, 2),
          fichaWidget(1, 3),

          // UI inferior
          Positioned(
            left: 20,
            right: 20,
            bottom: 50,
            child: Column(
              children: [
                Text('Saldo: \$${saldo}', style: TextStyle(fontSize: 20)),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(onPressed: lanzarDado, child: Text('Lanzar dado')),
                    ElevatedButton(onPressed: () {
                      // Aquí se puede agregar la lógica para comprar atajos
                      // En este demo solo descontamos saldo y lanzamos dado extra
                      if (saldo >= 200) {
                        setState(() {
                          saldo -= 200;
                          dado = random.nextInt(6) + 1;
                          esperandoMovimiento = true;
                        });
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saldo insuficiente para atajo')));
                      }
                    }, child: Text('Comprar atajo (200)')),
                  ],
                ),
                SizedBox(height: 10),
                Text('Dado: $dado', style: TextStyle(fontSize: 40)),
              ],
            ),
          )
        ],
      ),
    );
  }
}

INTEGRACION DE MULTIUSUARIO CON FIREBASE PARA PASTIDAS REALES EN LINEA
Estructura básica en Firestore
partidas/
   partidaID/
      jugadores/
         jugador1: { uid, nombre, saldoInicial, fichas }
         jugador2: { uid, nombre, saldoInicial, fichas }
      estado: "activo" | "finalizado"
      apuesta: 1200
      turnos: [
         { jugador: jugador1, dado: 6, nuevaPos: 5 },
         { jugador: jugador2, dado: 3, nuevaPos: 8 }
      ]
      ganador: uid_jugador1

UN EJEMPLO SIMPLIFICADO PARA CREAR/ENTRAR A UNA PARTIDA
// Crear partida
Future<String> crearPartida(String uidJugador, int apuesta) async {
  final partidaRef = FirebaseFirestore.instance.collection('partidas').doc();
  await partidaRef.set({
    'jugadores': {
      uidJugador: {'saldoInicial': apuesta, 'fichas': [0,0,0,0]}
    },
    'apuesta': apuesta,
    'estado': 'esperando',
    'turnos': [],
    'ganador': null,
  });
  return partidaRef.id;
}

// Unirse a partida
Future<void> unirsePartida(String partidaId, String uidJugador, int apuesta) async {
  final partidaRef = FirebaseFirestore.instance.collection('partidas').doc(partidaId);
  await partidaRef.update({
    'jugadores.$uidJugador': {'saldoInicial': apuesta, 'fichas': [0,0,0,0]},
    'estado': 'activo',
  });
}

// Registrar un turno
Future<void> registrarTurno(String partidaId, String uidJugador, int dado, int nuevaPos) async {
  final partidaRef = FirebaseFirestore.instance.collection('partidas').doc(partidaId);
  await partidaRef.update({
    'turnos': FieldValue.arrayUnion([
      {'jugador': uidJugador, 'dado': dado, 'nuevaPos': nuevaPos}
    ])
  });
}
