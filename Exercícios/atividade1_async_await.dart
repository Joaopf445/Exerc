Future<String> fetchRole() =>
    Future.delayed(Duration(seconds: 1), () => 'tester');

Future<int> fetchLoginAmount() =>
    Future.delayed(Duration(seconds: 1), () => 42);

Future<String> reportUserRole() async {
  final role = await fetchRole();
  return 'User role: $role';
}

Future<String> reportLogins() async {
  final amount = await fetchLoginAmount();
  return 'Total number of logins: $amount';
}

Future<void> main() async {
  print('Buscando dados do usuário...\n');

  final userRole = await reportUserRole();
  print(userRole);

  final logins = await reportLogins();
  print(logins);

  print('\nConcluído!');
}
