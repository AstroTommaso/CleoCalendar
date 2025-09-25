import 'dart:math';
String rid([int len = 12]) {
const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
final r = Random.secure();
return List.generate(len, (_) => chars[r.nextInt(chars.length)]).join();
}