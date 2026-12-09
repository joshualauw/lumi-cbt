/// A checked coping method: a name and details, both trimmed. The details may
/// be empty.
class CopingMethodInput {
  const CopingMethodInput({required this.name, this.details = ''});

  final String name;
  final String details;
}

const copingMethodNameRequiredMessage = 'Name your coping method';

/// The error for a coping method's name, or null when it is fine. Spaces only
/// counts as empty.
String? copingMethodNameError(String name) {
  return name.trim().isEmpty ? copingMethodNameRequiredMessage : null;
}
