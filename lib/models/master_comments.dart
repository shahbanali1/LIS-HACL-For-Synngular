class MasterComment {
  bool? active;
  String? commentHtml;
  String? commentJson;
  String? commentPlan;
  int? crmTestId;
  String? masterCommentId;
  String? tableJson;

  MasterComment(
      {this.active,
      this.commentHtml,
      this.commentJson,
      this.commentPlan,
      this.crmTestId,
      this.masterCommentId,
      this.tableJson});

  MasterComment.fromJson(Map<String, dynamic> json) {
    active = json['active'];
    commentHtml = json['commentHtml'];
    commentJson = json['commentJson'];
    commentPlan = json['commentPlan'];
    crmTestId = json['crmTestId'];
    masterCommentId = json['masterCommentId'];
    tableJson = json['tableJson'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['active'] = active;
    data['commentHtml'] = commentHtml;
    data['commentJson'] = commentJson;
    data['commentPlan'] = commentPlan;
    data['crmTestId'] = crmTestId;
    data['masterCommentId'] = masterCommentId;
    data['tableJson'] = tableJson;
    return data;
  }
}
