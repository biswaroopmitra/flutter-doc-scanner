import 'package:camera/camera.dart';
import 'package:doc_scanner/config-constants/app-bar-constants.dart';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  List<CameraDescription> cameras = [];
  CameraController? cameraController;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (cameraController == null ||
        cameraController?.value.isInitialized == false) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      cameraController?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _showCameraController();
    }
  }

  @override
  void initState() {
    super.initState();
    _showCameraController();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: _buildUI());
  }

  Widget _buildUI() {
    if (cameraController == null ||
        cameraController?.value.isInitialized == false) {
      return const Center(child: CircularProgressIndicator());
    }

    return SafeArea(
      child: SizedBox.expand(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height * HEIGHT_PCT,
              width: MediaQuery.sizeOf(context).width * WIDTH_PCT,
              child: CameraPreview(cameraController!),
            ),
            IconButton(
              onPressed: () async {
                XFile image = await cameraController!.takePicture();
                Gal.putImage(image.path);
              },
              icon: const Icon(Icons.camera),
              iconSize: 100,
              color: Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCameraController() async {
    List<CameraDescription> _cameras = await availableCameras();
    if (_cameras.isNotEmpty) {
      setState(() {
        cameras = _cameras;
        cameraController = CameraController(
          _cameras.first,
          ResolutionPreset.high,
        );
      });

      cameraController
          ?.initialize()
          .then((_) {
            if (!mounted) {
              return;
            }
            setState(() {});
          })
          .catchError((Object error) {
            print('Error initializing camera: $error');
          });
    }
  }
}
