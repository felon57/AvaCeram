import 'package:flutter/material.dart';

enum SimulatorEnvironment { bathroom, backsplash }

class SimulatorSurface {
  const SimulatorSurface({
    required this.id,
    required this.label,
    required this.polygons,
    this.foregroundMasks = const [],
    this.groutWidthCm = 0.3,
  });

  final String id;
  final String label;
  final List<List<Offset>> polygons;
  final List<List<Offset>> foregroundMasks;
  final double groutWidthCm;
}

class SimulatorScene {
  const SimulatorScene({
    required this.id,
    required this.environment,
    required this.imageAsset,
    required this.aspectRatio,
    required this.referenceRoomWidthCm,
    required this.surfaces,
  });

  final String id;
  final SimulatorEnvironment environment;
  final String imageAsset;
  final double aspectRatio;
  final double referenceRoomWidthCm;
  final List<SimulatorSurface> surfaces;

  static const bathroomScenes = [
    SimulatorScene(
      id: 'bathroom-modern',
      environment: SimulatorEnvironment.bathroom,
      imageAsset:
          'assets/photos/bathroom/csm_CW553Y_TC524EU_Badambiente_44eb293808.jpg',
      aspectRatio: 1290 / 860,
      referenceRoomWidthCm: 300,
      surfaces: [
        SimulatorSurface(
          id: 'wall',
          label: 'دیوار',
          polygons: [
            [
              Offset(0.39, 0.025),
              Offset(0.995, 0.025),
              Offset(0.995, 0.795),
              Offset(0.65, 0.83),
            ],
          ],
          foregroundMasks: [
            [
              Offset(0.49, 0.105),
              Offset(0.68, 0.105),
              Offset(0.68, 0.36),
              Offset(0.49, 0.36),
            ],
            [
              Offset(0.36, 0.47),
              Offset(0.66, 0.47),
              Offset(0.66, 0.81),
              Offset(0.36, 0.81),
            ],
            [
              Offset(0.66, 0.59),
              Offset(0.89, 0.59),
              Offset(0.89, 0.91),
              Offset(0.66, 0.91),
            ],
            [
              Offset(0.66, 0.43),
              Offset(0.73, 0.43),
              Offset(0.73, 0.56),
              Offset(0.66, 0.56),
            ],
          ],
        ),
        SimulatorSurface(
          id: 'floor',
          label: 'کف',
          polygons: [
            [
              Offset(0.0, 0.81),
              Offset(1.0, 0.79),
              Offset(1.0, 1.0),
              Offset(0.0, 1.0),
            ],
          ],
          foregroundMasks: [
            [
              Offset(0.0, 0.64),
              Offset(0.17, 0.64),
              Offset(0.17, 0.86),
              Offset(0.0, 0.86),
            ],
            [
              Offset(0.65, 0.67),
              Offset(0.91, 0.67),
              Offset(0.91, 0.93),
              Offset(0.65, 0.93),
            ],
          ],
        ),
      ],
    ),
    SimulatorScene(
      id: 'bathroom-natural',
      environment: SimulatorEnvironment.bathroom,
      imageAsset:
          'assets/photos/bathroom/nap-house-for-sale-narrandera-nsw-2700-39771-69b254c02e4fe.jpeg',
      aspectRatio: 842 / 632,
      referenceRoomWidthCm: 300,
      surfaces: [
        SimulatorSurface(
          id: 'wall',
          label: 'دیوار',
          polygons: [
            [
              Offset(0.0, 0.015),
              Offset(0.47, 0.0),
              Offset(0.47, 0.77),
              Offset(0.0, 0.79),
            ],
            [
              Offset(0.46, 0.0),
              Offset(1.0, 0.0),
              Offset(1.0, 0.74),
              Offset(0.49, 0.77),
            ],
          ],
          foregroundMasks: [
            [
              Offset(0.035, 0.045),
              Offset(0.29, 0.045),
              Offset(0.29, 0.35),
              Offset(0.035, 0.35),
            ],
            [
              Offset(0.0, 0.59),
              Offset(0.25, 0.59),
              Offset(0.25, 0.94),
              Offset(0.0, 0.94),
            ],
            [
              Offset(0.32, 0.35),
              Offset(0.59, 0.35),
              Offset(0.59, 0.61),
              Offset(0.32, 0.61),
            ],
            [
              Offset(0.85, 0.015),
              Offset(1.0, 0.015),
              Offset(1.0, 0.63),
              Offset(0.85, 0.63),
            ],
          ],
        ),
        SimulatorSurface(
          id: 'floor',
          label: 'کف',
          polygons: [
            [
              Offset(0.0, 0.77),
              Offset(1.0, 0.73),
              Offset(1.0, 1.0),
              Offset(0.0, 1.0),
            ],
          ],
          foregroundMasks: [
            [
              Offset(0.0, 0.61),
              Offset(0.26, 0.61),
              Offset(0.26, 0.96),
              Offset(0.0, 0.96),
            ],
            [
              Offset(0.32, 0.57),
              Offset(0.59, 0.57),
              Offset(0.59, 0.8),
              Offset(0.32, 0.8),
            ],
          ],
        ),
      ],
    ),
  ];

  static const backsplashScenes = [
    SimulatorScene(
      id: 'kitchen-grey-square',
      environment: SimulatorEnvironment.backsplash,
      imageAsset:
          'assets/photos/kitchen/minimalist-kitchen-with-matte-grey-square-backsplash-tiles-and-white-quartz-countertop-36a068fdb1.webp',
      aspectRatio: 1,
      referenceRoomWidthCm: 340,
      surfaces: [
        SimulatorSurface(
          id: 'backsplash',
          label: 'بین کابینت',
          polygons: [
            [
              Offset(0.0, 0.245),
              Offset(1.0, 0.245),
              Offset(1.0, 0.638),
              Offset(0.0, 0.638),
            ],
          ],
          foregroundMasks: [
            [
              Offset(0.0, 0.35),
              Offset(0.19, 0.35),
              Offset(0.19, 0.64),
              Offset(0.0, 0.64),
            ],
            [
              Offset(0.42, 0.4),
              Offset(0.57, 0.4),
              Offset(0.57, 0.64),
              Offset(0.42, 0.64),
            ],
            [
              Offset(0.76, 0.49),
              Offset(0.91, 0.49),
              Offset(0.91, 0.64),
              Offset(0.76, 0.64),
            ],
          ],
        ),
      ],
    ),
    SimulatorScene(
      id: 'kitchen-white-subway',
      environment: SimulatorEnvironment.backsplash,
      imageAsset:
          'assets/photos/kitchen/Screenshot_۲۰۲۶۱۲۱۹-۱۱۲۲۲۷_ChatGPT.jpg',
      aspectRatio: 1080 / 1043,
      referenceRoomWidthCm: 340,
      surfaces: [
        SimulatorSurface(
          id: 'backsplash',
          label: 'بین کابینت',
          polygons: [
            [
              Offset(0.0, 0.39),
              Offset(1.0, 0.39),
              Offset(1.0, 0.77),
              Offset(0.0, 0.77),
            ],
          ],
          foregroundMasks: [
            [
              Offset(0.0, 0.37),
              Offset(0.22, 0.37),
              Offset(0.22, 0.52),
              Offset(0.0, 0.52),
            ],
            [
              Offset(0.41, 0.48),
              Offset(0.55, 0.48),
              Offset(0.55, 0.76),
              Offset(0.41, 0.76),
            ],
            [
              Offset(0.68, 0.56),
              Offset(0.86, 0.56),
              Offset(0.86, 0.76),
              Offset(0.68, 0.76),
            ],
            [
              Offset(0.94, 0.55),
              Offset(1.0, 0.55),
              Offset(1.0, 0.76),
              Offset(0.94, 0.76),
            ],
          ],
        ),
      ],
    ),
    SimulatorScene(
      id: 'kitchen-sandstone',
      environment: SimulatorEnvironment.backsplash,
      imageAsset:
          'assets/photos/kitchen/Screenshot_۲۰۲۶۱۲۱۹-۱۱۲۲۳۵_ChatGPT.jpg',
      aspectRatio: 1080 / 1594,
      referenceRoomWidthCm: 340,
      surfaces: [
        SimulatorSurface(
          id: 'backsplash',
          label: 'بین کابینت',
          polygons: [
            [
              Offset(0.0, 0.035),
              Offset(1.0, 0.035),
              Offset(1.0, 0.675),
              Offset(0.0, 0.675),
            ],
          ],
          foregroundMasks: [
            [
              Offset(0.0, 0.42),
              Offset(0.22, 0.42),
              Offset(0.22, 0.68),
              Offset(0.0, 0.68),
            ],
            [
              Offset(0.47, 0.46),
              Offset(0.59, 0.46),
              Offset(0.59, 0.68),
              Offset(0.47, 0.68),
            ],
            [
              Offset(0.72, 0.53),
              Offset(1.0, 0.53),
              Offset(1.0, 0.68),
              Offset(0.72, 0.68),
            ],
          ],
        ),
      ],
    ),
    SimulatorScene(
      id: 'kitchen-ribbed',
      environment: SimulatorEnvironment.backsplash,
      imageAsset:
          'assets/photos/kitchen/Screenshot_۲۰۲۶۱۲۱۹-۱۱۲۲۴۴_ChatGPT.jpg',
      aspectRatio: 1080 / 1066,
      referenceRoomWidthCm: 340,
      surfaces: [
        SimulatorSurface(
          id: 'backsplash',
          label: 'بین کابینت',
          polygons: [
            [
              Offset(0.0, 0.375),
              Offset(1.0, 0.375),
              Offset(1.0, 0.68),
              Offset(0.0, 0.68),
            ],
          ],
          foregroundMasks: [
            [
              Offset(0.33, 0.5),
              Offset(0.45, 0.5),
              Offset(0.45, 0.68),
              Offset(0.33, 0.68),
            ],
          ],
        ),
      ],
    ),
  ];

  static List<SimulatorScene> forEnvironment(SimulatorEnvironment environment) {
    return switch (environment) {
      SimulatorEnvironment.bathroom => bathroomScenes,
      SimulatorEnvironment.backsplash => backsplashScenes,
    };
  }
}
