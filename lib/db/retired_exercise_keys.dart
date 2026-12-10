/// Keys of exercises Lumi no longer has. Their saved records are deleted by
/// migration and left out of an imported backup. A retired key is never
/// reused for a new exercise.
const Set<String> retiredExerciseKeys = {'predict_and_test'};
