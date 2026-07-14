 class Expense {
   final int? id;
   final String categoryLevel1;
   final String categoryLevel2;
   final double amount;
   final DateTime date;
   final String note;
   final DateTime createdAt;
 
   Expense({
     this.id,
     required this.categoryLevel1,
     required this.categoryLevel2,
     required this.amount,
     required this.date,
     this.note = '',
     DateTime? createdAt,
   }) : createdAt = createdAt ?? DateTime.now();
 
   Map<String, dynamic> toMap() {
     return {
       if (id != null) 'id': id,
       'category_level1': categoryLevel1,
       'category_level2': categoryLevel2,
       'amount': amount,
       'date': date.toIso8601String().substring(0, 10),
       'note': note,
       'created_at': createdAt.toIso8601String(),
     };
   }
 
   factory Expense.fromMap(Map<String, dynamic> map) {
     return Expense(
       id: map['id'] as int?,
       categoryLevel1: map['category_level1'] as String,
       categoryLevel2: map['category_level2'] as String,
       amount: (map['amount'] as num).toDouble(),
       date: DateTime.parse(map['date'] as String),
       note: map['note'] as String? ?? '',
       createdAt: map['created_at'] != null
           ? DateTime.parse(map['created_at'] as String)
           : null,
     );
   }
 
   Expense copyWith({
     int? id,
     String? categoryLevel1,
     String? categoryLevel2,
     double? amount,
     DateTime? date,
     String? note,
     DateTime? createdAt,
   }) {
     return Expense(
       id: id ?? this.id,
       categoryLevel1: categoryLevel1 ?? this.categoryLevel1,
       categoryLevel2: categoryLevel2 ?? this.categoryLevel2,
       amount: amount ?? this.amount,
       date: date ?? this.date,
       note: note ?? this.note,
       createdAt: createdAt ?? this.createdAt,
     );
   }
 }
