class CustomerReviewModel {
  final int rating;
  final String comment;
  final DateTime? createdAt;

  const CustomerReviewModel({
    required this.rating,
    required this.comment,
    this.createdAt,
  });

  factory CustomerReviewModel.fromJson(Map<String, dynamic> json) {
    final rating = json['rating'];
    final comment = json['comment'];
    if (rating is! num || rating != rating.toInt() || comment is! String) {
      throw const FormatException('Invalid customer review response');
    }

    final intRating = rating.toInt();
    if (intRating < 1 || intRating > 5) {
      throw const FormatException('Customer review rating must be 1 to 5');
    }

    return CustomerReviewModel(
      rating: intRating,
      comment: comment,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'].toString()),
    );
  }
}
