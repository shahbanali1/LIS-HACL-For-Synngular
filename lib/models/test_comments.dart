class TestComments {
  String? commentDetails;
  String? commentName;

  TestComments({this.commentDetails, this.commentName});

  TestComments.fromJson(Map<String, dynamic> json) {
    commentDetails = json['commentDetails'];
    commentName = json['commentName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['commentDetails'] = commentDetails;
    data['commentName'] = commentName;
    return data;
  }
}
