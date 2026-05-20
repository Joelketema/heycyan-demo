import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heycyan_companion/features/device/providers/glasses_provider.dart';
import 'package:heycyan_companion/features/device/services/glasses_service.dart';

enum CameraCaptureStatus {
  idle,
  capturing,
  success,
  error,
}

class CameraState {
  final CameraCaptureStatus status;
  final String? capturedImage;
  final String? errorMessage;
  final List<String> galleryImages;

  const CameraState({
    this.status = CameraCaptureStatus.idle,
    this.capturedImage,
    this.errorMessage,
    this.galleryImages = const [],
  });

  bool get isCapturing => status == CameraCaptureStatus.capturing;
  bool get isSuccess => status == CameraCaptureStatus.success;
  bool get isError => status == CameraCaptureStatus.error;

  CameraState copyWith({
    CameraCaptureStatus? status,
    String? capturedImage,
    String? errorMessage,
    List<String>? galleryImages,
    bool clearImage = false,
  }) {
    return CameraState(
      status: status ?? this.status,
      capturedImage: clearImage ? null : (capturedImage ?? this.capturedImage),
      errorMessage: errorMessage,
      galleryImages: galleryImages ?? this.galleryImages,
    );
  }
}

final cameraProvider = StateNotifierProvider<CameraNotifier, CameraState>((ref) {
  final glassesService = ref.watch(glassesServiceProvider);
  return CameraNotifier(glassesService);
});

class CameraNotifier extends StateNotifier<CameraState> {
  final GlassesService _glassesService;

  CameraNotifier(this._glassesService) : super(const CameraState());

  Future<void> capturePhoto() async {
    state = state.copyWith(
      status: CameraCaptureStatus.capturing,
      errorMessage: null,
    );

    try {
      final imageUrl = await _glassesService.capturePhoto();
      
      // Update gallery list
      final newGallery = List<String>.from(state.galleryImages)..insert(0, imageUrl);

      state = state.copyWith(
        status: CameraCaptureStatus.success,
        capturedImage: imageUrl,
        galleryImages: newGallery,
      );
    } catch (e) {
      state = state.copyWith(
        status: CameraCaptureStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  void clearCapture() {
    state = state.copyWith(
      status: CameraCaptureStatus.idle,
      clearImage: true,
    );
  }

  void clearGallery() {
    state = const CameraState();
  }
}
