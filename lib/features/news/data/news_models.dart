class NewsResponse {
  String odataContext;
  List<News> value;

  NewsResponse({required this.odataContext, required this.value});

  factory NewsResponse.fromJson(Map<String, dynamic> json) {
    var list = json['value'] as List;
    List<News> newsList = list.map((i) => News.fromJson(i)).toList();

    return NewsResponse(
      odataContext: json['@odata.context'] as String,
      value: newsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '@odata.context': odataContext,
      'value': value.map((news) => news.toJson()).toList(),
    };
  }
}

class News {
  String id;
  String title;
  String body;
  DateTime createdDate;

  News({
    required this.id,
    required this.title,
    required this.body,
    required this.createdDate,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    return News(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      createdDate: DateTime.parse(json['createdDate'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'createdDate': createdDate.toIso8601String(),
    };
  }
}
