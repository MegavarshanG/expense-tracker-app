

class Staff {
  String? id;
  String name;
  String password;
  String contact;
  String address;
  String joinDate;
  double salary;

  // Constructor
  Staff({
    required this.id,
    required this.name,
    required this.password,
    required this.contact,
    required this.address,
    required this.joinDate,
    required this.salary,
  });

  // Convert JSON to Staff Object
  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      id: json['_id'], // MongoDB stores ID as '_id'
      name: json['name'],
      password: json['password'],
      contact: json['contact'],
      address: json['address'],
      joinDate: json['joinDate'],
      salary: json['salary'].toDouble(),
    );
  }

  // Convert Staff Object to JSON
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'password': password,
      'contact': contact,
      'address': address,
      'joinDate': joinDate,
      'salary': salary,
    };
  }
}
