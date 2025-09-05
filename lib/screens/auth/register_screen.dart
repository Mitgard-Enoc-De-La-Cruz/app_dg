import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/validators.dart';
import '../../widgets/loading_indicator.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _emailController = TextEditingController();
  final _nombreController = TextEditingController();
  final _dniController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _cargoController = TextEditingController();

  int _nivelPermisos = 2;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text('Crear Usuario')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Información de login
              _buildSectionHeader('Información de Login'),
              TextFormField(
                controller: _usernameController,
                decoration: InputDecoration(
                  labelText: 'Usuario*',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) => Validators.validateRequired(value, 'Usuario'),
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Contraseña*',
                  prefixIcon: Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                validator: Validators.validatePassword,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                decoration: InputDecoration(
                  labelText: 'Confirmar Contraseña*',
                  prefixIcon: Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(_obscureConfirmPassword ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                  ),
                ),
                validator: (value) => Validators.validateConfirmPassword(value, _passwordController.text),
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                ),
                validator: Validators.validateEmail,
                keyboardType: TextInputType.emailAddress,
              ),

              // Información personal
              _buildSectionHeader('Información Personal'),
              TextFormField(
                controller: _nombreController,
                decoration: InputDecoration(
                  labelText: 'Nombre Completo*',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) => Validators.validateRequired(value, 'Nombre completo'),
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _dniController,
                decoration: InputDecoration(
                  labelText: 'DNI*',
                  prefixIcon: Icon(Icons.badge),
                ),
                validator: Validators.validateDNI,
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _telefonoController,
                decoration: InputDecoration(
                  labelText: 'Teléfono',
                  prefixIcon: Icon(Icons.phone),
                ),
                validator: Validators.validatePhone,
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _cargoController,
                decoration: InputDecoration(
                  labelText: 'Cargo*',
                  prefixIcon: Icon(Icons.work),
                ),
                validator: (value) => Validators.validateRequired(value, 'Cargo'),
              ),

              // Permisos
              _buildSectionHeader('Permisos del Usuario'),
              DropdownButtonFormField<int>(
                value: _nivelPermisos,
                decoration: InputDecoration(
                  labelText: 'Nivel de Permisos*',
                  prefixIcon: Icon(Icons.security),
                ),
                items: [
                  DropdownMenuItem(value: 1, child: Text('Administrador')),
                  DropdownMenuItem(value: 2, child: Text('Empleado')),
                ],
                onChanged: (value) => setState(() => _nivelPermisos = value!),
                validator: (value) => value == null ? 'Seleccione el nivel de permisos' : null,
              ),

              SizedBox(height: 32),
              if (userProvider.isLoading)
                ButtonLoadingIndicator()
              else
                ElevatedButton(
                  onPressed: _submitForm,
                  child: Text('Crear Usuario'),
                ),

              if (userProvider.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Text(
                    userProvider.error!,
                    style: TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Text(
        title,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final userData = {
        'username': _usernameController.text,
        'password': _passwordController.text,
        'email': _emailController.text,
        'nivel_permisos': _nivelPermisos,
        'nombre_completo': _nombreController.text,
        'dni': _dniController.text,
        'telefono': _telefonoController.text,
        'cargo': _cargoController.text,
      };

      final success = await Provider.of<UserProvider>(context, listen: false).createUser(userData);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Usuario creado exitosamente')),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _emailController.dispose();
    _nombreController.dispose();
    _dniController.dispose();
    _telefonoController.dispose();
    _cargoController.dispose();
    super.dispose();
  }
}