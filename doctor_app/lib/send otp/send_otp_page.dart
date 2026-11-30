import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:doctor_app/secrets.dart';

Future<void> sendOtpViaTwilio(String otp, String phoneNumber) async {
  const String accountSid = twilioAccountSid;
  const String authToken = twilioAuthToken;

  final uri = Uri.parse(
      'https://api.twilio.com/2010-04-01/Accounts/$accountSid/Messages.json');
  final response = await http.post(
    uri,
    headers: {
      'Authorization':
          'Basic ${base64Encode(utf8.encode('$accountSid:$authToken'))}',
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: {
      'From': twilioNumber,
      'To': phoneNumber,
      'Body': 'Your OTP is: $otp',
    },
  );

  if (response.statusCode == 201 || response.statusCode == 200) {
    print('OTP sent successfully!');
  } else {
    print('Failed to send OTP. Error: ${response.body}');
  }
}
