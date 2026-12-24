class Notepadmodel {
  int id;
  String title;
  String  description;
  Notepadmodel({required this.id, required this.title, required this.description});
 factory  Notepadmodel.fromMap(Map<String, dynamic> json) => Notepadmodel(
        id: json['id'],
        title: json['title'],
        description: json['description'],
      );
 Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
      };


}