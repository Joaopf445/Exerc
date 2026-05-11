Future<String> fetchUsername() =>
    Future.delayed(Duration(seconds: 1), () => 'Jean');

Future<String> fetchWaiterResponse() => Future.delayed(
      Duration(seconds: 1),
      () => throw Exception('Garçom não disponível!'),
    );

Future<String> addHello(String user) async {
  return 'Hello $user';
}

Future<String> greetUser() async {
  final username = await fetchUsername();
  return await addHello(username);
}

Future<String> waveWaiter() async {
  try {
    return await fetchWaiterResponse();
  } catch (e) {
    return 'Waving failed with error: $e';
  }
}

Future<void> main() async {
  print('--- Atividade 2: Tratamento de Erros ---\n');

  final greeting = await greetUser();
  print('greetUser() → $greeting');

  final waiterResult = await waveWaiter();
  print('waveWaiter() → $waiterResult');

  print('\nConcluído!');
}
