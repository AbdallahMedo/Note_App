class TodoItem {
  bool done;
  String text;

  TodoItem({this.done = false, this.text = ""});

  Map<String, dynamic> toJson() => {
    "done": done,
    "text": text,
  };

  factory TodoItem.fromJson(Map<String, dynamic> json) {
    return TodoItem(
      done: json["done"] ?? false,
      text: json["text"] ?? "",
    );
  }
}
