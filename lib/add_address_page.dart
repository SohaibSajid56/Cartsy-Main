import 'package:flutter/material.dart';
import 'services/user_address_service.dart';

class AddAddressPage extends StatefulWidget {
  const AddAddressPage({super.key});

  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  final _formKey = GlobalKey<FormState>();
  final _service = UserAddressService();

  final _fullName = TextEditingController();
  final _phone = TextEditingController();
  final _street = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _zip = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Shipping Address"),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _input(_fullName, "Full Name"),
              _input(_phone, "Phone Number", keyboard: TextInputType.phone),
              _input(_street, "Street Address"),
              _input(_city, "City"),
              _input(_state, "State"),
              _input(_zip, "Postal Code", keyboard: TextInputType.number),

              const SizedBox(height: 20),

              // SAVE ADDRESS BUTTON
              ElevatedButton(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;

                  await _service.addAddress({
                    "fullName": _fullName.text.trim(),
                    "phone": _phone.text.trim(),
                    "street": _street.text.trim(),
                    "city": _city.text.trim(),
                    "state": _state.text.trim(),
                    "zip": _zip.text.trim(),
                    "createdAt": DateTime.now().toIso8601String(),
                  });

                  if (!mounted) return;
                  Navigator.pop(context, true);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  minimumSize: const Size.fromHeight(50),
                ),
                child: const Text(
                  "Save Address",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _input(TextEditingController controller, String label,
      {TextInputType keyboard = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: (value) =>
        value == null || value.isEmpty ? "Required field" : null,
      ),
    );
  }
}
