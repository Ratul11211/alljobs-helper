class UserProfile {
  String name;
  String fathersName;
  String mothersName;
  String dateOfBirth;
  String gender;
  String nid;
  String mobile;
  String email;
  String presentAddress;
  String permanentAddress;
  String district;
  String photoPath;
  String signaturePath;

  // Education
  String sscBoard;
  String sscYear;
  String sscGpa;
  String hscBoard;
  String hscYear;
  String hscGpa;
  String degreeName;
  String degreeInstitute;
  String degreeYear;
  String degreeResult;

  // Extra
  String quota;
  String religion;
  String nationality;

  UserProfile({
    this.name = '',
    this.fathersName = '',
    this.mothersName = '',
    this.dateOfBirth = '',
    this.gender = '',
    this.nid = '',
    this.mobile = '',
    this.email = '',
    this.presentAddress = '',
    this.permanentAddress = '',
    this.district = '',
    this.photoPath = '',
    this.signaturePath = '',
    this.sscBoard = '',
    this.sscYear = '',
    this.sscGpa = '',
    this.hscBoard = '',
    this.hscYear = '',
    this.hscGpa = '',
    this.degreeName = '',
    this.degreeInstitute = '',
    this.degreeYear = '',
    this.degreeResult = '',
    this.quota = 'সাধারণ',
    this.religion = '',
    this.nationality = 'বাংলাদেশী',
  });

  Map<String, String> toMap() => {
    'name': name,
    'fathersName': fathersName,
    'mothersName': mothersName,
    'dateOfBirth': dateOfBirth,
    'gender': gender,
    'nid': nid,
    'mobile': mobile,
    'email': email,
    'presentAddress': presentAddress,
    'permanentAddress': permanentAddress,
    'district': district,
    'photoPath': photoPath,
    'signaturePath': signaturePath,
    'sscBoard': sscBoard,
    'sscYear': sscYear,
    'sscGpa': sscGpa,
    'hscBoard': hscBoard,
    'hscYear': hscYear,
    'hscGpa': hscGpa,
    'degreeName': degreeName,
    'degreeInstitute': degreeInstitute,
    'degreeYear': degreeYear,
    'degreeResult': degreeResult,
    'quota': quota,
    'religion': religion,
    'nationality': nationality,
  };

  static UserProfile fromMap(Map<String, String?> map) => UserProfile(
    name: map['name'] ?? '',
    fathersName: map['fathersName'] ?? '',
    mothersName: map['mothersName'] ?? '',
    dateOfBirth: map['dateOfBirth'] ?? '',
    gender: map['gender'] ?? '',
    nid: map['nid'] ?? '',
    mobile: map['mobile'] ?? '',
    email: map['email'] ?? '',
    presentAddress: map['presentAddress'] ?? '',
    permanentAddress: map['permanentAddress'] ?? '',
    district: map['district'] ?? '',
    photoPath: map['photoPath'] ?? '',
    signaturePath: map['signaturePath'] ?? '',
    sscBoard: map['sscBoard'] ?? '',
    sscYear: map['sscYear'] ?? '',
    sscGpa: map['sscGpa'] ?? '',
    hscBoard: map['hscBoard'] ?? '',
    hscYear: map['hscYear'] ?? '',
    hscGpa: map['hscGpa'] ?? '',
    degreeName: map['degreeName'] ?? '',
    degreeInstitute: map['degreeInstitute'] ?? '',
    degreeYear: map['degreeYear'] ?? '',
    degreeResult: map['degreeResult'] ?? '',
    quota: map['quota'] ?? 'সাধারণ',
    religion: map['religion'] ?? '',
    nationality: map['nationality'] ?? 'বাংলাদেশী',
  );
}
