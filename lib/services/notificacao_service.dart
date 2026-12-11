
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificacaoService {
  static WebFlutterLocalNotificationsPlugin? _webPlugin;
  static bool _inicializado = false;

  static Future<void> inicializar() async {
    if (!kIsWeb || _inicializado) return;

    if (!WebFlutterLocalNotificationsPlugin.isSupported) {
      throw Exception(
        'Este navegador não oferece suporte às notificações Web ou aos Service Workers.',
      );
    }

    final plugin = WebFlutterLocalNotificationsPlugin();

    final inicializou = await plugin.initialize();

    if (inicializou != true) {
      throw Exception(
        'A implementação Web não conseguiu inicializar. '
        'Verifique o Service Worker e o console do navegador.',
      );
    }

    _webPlugin = plugin;
    _inicializado = true;
  }

  static Future<bool> solicitarPermissao() async {
    if (!kIsWeb) return false;

    try {
      await inicializar();

      final plugin = _webPlugin!;

      if (plugin.permissionStatus == WebNotificationPermission.granted) {
        return true;
      }

      if (plugin.permissionStatus == WebNotificationPermission.denied) {
        debugPrint('Permissão de notificações bloqueada pelo navegador.');
        return false;
      }

      await plugin.requestNotificationsPermission();

      return plugin.permissionStatus == WebNotificationPermission.granted;
    } catch (e, stackTrace) {
      debugPrint('Erro ao solicitar permissão: $e');
      debugPrint('$stackTrace');
      return false;
    }
  }

  static Future<void> mostrar({
    required int id,
    required String titulo,
    required String mensagem,
  }) async {
    if (!kIsWeb) return;

    try {
      await inicializar();

      final plugin = _webPlugin!;

      if (plugin.permissionStatus != WebNotificationPermission.granted) {
        debugPrint('Permissão de notificações não concedida.');
        return;
      }

      await plugin.show(
        id: id,
        title: titulo,
        body: mensagem,
      );
    } catch (e, stackTrace) {
      debugPrint('Erro ao mostrar notificação: $e');
      debugPrint('$stackTrace');
    }
  }

  static Future<void> lembreteLeitura(String nome) async {
    await mostrar(
      id: nome.hashCode,
      titulo: 'Que tal voltar a ler?',
      mensagem: 'Já faz 6 dias desde sua última atualização de "$nome".',
    );
  }

  static Future<void> leituraAbandonada(String nome) async {
    await mostrar(
      id: nome.hashCode,
      titulo: 'Leitura abandonada',
      mensagem: '"$nome" está há 7 dias sem atualização.',
    );
  }

  static Future<void> leituraRetomada(String nome) async {
    await mostrar(
      id: nome.hashCode,
      titulo: 'Leitura retomada!',
      mensagem: 'Você voltou a ler "$nome".',
    );
  }

  static Future<void> leituraConcluida(String nome) async {
    await mostrar(
      id: nome.hashCode,
      titulo: 'Leitura concluída!',
      mensagem: 'Parabéns por concluir "$nome"!',
    );
  }
}
