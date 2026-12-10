/// Not gövdesi metin hizalama tercihi.
enum NoteTextAlignment {
  left('left'),
  center('center');

  const NoteTextAlignment(this.storageKey);

  final String storageKey;

  static NoteTextAlignment fromStorageKey(String? key) {
    return switch (key) {
      'center' => NoteTextAlignment.center,
      _ => NoteTextAlignment.left,
    };
  }
}
