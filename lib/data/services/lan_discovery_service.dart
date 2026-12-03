import 'dart:async';
import 'dart:io';

import 'package:bonsoir/bonsoir.dart';

/// 本应用的 mDNS 服务类型（局域网协作会话）。
const String kLanServiceType = '_aipptdesktop._tcp';

/// 一个可加入的局域网协作会话（由 discovery 解析出的结果）。
class LanSession {
  final String name;
  final String host; // 局域网 IP 或主机名
  final int port;
  final String? sessionId;

  const LanSession({
    required this.name,
    required this.host,
    required this.port,
    this.sessionId,
  });

  /// Peer 连接用的 WebSocket 地址。
  String get wsUri => 'ws://$host:$port/sync';
}

/// 局域网发现服务（mDNS / Bonjour）。
///
/// Host 侧广播会话（服务名、端口、sessionId、本机局域网 IP），Peer 侧扫描
/// 同一 `_aipptdesktop._tcp` 类型的所有服务。
///
/// 注意坑位：bonsoir 5.1.11 的 discovery 事件用基类 `BonsoirService.fromJson`
/// 解析，**`host` 字段会被丢弃**（`ResolvedBonsoirService` 存在但未用于解析）。
/// 因此 Host 必须把局域网 IP 写进 `attributes['host']` 广播，Peer 从
/// attributes 读取，而不是依赖 bonsoir 的 host。
class LanDiscoveryService {
  BonsoirBroadcast? _broadcast;
  BonsoirDiscovery? _discovery;
  final StreamController<LanSession> _discovered =
      StreamController<LanSession>.broadcast();

  /// 扫描到的可加入会话（持续上报）。
  Stream<LanSession> get discoveredSessions => _discovered.stream;

  /// Host 端：开始广播本次协作会话。
  ///
  /// [host] 为本机局域网 IP（Peer 靠它连入）；建议先 `LanSyncServer.start()`
  /// 拿到实际端口再广播，避免端口自动 +N 后广播过期端口。
  Future<void> startBroadcasting({
    required String sessionId,
    required String sessionName,
    required int port,
    String? host,
  }) async {
    await stopBroadcasting();
    final service = BonsoirService(
      name: sessionName,
      type: kLanServiceType,
      port: port,
      attributes: {
        'sessionId': sessionId,
        if (host != null && host.isNotEmpty) 'host': host,
      },
    );
    _broadcast = BonsoirBroadcast(service: service);
    await _broadcast!.ready;
    await _broadcast!.start();
  }

  /// Peer 端：开始扫描局域网内可加入的会话。
  Future<void> discoverSessions() async {
    await stopDiscovery();
    _discovery = BonsoirDiscovery(type: kLanServiceType);
    await _discovery!.ready;
    _discovery!.eventStream?.listen((event) {
      if (event.type == BonsoirDiscoveryEventType.discoveryServiceResolved) {
        final service = event.service;
        if (service == null) return;
        _discovered.add(LanSession(
          name: service.name,
          host: service.attributes['host'] ?? '',
          port: service.port,
          sessionId: service.attributes['sessionId'],
        ));
      }
    });
    await _discovery!.start();
  }

  Future<void> stopBroadcasting() async {
    await _broadcast?.stop();
    _broadcast = null;
  }

  Future<void> stopDiscovery() async {
    await _discovery?.stop();
    _discovery = null;
  }

  Future<void> stop() async {
    await stopBroadcasting();
    await stopDiscovery();
    if (!_discovered.isClosed) await _discovered.close();
  }
}

/// 获取本机局域网 IPv4 地址（优先私有网段，跳过回环与链路本地）。
Future<String> getLanIpv4() async {
  try {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
    );
    for (final iface in interfaces) {
      for (final addr in iface.addresses) {
        final ip = addr.address;
        if (_isPrivateV4(ip)) return ip;
      }
    }
    for (final iface in interfaces) {
      if (iface.addresses.isNotEmpty) {
        final ip = iface.addresses.first.address;
        if (!ip.startsWith('169.254.')) return ip;
      }
    }
  } catch (_) {
    // 网络接口查询失败时回退到回环，保证不抛。
  }
  return '127.0.0.1';
}

bool _isPrivateV4(String ip) {
  if (ip.startsWith('192.168.')) return true;
  if (ip.startsWith('10.')) return true;
  if (ip.startsWith('172.')) {
    final second = int.tryParse(ip.split('.')[1]) ?? -1;
    return second >= 16 && second <= 31;
  }
  return false;
}
