import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tracking_progress/domain/usecase/add_workout.dart';
import 'bloc/add_workout_bloc.dart';
import 'bloc/add_workout_event.dart';
import 'bloc/add_workout_state.dart';

class AddNewWorkout extends StatelessWidget {
  const AddNewWorkout({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddWorkoutBloc(addWorkout: GetIt.I<AddWorkoutUseCase>()),
      child: const _AddNewWorkoutView(),
    );
  }
}

class _AddNewWorkoutView extends StatefulWidget {
  const _AddNewWorkoutView();

  @override
  State<_AddNewWorkoutView> createState() => _AddNewWorkoutViewState();
}

class _AddNewWorkoutViewState extends State<_AddNewWorkoutView> {
  final _formKey = GlobalKey<FormState>();
  final _typeController = TextEditingController();
  final _startWeightController = TextEditingController();
  final _endWeightController = TextEditingController();
  final _notesController = TextEditingController();
  final _imagePicker = ImagePicker();
  
  DateTime _selectedDate = DateTime.now();
  String? _beforePhotoPath;
  String? _afterPhotoPath;

  @override
  void dispose() {
    _typeController.dispose();
    _startWeightController.dispose();
    _endWeightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<String?> _pickAndSaveImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Камера'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Галерея'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return null;

    final picked = await _imagePicker.pickImage(source: source, imageQuality: 80);
    if (picked == null) return null;

    // Сохраняем в app directory
    final appDir = await getApplicationDocumentsDirectory();
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final savedPath = '${appDir.path}/$fileName';
    await File(picked.path).copy(savedPath);

    return savedPath;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AddWorkoutBloc, AddWorkoutState>(
      listener: (context, state) {
        if (state.status == AddWorkoutStatus.success) {
          Navigator.pop(context, true);
        } else if (state.status == AddWorkoutStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage ?? 'Ошибка')),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Новая тренировка')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildDatePicker(),
              const SizedBox(height: 16),
              TextFormField(
                controller: _typeController,
                decoration: const InputDecoration(labelText: 'Тип тренировки'),
                validator: (v) => v?.isEmpty == true ? 'Обязательное поле' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _startWeightController,
                decoration: const InputDecoration(labelText: 'Начальный вес'),
                keyboardType: TextInputType.number,
                validator: (v) => v?.isEmpty == true ? 'Обязательное поле' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _endWeightController,
                decoration: const InputDecoration(labelText: 'Конечный вес'),
                keyboardType: TextInputType.number,
                validator: (v) => v?.isEmpty == true ? 'Обязательное поле' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'Заметки'),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              _buildPhotoSection(),
              const SizedBox(height: 24),
              BlocBuilder<AddWorkoutBloc, AddWorkoutState>(
                builder: (context, state) {
                  return ElevatedButton(
                    onPressed: state.status == AddWorkoutStatus.loading ? null : _submit,
                    child: state.status == AddWorkoutStatus.loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Сохранить'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDatePicker() {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Дата'),
      subtitle: Text('${_selectedDate.day}.${_selectedDate.month}.${_selectedDate.year}'),
      trailing: const Icon(Icons.calendar_today),
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
        );
        if (date != null) setState(() => _selectedDate = date);
      },
    );
  }

  Widget _buildPhotoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Фото', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildPhotoCard('До', _beforePhotoPath, (path) {
              setState(() => _beforePhotoPath = path);
            })),
            const SizedBox(width: 16),
            Expanded(child: _buildPhotoCard('После', _afterPhotoPath, (path) {
              setState(() => _afterPhotoPath = path);
            })),
          ],
        ),
      ],
    );
  }

  Widget _buildPhotoCard(String label, String? photoPath, ValueChanged<String?> onChanged) {
    return GestureDetector(
      onTap: () async {
        final path = await _pickAndSaveImage();
        if (path != null) onChanged(path);
      },
      onLongPress: photoPath != null ? () => onChanged(null) : null,
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
            image: photoPath != null
                ? DecorationImage(
                    image: FileImage(File(photoPath)),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: photoPath == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo, size: 32, color: Theme.of(context).colorScheme.outline),
                    const SizedBox(height: 8),
                    Text(label, style: TextStyle(color: Theme.of(context).colorScheme.outline)),
                  ],
                )
              : null,
        ),
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) return;

    context.read<AddWorkoutBloc>().add(AddWorkoutSubmitted(
      date: _selectedDate,
      typeTraining: _typeController.text,
      startWeight: double.tryParse(_startWeightController.text) ?? 0,
      endWeight: double.tryParse(_endWeightController.text) ?? 0,
      notes: _notesController.text,
      beforePhotoPath: _beforePhotoPath,
      afterPhotoPath: _afterPhotoPath,
    ));
  }
}
