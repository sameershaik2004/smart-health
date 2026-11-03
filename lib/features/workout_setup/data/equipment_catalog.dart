import 'package:flutter/material.dart';

/// A visible catalogue entry. Reuse its [id] wherever the same equipment is
/// useful so a single selection stays selected across every muscle group.
class EquipmentItem {
  const EquipmentItem({
    required this.id,
    required this.name,
    this.imagePath,
    this.icon = Icons.fitness_center_rounded,
  });

  final String id;
  final String name;
  final String? imagePath;
  final IconData icon;
}

class EquipmentGroup {
  const EquipmentGroup({required this.title, required this.items});

  final String title;
  final List<EquipmentItem> items;
}

const _root = 'assets/images/equipment';

const gymEquipmentGroups = <EquipmentGroup>[
  EquipmentGroup(
    title: 'Chest',
    items: [
      EquipmentItem(
        id: 'chest_press_selectorized',
        name: 'Seated chest press',
        imagePath: '$_root/chest/machine_chest_press_selectorized.webp',
      ),
      EquipmentItem(
        id: 'chest_press_incline_selectorized',
        name: 'Incline chest press',
        imagePath: '$_root/chest/machine_chest_press_incline_selectorized.webp',
      ),
      EquipmentItem(
        id: 'chest_press_decline_selectorized',
        name: 'Decline chest press',
        imagePath: '$_root/chest/machine_chest_press_decline_selectorized.webp',
      ),
      EquipmentItem(
        id: 'chest_press_plate_loaded_flat',
        name: 'Plate-loaded chest press',
        imagePath: '$_root/chest/machine_chest_press_plate_loaded_flat.webp',
      ),
      EquipmentItem(
        id: 'chest_press_plate_loaded_incline',
        name: 'Plate-loaded incline press',
        imagePath: '$_root/chest/machine_chest_press_plate_loaded_incline.webp',
      ),
      EquipmentItem(
        id: 'pec_deck',
        name: 'Pec deck / chest fly',
        imagePath: '$_root/chest/machine_pec_deck_chest_fly.webp',
      ),
      EquipmentItem(
        id: 'cable_functional_trainer',
        name: 'Cable crossover / functional trainer',
        imagePath: '$_root/shared/cable_functional_trainer.webp',
      ),
      EquipmentItem(
        id: 'dumbbells',
        name: 'Dumbbells',
        imagePath: '$_root/shared/dumbbells.webp',
      ),
      EquipmentItem(
        id: 'barbell_weight_plates',
        name: 'Barbell and plates',
        imagePath: '$_root/shared/barbell_weight_plates.webp',
      ),
      EquipmentItem(
        id: 'flat_bench',
        name: 'Flat bench',
        imagePath: '$_root/shared/flat_bench.webp',
      ),
    ],
  ),
  EquipmentGroup(
    title: 'Back',
    items: [
      EquipmentItem(
        id: 'assisted_pullup_dip',
        name: 'Assisted pull-up / dip',
        imagePath: '$_root/back/machine_assisted_pullup_dip.webp',
      ),
      EquipmentItem(
        id: 'back_extension',
        name: 'Back extension',
        imagePath: '$_root/back/machine_back_extension.webp',
      ),
      EquipmentItem(
        id: 'chest_supported_row',
        name: 'Chest-supported row',
        imagePath: '$_root/back/machine_chest_supported_row.webp',
      ),
      EquipmentItem(
        id: 'high_row',
        name: 'High row machine',
        imagePath: '$_root/back/machine_high_row.webp',
      ),
      EquipmentItem(
        id: 'lat_pulldown',
        name: 'Lat pull-down',
        imagePath: '$_root/back/machine_lat_pulldown.webp',
      ),
      EquipmentItem(
        id: 'lat_pullover',
        name: 'Lat pullover',
        imagePath: '$_root/back/machine_lat_pullover.webp',
      ),
      EquipmentItem(
        id: 'seated_cable_row',
        name: 'Seated cable row',
        imagePath: '$_root/back/machine_seated_cable_row.webp',
      ),
      EquipmentItem(
        id: 't_bar_row',
        name: 'T-bar row',
        imagePath: '$_root/back/machine_t_bar_row.webp',
      ),
      EquipmentItem(
        id: 'cable_functional_trainer',
        name: 'Cable station',
        imagePath: '$_root/shared/cable_functional_trainer.webp',
      ),
      EquipmentItem(
        id: 'dumbbells',
        name: 'Dumbbells',
        imagePath: '$_root/shared/dumbbells.webp',
      ),
      EquipmentItem(
        id: 'barbell_weight_plates',
        name: 'Barbell and plates',
        imagePath: '$_root/shared/barbell_weight_plates.webp',
      ),
      EquipmentItem(
        id: 'kettlebell',
        name: 'Kettlebell',
        imagePath: '$_root/shared/kettlebell.webp',
      ),
      EquipmentItem(
        id: 'power_rack',
        name: 'Power / squat rack',
        imagePath: '$_root/shared/power_rack.webp',
      ),
    ],
  ),
  EquipmentGroup(
    title: 'Shoulders',
    items: [
      EquipmentItem(
        id: 'lateral_raise_plate_loaded',
        name: 'Plate-loaded lateral raise',
        imagePath: '$_root/shoulders/machine_lateral_raise_plate_loaded.webp',
      ),
      EquipmentItem(
        id: 'lateral_raise_selectorized',
        name: 'Selectorized lateral raise',
        imagePath: '$_root/shoulders/machine_lateral_raise_selectorized.webp',
      ),
      EquipmentItem(
        id: 'shoulder_press_plate_loaded',
        name: 'Plate-loaded shoulder press',
        imagePath: '$_root/shoulders/machine_shoulder_press_plate_loaded.webp',
      ),
      EquipmentItem(
        id: 'shoulder_press_selectorized',
        name: 'Selectorized shoulder press',
        imagePath: '$_root/shoulders/machine_shoulder_press_selectorized.webp',
      ),
      EquipmentItem(
        id: 'cable_functional_trainer',
        name: 'Cable station',
        imagePath: '$_root/shared/cable_functional_trainer.webp',
      ),
      EquipmentItem(
        id: 'dumbbells',
        name: 'Dumbbells',
        imagePath: '$_root/shared/dumbbells.webp',
      ),
      EquipmentItem(
        id: 'smith_machine',
        name: 'Smith machine',
        imagePath: '$_root/shared/smith_machine.webp',
      ),
      EquipmentItem(
        id: 'adjustable_bench',
        name: 'Adjustable bench',
        imagePath: '$_root/shared/adjustable_bench.webp',
      ),
    ],
  ),
  EquipmentGroup(
    title: 'Arms',
    items: [
      EquipmentItem(
        id: 'preacher_curl_bench',
        name: 'Preacher curl bench',
        imagePath: '$_root/arms/bench_preacher_curl.webp',
      ),
      EquipmentItem(
        id: 'biceps_curl_machine',
        name: 'Biceps curl machine',
        imagePath: '$_root/arms/machine_biceps_curl.webp',
      ),
      EquipmentItem(
        id: 'cable_functional_trainer',
        name: 'Cable station',
        imagePath: '$_root/shared/cable_functional_trainer.webp',
      ),
      EquipmentItem(
        id: 'dumbbells',
        name: 'Dumbbells',
        imagePath: '$_root/shared/dumbbells.webp',
      ),
      EquipmentItem(
        id: 'barbell_weight_plates',
        name: 'Barbell and plates',
        imagePath: '$_root/shared/barbell_weight_plates.webp',
      ),
      EquipmentItem(
        id: 'ez_curl_bar',
        name: 'EZ curl bar',
        imagePath: '$_root/shared/ez_curl_bar.webp',
      ),
      EquipmentItem(
        id: 'flat_bench',
        name: 'Flat bench',
        imagePath: '$_root/shared/flat_bench.webp',
      ),
      EquipmentItem(
        id: 'adjustable_bench',
        name: 'Adjustable bench',
        imagePath: '$_root/shared/adjustable_bench.webp',
      ),
    ],
  ),
  EquipmentGroup(
    title: 'Legs & glutes',
    items: [
      EquipmentItem(
        id: 'belt_squat',
        name: 'Belt squat',
        imagePath: '$_root/legs/machine_belt_squat.webp',
      ),
      EquipmentItem(
        id: 'glute_drive',
        name: 'Glute drive / hip thrust',
        imagePath: '$_root/legs/machine_glute_drive.webp',
      ),
      EquipmentItem(
        id: 'glute_kickback',
        name: 'Glute kickback',
        imagePath: '$_root/legs/machine_glute_kickback.webp',
      ),
      EquipmentItem(
        id: 'hack_squat',
        name: 'Hack squat',
        imagePath: '$_root/legs/machine_hack_squat.webp',
      ),
      EquipmentItem(
        id: 'hip_abductor_adductor',
        name: 'Hip abductor / adductor',
        imagePath: '$_root/legs/machine_hip_abductor_adductor.webp',
      ),
      EquipmentItem(
        id: 'leg_extension',
        name: 'Leg extension',
        imagePath: '$_root/legs/machine_leg_extension.webp',
      ),
      EquipmentItem(
        id: 'leg_press',
        name: 'Leg press',
        imagePath: '$_root/legs/machine_leg_press.webp',
      ),
      EquipmentItem(
        id: 'lying_leg_curl',
        name: 'Lying leg curl',
        imagePath: '$_root/legs/machine_lying_leg_curl.webp',
      ),
      EquipmentItem(
        id: 'seated_calf_raise',
        name: 'Seated calf raise',
        imagePath: '$_root/legs/machine_seated_calf_raise.webp',
      ),
      EquipmentItem(
        id: 'standing_calf_raise',
        name: 'Standing calf raise',
        imagePath: '$_root/legs/machine_standing_calf_raise.webp',
      ),
      EquipmentItem(
        id: 'smith_machine',
        name: 'Smith machine',
        imagePath: '$_root/shared/smith_machine.webp',
      ),
      EquipmentItem(
        id: 'power_rack',
        name: 'Power / squat rack',
        imagePath: '$_root/shared/power_rack.webp',
      ),
      EquipmentItem(
        id: 'barbell_weight_plates',
        name: 'Barbell and plates',
        imagePath: '$_root/shared/barbell_weight_plates.webp',
      ),
      EquipmentItem(
        id: 'dumbbells',
        name: 'Dumbbells',
        imagePath: '$_root/shared/dumbbells.webp',
      ),
      EquipmentItem(
        id: 'kettlebell',
        name: 'Kettlebell',
        imagePath: '$_root/shared/kettlebell.webp',
      ),
    ],
  ),
  EquipmentGroup(
    title: 'Core',
    items: [
      EquipmentItem(
        id: 'abdominal_crunch',
        name: 'Abdominal crunch machine',
        imagePath: '$_root/core/machine_abdominal_crunch.webp',
      ),
      EquipmentItem(
        id: 'rotary_torso',
        name: 'Rotary torso machine',
        imagePath: '$_root/core/machine_rotary_torso.webp',
      ),
      EquipmentItem(
        id: 'decline_sit_up_bench',
        name: 'Decline sit-up bench',
        imagePath: '$_root/core/decline_sit_up_bench.webp',
      ),
      EquipmentItem(
        id: 'cable_functional_trainer',
        name: 'Cable station',
        imagePath: '$_root/shared/cable_functional_trainer.webp',
      ),
      EquipmentItem(
        id: 'exercise_mat',
        name: 'Exercise mat',
        imagePath: '$_root/home/exercise_mat.webp',
      ),
      EquipmentItem(
        id: 'medicine_ball',
        name: 'Medicine ball',
        imagePath: '$_root/home/medicine_ball.webp',
      ),
      EquipmentItem(
        id: 'stability_ball',
        name: 'Stability ball',
        imagePath: '$_root/home/stability_ball.webp',
      ),
    ],
  ),
  EquipmentGroup(
    title: 'Cardio',
    items: [
      EquipmentItem(
        id: 'air_bike',
        name: 'Air bike',
        imagePath: '$_root/cardio/air_bike.webp',
      ),
      EquipmentItem(
        id: 'elliptical',
        name: 'Elliptical / cross trainer',
        imagePath: '$_root/cardio/elliptical.webp',
      ),
      EquipmentItem(
        id: 'indoor_cycling_bike',
        name: 'Indoor cycling bike',
        imagePath: '$_root/cardio/indoor_cycling_bike.webp',
      ),
      EquipmentItem(
        id: 'recumbent_bike',
        name: 'Recumbent bike',
        imagePath: '$_root/cardio/recumbent_bike.webp',
      ),
      EquipmentItem(
        id: 'rowing_machine',
        name: 'Rowing machine',
        imagePath: '$_root/cardio/rowing_machine.webp',
      ),
      EquipmentItem(
        id: 'stair_climber',
        name: 'Stair climber / stepmill',
        imagePath: '$_root/cardio/stair_climber.webp',
      ),
      EquipmentItem(
        id: 'treadmill',
        name: 'Treadmill',
        imagePath: '$_root/cardio/treadmill.webp',
      ),
      EquipmentItem(
        id: 'upright_bike',
        name: 'Upright exercise bike',
        imagePath: '$_root/cardio/upright_bike.webp',
      ),
    ],
  ),
  EquipmentGroup(
    title: 'Shared strength equipment',
    items: [
      EquipmentItem(
        id: 'cable_functional_trainer',
        name: 'Functional trainer / cable crossover',
        imagePath: '$_root/shared/cable_functional_trainer.webp',
      ),
      EquipmentItem(
        id: 'smith_machine',
        name: 'Smith machine',
        imagePath: '$_root/shared/smith_machine.webp',
      ),
      EquipmentItem(
        id: 'power_rack',
        name: 'Power / squat rack',
        imagePath: '$_root/shared/power_rack.webp',
      ),
      EquipmentItem(
        id: 'adjustable_bench',
        name: 'Adjustable bench',
        imagePath: '$_root/shared/adjustable_bench.webp',
      ),
      EquipmentItem(
        id: 'flat_bench',
        name: 'Flat bench',
        imagePath: '$_root/shared/flat_bench.webp',
      ),
      EquipmentItem(
        id: 'dumbbells',
        name: 'Dumbbells and rack',
        imagePath: '$_root/shared/dumbbells.webp',
      ),
      EquipmentItem(
        id: 'barbell_weight_plates',
        name: 'Barbells and weight plates',
        imagePath: '$_root/shared/barbell_weight_plates.webp',
      ),
      EquipmentItem(
        id: 'kettlebell',
        name: 'Kettlebells',
        imagePath: '$_root/shared/kettlebell.webp',
      ),
      EquipmentItem(
        id: 'ez_curl_bar',
        name: 'EZ curl bar',
        imagePath: '$_root/shared/ez_curl_bar.webp',
      ),
    ],
  ),
];

const homeEquipmentGroups = <EquipmentGroup>[
  EquipmentGroup(
    title: 'Your home setup',
    items: [
      EquipmentItem(
        id: 'no_equipment',
        name: 'No equipment',
        icon: Icons.accessibility_new_rounded,
      ),
      EquipmentItem(
        id: 'dumbbells',
        name: 'Dumbbells',
        imagePath: '$_root/shared/dumbbells.webp',
      ),
      EquipmentItem(
        id: 'kettlebell',
        name: 'Kettlebell',
        imagePath: '$_root/shared/kettlebell.webp',
      ),
      EquipmentItem(
        id: 'adjustable_bench',
        name: 'Adjustable bench',
        imagePath: '$_root/shared/adjustable_bench.webp',
      ),
      EquipmentItem(
        id: 'flat_bench',
        name: 'Flat bench',
        imagePath: '$_root/shared/flat_bench.webp',
      ),
      EquipmentItem(
        id: 'resistance_bands',
        name: 'Resistance bands',
        imagePath: '$_root/home/resistance_bands.webp',
      ),
      EquipmentItem(
        id: 'exercise_mat',
        name: 'Exercise mat',
        imagePath: '$_root/home/exercise_mat.webp',
      ),
      EquipmentItem(
        id: 'doorway_pull_up_bar',
        name: 'Doorway pull-up bar',
        imagePath: '$_root/home/doorway_pull_up_bar.webp',
      ),
      EquipmentItem(
        id: 'suspension_trainer',
        name: 'Suspension trainer',
        imagePath: '$_root/home/suspension_trainer.webp',
      ),
      EquipmentItem(
        id: 'jump_rope',
        name: 'Jump rope',
        imagePath: '$_root/home/jump_rope.webp',
      ),
      EquipmentItem(
        id: 'stability_ball',
        name: 'Stability ball',
        imagePath: '$_root/home/stability_ball.webp',
      ),
      EquipmentItem(
        id: 'medicine_ball',
        name: 'Medicine ball',
        imagePath: '$_root/home/medicine_ball.webp',
      ),
      EquipmentItem(
        id: 'step_platform',
        name: 'Step platform',
        imagePath: '$_root/home/step_platform.webp',
      ),
      EquipmentItem(
        id: 'foam_roller',
        name: 'Foam roller',
        imagePath: '$_root/home/foam_roller.webp',
      ),
    ],
  ),
];
