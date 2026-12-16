
class CustomTextSelection {
  CustomTextSelection({
    required this.start, 
    required this.end
  });

  final int start;
  final int end;

  List<int> get toIntList => List.generate((end - start), (index) => start + index);
}