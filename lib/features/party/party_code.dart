import 'party_client.dart';

/// A room's code, as people type and read it.
String? partyCodeFrom(String? raw) {
  var text = raw?.trim() ?? '';
  const link = '${PartyClient.defaultServer}/p#';
  if (text.startsWith(link)) text = text.substring(link.length);
  text = text.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
  return RegExp(r'^[A-HJ-NP-Z2-9]{6}$').hasMatch(text) ? text : null;
}

String partyLink(String code) => '${PartyClient.defaultServer}/p#$code';

/// "ABC DEF".
String prettyPartyCode(String code) =>
    code.length == 6 ? '${code.substring(0, 3)} ${code.substring(3)}' : code;
