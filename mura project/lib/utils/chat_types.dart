enum ChatType {
  private,
  sesh,
  program;

  bool get isPrivate => this == ChatType.private;
  bool get isSesh => this == ChatType.sesh;
  bool get isProgram => this == ChatType.program;

  bool get isSeshOrProgram => isSesh || isProgram;
}
