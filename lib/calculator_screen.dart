import 'package:bmi_calculator/widget/app_input_field.dart';
import 'package:flutter/material.dart';

enum HeightType { cm,inch, feetInch }
enum WeightType { kg, lb }

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  HeightType heightType = HeightType.cm;
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _cmHeightController = TextEditingController();
  final TextEditingController _feetHeightController = TextEditingController();
  final TextEditingController _inchHeightController = TextEditingController();

  String _bmiResult = "";

  String? category;

  // condition weight (kg)/ (m*m)
  // 1m = 100cm
  // 1 inch = 0.0254
  double? cmToM() {
    final cm = double.tryParse(_cmHeightController.text.trim());

    if (cm == null || cm < 0) return null;
    return cm / 100;
  }

  double? feetInchToM() {
    final feet = double.tryParse(_feetHeightController.text.trim());
    final inch = double.tryParse(_inchHeightController.text.trim());

    if (feet == null || feet < 0 || inch == null || inch < 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Invalid data')));
      return null;
    }
    ;
    final totalInch = (feet * 12) + inch;
    if (totalInch <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Invalid data')));
      return null;
    }
    return totalInch * 0.0254;
  }

  void _calculate(){
    final weight = double.tryParse(_weightController.text.trim());
    if(weight == null || weight < 0){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Invalid data")));
      return null;
    }

    final m = heightType == HeightType.cm? cmToM() : feetInchToM();
    if(m==null){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Invalid data')));
      return ;
    }
    final bmi = weight / (m*m);
    final cat = categoryResult(bmi);

    setState(() {
      _bmiResult = bmi.toStringAsFixed(2);
      category = cat;
    });

  }
  String categoryResult(double bmi){
    if (bmi < 18.5) return "Underweight";
    if (bmi < 25) return "Normal";
    if (bmi < 30) return "Overweight";
    return "Obese";
  }
  Color categoryColor(double bmi){
    if (bmi < 18.5) return Colors.blue;
    if (bmi < 25) return Colors.green;
    if (bmi < 30) return Colors.orange;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('BMI Calculator',style: TextStyle(color: Colors.green),),),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16),
        children: [
          Text('Weight Unit'),
          SizedBox(height: 12),
          AppInputField(
            labelText: 'Enter Wight (in kg)',
            controller: _weightController,
            textInputType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          Text('Select Height Type'),
          SegmentedButton<HeightType>(
            segments: [
              ButtonSegment<HeightType>(
                label: Text('CM'),
                value: HeightType.cm,
              ),
              // ButtonSegment<HeightType>(
              //   label: Text('Inch'),
              //   value: HeightType.inch,
              // ),
              ButtonSegment<HeightType>(
                label: Text('Feet Inch'),
                value: HeightType.feetInch,
              ),
            ],
            selected: {heightType!},
            onSelectionChanged: (value) {
              setState(() {
                heightType = value.first;
              });
            },
          ),
          SizedBox(height: 12),
          Text("Height Unit"),
          SizedBox(height: 12),
          if (heightType == HeightType.cm) ...[
            AppInputField(
              labelText: 'Enter Height (in cm)',
              controller: _cmHeightController,
              textInputType: TextInputType.number,

            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: AppInputField(
                    labelText: 'Height (Feet)',
                    controller: _feetHeightController,
                    textInputType: TextInputType.number,
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: AppInputField(
                    labelText: 'Height (Inch)',
                    controller: _inchHeightController,
                    textInputType: TextInputType.number,
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: 16),
          ElevatedButton(
              onPressed: _calculate,
              child: Text('Calculate BMI')),
          SizedBox(height: 16),
          Text('BMI Result: $_bmiResult'),
          SizedBox(height: 16),
          if (category != null)
            Text('BMI Result: $category')
        ],
      ),
    );
  }
}
