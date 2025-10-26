import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart'; 

void main() {
  runApp(const GradeCalculatorApp());
}

class GradeCalculatorApp extends StatelessWidget {
  const GradeCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora de Notas',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12.0)),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
          ),
        ),
      ),
      home: const GradeCalculatorHome(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class GradeCalculatorHome extends StatefulWidget {
  const GradeCalculatorHome({super.key});

  @override
  State<GradeCalculatorHome> createState() => _GradeCalculatorHomeState();
}

class _GradeCalculatorHomeState extends State<GradeCalculatorHome> {
  
  final _formKey = GlobalKey<FormState>();

  // Lista de estudiantes
  final List<String> _studentNames = [
    'Alvaro Galeas',
    'Sebastian Arevalo',
    'Kenneth Sandoval',
    'Javier López',
    'Sofía Pérez',
  ];
  String? _selectedStudent;

  
  final _seg1Controller = TextEditingController();
  final _ex1Controller = TextEditingController();
  final _seg2Controller = TextEditingController();
  final _ex2Controller = TextEditingController();

  
  DateTime? _selectedDate;

  
  @override
  void dispose() {
    _seg1Controller.dispose();
    _ex1Controller.dispose();
    _seg2Controller.dispose();
    _ex2Controller.dispose();
    super.dispose();
  }

  /// Función para mostrar el DatePicker
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  /// Función de validación para las notas (0-10)
  String? _validateGrade(String? value) {
    if (value == null || value.isEmpty) {
      return 'Campo requerido';
    }
    // Reemplaza la coma por el punto para la validación
    final String parsableValue = value.replaceAll(',', '.');
    final double? grade = double.tryParse(parsableValue);

    if (grade == null) {
      return 'Ingrese un valor numérico';
    }
    if (grade < 0 || grade > 10) {
      return 'La nota debe estar entre 0 y 10';
    }
    return null;
  }

  /// Función para calcular y mostrar los resultados
  void _calculateAndShowResults() {
    // Primero, validar que se haya seleccionado una fecha
    if (_selectedDate == null) {
      _showErrorDialog('Por favor, seleccione una fecha.');
      return;
    }

    // validar el formulario
    if (_formKey.currentState!.validate()) {
      // Si todo es válido, hace el cálculo
      try {
        // Reemplaza comas por puntos antes
        final double ns1 =
            double.parse(_seg1Controller.text.replaceAll(',', '.'));
        final double e1 = double.parse(_ex1Controller.text.replaceAll(',', '.'));
        final double ns2 =
            double.parse(_seg2Controller.text.replaceAll(',', '.'));
        final double e2 = double.parse(_ex2Controller.text.replaceAll(',', '.'));

        // Calcular parciales
        final double notaParcial1 = (ns1 * 0.3) + (e1 * 0.2);
        final double notaParcial2 = (ns2 * 0.3) + (e2 * 0.2);

        // Calcular nota final
        final double notaFinal = notaParcial1 + notaParcial2;

        // Determinar estado
        String estado;
        if (notaFinal >= 7) {
          estado = 'Aprobado';
        } else if (notaFinal >= 5) {
          // El rango 5 a 6.9 (ya que 7 es Aprobado)
          estado = 'Complementario';
        } else {
          estado = 'Reprobado';
        }

        // Formatear la fecha
        final String formattedDate =
            DateFormat('dd/MM/yyyy').format(_selectedDate!);

        // mensaje de resultado
        final String resultMessage = '''
Estudiante: $_selectedStudent
Fecha: $formattedDate
----------------------------------
Seguimiento 1 (30%): $ns1
Examen 1 (20%): $e1
Nota Parcial 1: ${notaParcial1.toStringAsFixed(2)}
----------------------------------
Seguimiento 2 (30%): $ns2
Examen 2 (20%): $e2
Nota Parcial 2: ${notaParcial2.toStringAsFixed(2)}
----------------------------------
Nota Final: ${notaFinal.toStringAsFixed(2)}
Estado: $estado
''';

        // Mostrar el AlertDialog
        _showResultDialog(resultMessage);
      } catch (e) {
        _showErrorDialog('Error al procesar los datos. Revise las notas.');
      }
    }
  }

  /// Muestra un AlertDialog con los resultados
  Future<void> _showResultDialog(String message) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, 
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Resultados de Calificación'),
          content: SingleChildScrollView(
            child: Text(
              message,
              style: const TextStyle(height: 1.5),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Aceptar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
        );
      },
    );
  }

  /// Muestra un AlertDialog de error
  Future<void> _showErrorDialog(String message) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Error de Validación'),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: const Text('Aceptar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo[50], 
      appBar: AppBar(
        title: const Text('Sistema de Calificaciones'),
        backgroundColor: Colors.indigo[800],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // --- Selector de Estudiante ---
                DropdownButtonFormField<String>(
                  initialValue: _selectedStudent,
                  decoration: const InputDecoration(
                    labelText: 'Estudiante',
                    prefixIcon: Icon(Icons.person),
                  ),
                  items: _studentNames.map((String student) {
                    return DropdownMenuItem<String>(
                      value: student,
                      child: Text(student),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      _selectedStudent = newValue;
                    });
                  },
                  validator: (value) =>
                      value == null ? 'Seleccione un estudiante' : null,
                ),
                const SizedBox(height: 20),

                // --- Selector de Fecha ---
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[400]!),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.calendar_today,
                              color: Colors.indigo[700]),
                          const SizedBox(width: 10),
                          Text(
                            _selectedDate == null
                                ? 'Seleccionar Fecha'
                                : 'Fecha: ${DateFormat('dd/MM/yyyy').format(_selectedDate!)}',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: Icon(Icons.edit_calendar,
                            color: Colors.indigo[700]),
                        onPressed: () => _selectDate(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Divider(height: 20),

                // --- Notas Parcial 1 ---
                Text('Parcial 1',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                _buildGradeTextField(
                  controller: _seg1Controller,
                  label: 'Nota Seguimiento 1 (Sobre 10)',
                  icon: Icons.edit_note,
                ),
                const SizedBox(height: 15),
                _buildGradeTextField(
                  controller: _ex1Controller,
                  label: 'Examen 1 (Sobre 10)',
                  icon: Icons.assignment,
                ),
                const SizedBox(height: 20),
                const Divider(height: 20),

                // --- Notas Parcial 2 ---
                Text('Parcial 2',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                _buildGradeTextField(
                  controller: _seg2Controller,
                  label: 'Nota Seguimiento 2 (Sobre 10)',
                  icon: Icons.edit_note,
                ),
                const SizedBox(height: 15),
                _buildGradeTextField(
                  controller: _ex2Controller,
                  label: 'Examen 2 (Sobre 10)',
                  icon: Icons.assignment,
                ),
                const SizedBox(height: 30),

                // --- Botón de Cálculo ---
                ElevatedButton(
                  onPressed: _calculateAndShowResults,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo[800],
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  child: const Text('Calcular Nota Final'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Widget helper para crear los campos de texto de notas
  Widget _buildGradeTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
      // Permite números y un punto o coma decimal
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        // Acepta números, un punto, o una coma.
        FilteringTextInputFormatter.allow(RegExp(r'^\d*[\.,]?\d*$')),
      ],
      validator: _validateGrade,
    );
  }
}

