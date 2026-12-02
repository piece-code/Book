class BookData {
  final int id;
  final String imgUrl;
  final String name;
  final String author;
  final String genre;
  final String pdfUrl;
  final List<String> audioUrl;

  BookData({
    required this.id,
    required this.imgUrl,
    required this.name,
    required this.author,
    required this.genre,
    required this.pdfUrl,
    required this.audioUrl,
  });

  factory BookData.fromJson(Map<String, dynamic> json) {
    return BookData(
      id: json['id'],
      imgUrl: json['img_url'] ?? '',
      name: json['name'] ?? '',
      author: json['author'] ?? '',
      genre: json['genre'] ?? '',
      pdfUrl: json['pdf_url'] ?? '',
      audioUrl: List<String>.from(json['audio_url'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'img_url': imgUrl,
      'name': name,
      'author': author,
      'genre': genre,
      'pdf_url': pdfUrl,
      'audio_url': audioUrl,
    };
  }
}