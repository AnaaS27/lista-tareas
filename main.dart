import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

void main() {
  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mensajes Emergentes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const TodoHomePage(),
    );
  }
}

class TodoHomePage extends StatefulWidget {
  const TodoHomePage({super.key});

  @override
  _TodoHomePageState createState() => _TodoHomePageState();
}

class _TodoHomePageState extends State<TodoHomePage> {
  final List<String> _tasks = [];
  final List<bool> _completed = [];
  final TextEditingController _taskController = TextEditingController();

  // ✅ SnackBar con texto en cursiva
  void _showSnackBar(String message, {String? actionLabel, VoidCallback? action}) {
    final snackBar = SnackBar(
      content: Text(
        message,
        style: const TextStyle(fontStyle: FontStyle.italic),
      ),
      action: actionLabel != null
          ? SnackBarAction(
              label: actionLabel,
              textColor: Colors.orange,
              onPressed: action!,
            )
          : null,
      duration: const Duration(seconds: 3),
      backgroundColor: Colors.blueGrey,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  // ✅ Toast con emoji
  void _showToast(String message, {String emoji = ""}) {
    Fluttertoast.showToast(
      msg: "$emoji $message", // 👈 mensaje acompañado de emoji
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.TOP,
      backgroundColor: Colors.black87,
      textColor: Colors.white,
      fontSize: 16.0,
      timeInSecForIosWeb: 2,
    );
  }

  // Eliminar tarea
  void _showDeleteDialog(int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning, color: Colors.red),
              SizedBox(width: 8),
              Text('Eliminar Tarea'),
            ],
          ),
          content: Text('¿Estás seguro de eliminar la tarea "${_tasks[index]}"?'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Eliminar'),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () {
                setState(() {
                  String removedTask = _tasks.removeAt(index);
                  _completed.removeAt(index);
                  _showSnackBar('Tarea "$removedTask" eliminada',
                      actionLabel: 'Deshacer', action: () {
                    setState(() {
                      _tasks.insert(index, removedTask);
                      _completed.insert(index, false);
                    });
                  });
                });
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // Dialog de edición movible con fondo personalizado
  void _showMovableEditDialog(int index) {
    _taskController.text = _tasks[index];
    Offset position = const Offset(100, 150);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Stack(
              children: [
                Positioned(
                  left: position.dx,
                  top: position.dy,
                  child: GestureDetector(
                    onPanUpdate: (details) {
                      setStateDialog(() {
                        position += details.delta;
                      });
                    },
                    child: Material(
                      elevation: 8,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 320,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 207, 149, 241),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Editar Tarea',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _taskController,
                              decoration: const InputDecoration(
                                labelText: 'Nombre de la tarea',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () => _taskController.clear(),
                                  child: const Text('Limpiar'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Cancelar'),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    if (_taskController.text.isNotEmpty) {
                                      setState(() {
                                        _tasks[index] = _taskController.text;
                                      });
                                      _showSnackBar('Tarea actualizada correctamente');
                                      Navigator.pop(context);
                                      _taskController.clear();
                                      _showToast("Tarea actualizada", emoji: "✏️");
                                    } else {
                                      _showToast('Por favor, ingresa un nombre de tarea',
                                          emoji: "⚠️");
                                    }
                                  },
                                  child: const Text('Guardar'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Agregar tarea
  void _addTask() {
    if (_taskController.text.isNotEmpty) {
      setState(() {
        _tasks.add(_taskController.text);
        _completed.add(false);
        _showSnackBar('Tarea "${_taskController.text}" agregada');
        _showToast("Tarea agregada", emoji: "✅");
        _taskController.clear();
      });
    } else {
      _showToast('Por favor, ingresa un nombre de tarea', emoji: "⚠️");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Lista de Tareas (${_tasks.length})'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taskController,
                    decoration: const InputDecoration(
                      labelText: 'Nueva tarea',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addTask,
                  child: const Text('Agregar'),
                ),
              ],
            ),
          ),
          Expanded(
            child: _tasks.isEmpty
                ? const Center(child: Text('No hay tareas, ¡agrega una!'))
                : ListView.builder(
                    itemCount: _tasks.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        leading: Checkbox(
                          value: _completed[index],
                          onChanged: (bool? value) {
                            setState(() {
                              _completed[index] = value ?? false;
                            });
                            if (_completed[index]) {
                              _showSnackBar('¡Tarea "${_tasks[index]}" completada!');
                              _showToast("¡Tarea completada!", emoji: "🎉");
                            }
                          },
                        ),
                        title: Text(
                          _tasks[index],
                          style: TextStyle(
                            decoration: _completed[index]
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            color: _completed[index] ? Colors.grey : Colors.black,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showMovableEditDialog(index),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _showDeleteDialog(index),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }
}
