import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../db/database_helper.dart';
import '../models/carteirinha.dart';
import '../theme.dart';

class ConfigScreen extends StatefulWidget {
  const ConfigScreen({super.key});

  @override
  State<ConfigScreen> createState() => _ConfigScreenState();
}

class _ConfigScreenState extends State<ConfigScreen> {
  final _formKey = GlobalKey<FormState>();
  final _matriculaController = TextEditingController();
  final _nomeController = TextEditingController();
  final _cursoController = TextEditingController();
  final _validadeController = TextEditingController();
  final _expedicaoController = TextEditingController();
  final _identidadeController = TextEditingController();
  final _cpfController = TextEditingController();

  final _picker = ImagePicker();
  Uint8List? _foto;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _matriculaController.dispose();
    _nomeController.dispose();
    _cursoController.dispose();
    _validadeController.dispose();
    _expedicaoController.dispose();
    _identidadeController.dispose();
    _cpfController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final c = await DatabaseHelper.instance.getCarteirinha();
    if (!mounted) return;
    if (c != null) {
      _matriculaController.text = c.matricula;
      _nomeController.text = c.nome;
      _cursoController.text = c.curso;
      _validadeController.text = c.dataValidade;
      _expedicaoController.text = c.dataExpedicao;
      _identidadeController.text = c.identidade;
      _cpfController.text = c.cpf;
      _foto = c.foto;
    }
    setState(() => _loading = false);
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _foto = bytes);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível carregar a imagem: $e')),
      );
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: kBrandRed),
              title: const Text('Escolher da galeria'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera, color: kBrandRed),
              title: const Text('Tirar foto'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            if (_foto != null)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: kBrandRed),
                title: const Text('Remover foto'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _foto = null);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(1990),
      lastDate: DateTime(2100),
      helpText: 'Selecione a data',
      cancelText: 'Cancelar',
      confirmText: 'OK',
    );
    if (picked == null) return;
    final formatted =
        '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
    controller.text = formatted;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final carteirinha = Carteirinha(
      matricula: _matriculaController.text.trim(),
      nome: _nomeController.text.trim(),
      curso: _cursoController.text.trim(),
      foto: _foto,
      dataValidade: _validadeController.text.trim(),
      dataExpedicao: _expedicaoController.text.trim(),
      identidade: _identidadeController.text.trim(),
      cpf: _cpfController.text.trim(),
    );

    await DatabaseHelper.instance.saveCarteirinha(carteirinha);
    if (!mounted) return;
    setState(() => _saving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Parâmetros salvos com sucesso!'),
        backgroundColor: Color(0xFF2E7D32),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Parâmetros da Carteirinha')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: kBrandRed))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildPhotoPicker(),
                    const SizedBox(height: 24),
                    _label('Matrícula'),
                    TextFormField(
                      controller: _matriculaController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: 'Ex.: 2343202',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 16),
                    _label('Nome'),
                    TextFormField(
                      controller: _nomeController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        hintText: 'Ex.: Eduardo Guedes',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 16),
                    _label('Curso'),
                    TextFormField(
                      controller: _cursoController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        hintText: 'Ex.: Análise e Desenvolvimento de Sistemas',
                        prefixIcon: Icon(Icons.school_outlined),
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 16),
                    _label('Identidade (RG)'),
                    TextFormField(
                      controller: _identidadeController,
                      keyboardType: TextInputType.text,
                      decoration: const InputDecoration(
                        hintText: 'Ex.: 3642182',
                        prefixIcon: Icon(Icons.credit_card_outlined),
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 16),
                    _label('CPF'),
                    TextFormField(
                      controller: _cpfController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [_CpfInputFormatter()],
                      decoration: const InputDecoration(
                        hintText: 'Ex.: 163.011.777-38',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 16),
                    _label('Data de Expedição'),
                    TextFormField(
                      controller: _expedicaoController,
                      readOnly: true,
                      onTap: () => _pickDate(_expedicaoController),
                      decoration: const InputDecoration(
                        hintText: 'dd/mm/aaaa',
                        prefixIcon: Icon(Icons.event_available_outlined),
                        suffixIcon: Icon(Icons.calendar_today, size: 20),
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 16),
                    _label('Data de Validade'),
                    TextFormField(
                      controller: _validadeController,
                      readOnly: true,
                      onTap: () => _pickDate(_validadeController),
                      decoration: const InputDecoration(
                        hintText: 'dd/mm/aaaa',
                        prefixIcon: Icon(Icons.event_busy_outlined),
                        suffixIcon: Icon(Icons.calendar_today, size: 20),
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: _saving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save),
                        label: Text(_saving ? 'Salvando...' : 'SALVAR'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildPhotoPicker() {
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: _showImageSourceSheet,
            child: Container(
              width: 130,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD0D0D0), width: 1.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: (_foto != null && _foto!.isNotEmpty)
                  ? Image.memory(_foto!, fit: BoxFit.cover)
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.add_a_photo_outlined,
                            size: 40, color: kBrandRed),
                        SizedBox(height: 8),
                        Text(
                          'Adicionar foto',
                          style: TextStyle(color: kLabelGray, fontSize: 13),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _showImageSourceSheet,
            icon: const Icon(Icons.edit, size: 18, color: kBrandRed),
            label: const Text('Alterar foto',
                style: TextStyle(color: kBrandRed)),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 2),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF444444),
        ),
      ),
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Campo obrigatório';
    }
    return null;
  }
}

/// Aplica a máscara de CPF (000.000.000-00) enquanto o usuário digita.
class _CpfInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 11) digits = digits.substring(0, 11);

    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 3 || i == 6) buffer.write('.');
      if (i == 9) buffer.write('-');
      buffer.write(digits[i]);
    }

    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
