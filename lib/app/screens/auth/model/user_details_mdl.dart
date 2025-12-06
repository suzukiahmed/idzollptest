class UserDetailsMdl {
  final int id;
  final bool tdsActive;
  final bool tdsActivate;
  final String phone;
  final String timeStamp;
  final int totalEarningsFY;
  final String firstName;
  final String lastName;
  final String email;
  final String username;
  final String regDate;
  final int totalEarnings;
  final int userId;

  final bool dealer;
  final bool admin;
  final String emailVerification;
  final String updateTime;
  final bool tdsTaxed;
  final String googleMail;
  final bool allowDebug;
  final String createHash;
  final String userType;
  final String usersAgent;
  final String agentPermissions;
  final String address;
  final String stateOfSupply;

  final String? token; // only in first JSON
  final String? accountType;
  final bool isAdmin;
  final bool isDealer;
  final bool isBuyer;

  UserDetailsMdl({
    required this.id,
    required this.tdsActive,
    required this.tdsActivate,
    required this.phone,
    required this.timeStamp,
    required this.totalEarningsFY,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.username,
    required this.regDate,
    required this.totalEarnings,
    required this.userId,
    required this.dealer,
    required this.admin,
    required this.emailVerification,
    required this.updateTime,
    required this.tdsTaxed,
    required this.googleMail,
    required this.allowDebug,
    required this.createHash,
    required this.userType,
    required this.usersAgent,
    required this.agentPermissions,
    required this.address,
    required this.stateOfSupply,
    this.token,
    this.accountType,
    required this.isAdmin,
    required this.isDealer,
    required this.isBuyer,
  });

  factory UserDetailsMdl.fromJson(Map<String, dynamic> json) {
    final user = json['data']['user'];
    return UserDetailsMdl(
      id: user['id'],
      tdsActive: user['tdsActive'],
      tdsActivate: user['tdsActivate'],
      phone: user['phone'].toString(),
      timeStamp: user['timeStamp'],
      totalEarningsFY: user['totalEarningsFY'] ?? 0,
      firstName: user['firstName'] ?? "",
      lastName: user['lastName'] ?? '',
      email: user['email'],
      username: user['username'],
      regDate: user['reg_date'],
      totalEarnings: user['totalEarnings'] ?? 0,
      userId: user['userId'],
      dealer: user['dealer'],
      admin: user['admin'],
      emailVerification: user['emailVerification'],
      updateTime: user['updateTime'],
      tdsTaxed: user['tdsTaxed'],
      googleMail: user['google_mail'],
      allowDebug: user['allowDebug'],
      createHash: user['create_hash'].toString(),
      userType: user['UserType'],
      usersAgent: user['UsersAgent'].toString(),
      agentPermissions: user['AgentPermissions'],
      address: user['address'].toString(),
      stateOfSupply: user['state_of_supply'].toString(),
      token: json['data']['token'],
      accountType: json['data']['account_type'],
      isAdmin: json['data']['is_admin'],
      isDealer: json['data']['is_dealer'],
      isBuyer: json['data']['is_buyer'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': {
        'user': {
          'id': id,
          'tdsActive': tdsActive,
          'tdsActivate': tdsActivate,
          'phone': phone,
          'timeStamp': timeStamp,
          'totalEarningsFY': totalEarningsFY,
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'username': username,
          'reg_date': regDate,
          'totalEarnings': totalEarnings,
          'userId': userId,
          'dealer': dealer,
          'admin': admin,
          'emailVerification': emailVerification,
          'updateTime': updateTime,
          'tdsTaxed': tdsTaxed,
          'google_mail': googleMail,
          'allowDebug': allowDebug,
          'create_hash': createHash,
          'UserType': userType,
          'UsersAgent': usersAgent,
          'AgentPermissions': agentPermissions,
          'address': address,
          'state_of_supply': stateOfSupply,
        },
        'token': token,
        'account_type': accountType,
        'is_admin': isAdmin,
        'is_dealer': isDealer,
        'is_buyer': isBuyer,
      },
    };
  }
}
