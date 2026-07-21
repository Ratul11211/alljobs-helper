class AppliedJob {
  final String id;
  final String orgName; // e.g. "Bangladesh Power Development Board"
  final String orgCode; // e.g. "BPDB"
  final String postName; // e.g. "Assistant Engineer"
  final DateTime appliedDate;

  AppliedJob({
    required this.id,
    required this.orgName,
    required this.orgCode,
    required this.postName,
    required this.appliedDate,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'orgName': orgName,
        'orgCode': orgCode,
        'postName': postName,
        'appliedDate': appliedDate.toIso8601String(),
      };

  factory AppliedJob.fromJson(Map<String, dynamic> json) => AppliedJob(
        id: json['id'],
        orgName: json['orgName'],
        orgCode: json['orgCode'],
        postName: json['postName'],
        appliedDate: DateTime.parse(json['appliedDate']),
      );
}
