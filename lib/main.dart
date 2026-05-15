import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:math';
import 'package:path_provider/path_provider.dart';


void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Калькулятор кредита та депозиту',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  @override
  _CalculatorPageState createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {

  final amountController = TextEditingController();
  final rateController = TextEditingController();
  final monthsController = TextEditingController();

  String type = "Кредит";
  String result = "";

  void calculate() {

    try {

      double amount = double.parse(amountController.text);
      double rate = double.parse(rateController.text) / 100;
      int months = int.parse(monthsController.text);

      double monthlyRate = rate / 12;

      if (type == "Кредит") {
        // Standard method: equal principal part, interest on remaining balance
        double principalPart = amount / months;
        double remaining = amount;
        double total = 0;
        double firstPayment = 0;
        double lastPayment = 0;

        for (int i = 0; i < months; i++) {
          double interest = remaining * monthlyRate;
          double payment = principalPart + interest;
          if (i == 0) {
            firstPayment = payment;
          }
          lastPayment = payment;
          total += payment;
          remaining -= principalPart;
        }

        result =
        "Перший місячний платіж: ${firstPayment.toStringAsFixed(2)} грн\n"
        "Останній місячний платіж: ${lastPayment.toStringAsFixed(2)} грн\n"
        "Загальна сума до сплати: ${total.toStringAsFixed(2)} грн";
      } else {
        // Simple interest without capitalization, plus tax on interest
        double totalInterest = amount * rate * months / 12;
        double taxRate = 0.23;
        double tax = totalInterest * taxRate;
        double netIncome = totalInterest - tax;
        double total = amount + netIncome;

        result =
        "Сума депозиту через $months міс.: ${total.toStringAsFixed(2)} грн\n"
        "Дохід вкладника: ${netIncome.toStringAsFixed(2)} грн\n"
        "Сплачені податки: ${tax.toStringAsFixed(2)} грн";
      }

      setState(() {});

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Перевірте введені дані")),
      );
    }
  }

  Future<void> saveResult() async {
    if (result.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Спочатку виконайте обрахунок")),
      );
      return;
    }

    try {
      final file = await _resultFile();

      // Додаємо новий результат до кінця файлу
      await file.writeAsString(
        result + "\n-------------------------\n",
        mode: FileMode.append,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Результат збережено. Можна відкрити в програмі")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Помилка збереження файлу")),
      );
    }
  }

  Future<File> _resultFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File("${directory.path}/result.txt");
  }

  Future<void> openSavedResults() async {
    try {
      final file = await _resultFile();
      if (!await file.exists()) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Файл ще не створено")),
        );
        return;
      }

      final content = await file.readAsString();
      if (content.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Файл порожній")),
        );
        return;
      }

      if (!mounted) {
        return;
      }

      await showDialog<void>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text("Збережені результати"),
            content: SingleChildScrollView(
              child: SelectableText(content),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text("Закрити"),
              ),
            ],
          );
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Не вдалося відкрити файл")),
      );
    }
  }

  Widget inputField(String label, TextEditingController controller) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text("Калькулятор кредита та депозиту"),
      ),

      body: Padding(
        padding: EdgeInsets.all(20),

        child: ListView(

          children: [

            inputField("Сума (грн)", amountController),
            inputField("Процентна ставка (%)", rateController),
            inputField("Кількість місяців", monthsController),

            SizedBox(height: 10),

            DropdownButtonFormField<String>(
              value: type,
              items: ["Кредит", "Депозит"]
                  .map((t) => DropdownMenuItem(
                value: t,
                child: Text(t),
              ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  type = value!;
                });
              },
              decoration: InputDecoration(
                labelText: "Тип",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: calculate,
              child: Text("Обрахувати"),
            ),

            SizedBox(height: 10),

            ElevatedButton(
              onPressed: saveResult,
              child: Text("Зберегти результат"),
            ),

            SizedBox(height: 10),

            ElevatedButton(
              onPressed: openSavedResults,
              child: Text("Відкрити файл"),
            ),

            SizedBox(height: 20),

            Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                result,
                style: TextStyle(fontSize: 16),
              ),
            )

          ],
        ),
      ),
    );
  }
  }