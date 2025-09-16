import 'package:flutter/material.dart';
import 'package:expressions/expressions.dart';

void main() => runApp(CopilotCalculator());

class CopilotCalculator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto',
      ),
      home: CalculatorScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _expression = '';
  String _display = '';
  String _result = '';
  bool _error = false;

  final List<String> _buttons = [
    '7', '8', '9', '/',
    '4', '5', '6', '*',
    '1', '2', '3', '-',
    'C', '0', '=', '+',
    'x²', // <-- Add square button
  ];

  void _onButtonPressed(String value) {
    setState(() {
      if (value == 'C') {
        _expression = '';
        _result = '';
        _display = '';
        _error = false;
      } else if (value == '=') {
        try {
          final exp = Expression.parse(_expression.replaceAll('×', '*').replaceAll('÷', '/'));
          final evaluator = const ExpressionEvaluator();
          final evalResult = evaluator.eval(exp, {});
          _result = evalResult.toString();
          _display = '$_expression = $_result';
          _expression = _result; // allow chaining calculations
          _error = false;
        } catch (e) {
          _result = '';
          _display = 'Error';
          _error = true;
        }
      } else if (value == 'x²') {
        try {
          if (_expression.isNotEmpty) {
            final exp = Expression.parse(_expression.replaceAll('×', '*').replaceAll('÷', '/'));
            final evaluator = const ExpressionEvaluator();
            final evalResult = evaluator.eval(exp, {});
            final squared = (num.parse(evalResult.toString()) * num.parse(evalResult.toString()));
            _result = squared.toString();
            _display = '($_expression)² = $_result';
            _expression = _result;
            _error = false;
          }
        } catch (e) {
          _result = '';
          _display = 'Error';
          _error = true;
        }
      } else {
        if (_error) {
          _expression = '';
          _error = false;
        }
        _expression += value;
        _display = _expression;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculator'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              color: Colors.black87,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _display,
                    style: TextStyle(
                      fontSize: 28,
                      color: _error ? const Color.fromARGB(255, 255, 169, 82) : Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 260, // restrict grid width
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1,
                ),
                itemCount: _buttons.length,
                itemBuilder: (context, index) {
                  return SizedBox(
                    width: 56,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _buttons[index] == 'C'
                            ? Colors.redAccent
                            : '/*-+='.contains(_buttons[index])
                                ? Colors.blueAccent
                                : Colors.grey[800],
                        foregroundColor: Colors.white,
                        textStyle: const TextStyle(fontSize: 22),
                        shape: const CircleBorder(),
                        padding: EdgeInsets.zero,
                        elevation: 2,
                      ),
                      onPressed: () => _onButtonPressed(_buttons[index]),
                      child: Center(child: Text(_buttons[index])),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
