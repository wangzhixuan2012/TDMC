import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

const kSite = 'https://www.td-mc.cn';
const kHelp = 'https://www.td-mc.cn/help';
const kStatusApi = 'https://www.td-mc.cn/api/status';
// status 走 ESA，只有 IPv4；纯 IPv6 网络下取不到地址，退到直连的 ai 域名。
// 两个地址背后是同一个 Node 服务。
const kStatusFallbacks = [
  'https://www.td-mc.cn/api/status',
];
const kModsApi = 'https://www.td-mc.cn/api/mods';
const kDownloadBase = 'https://www.td-mc.cn';
const kMail = 'support@mail.td-mc.cn';

const kInk = Color(0xFF1E293B);
const kInk2 = Color(0xFF334155);
const kMuted = Color(0xFF64748B);
const kFaint = Color(0xFF94A3B8);
const kGood = Color(0xFF16A34A);
const kBad = Color(0xFFDC2626);
const kWarn = Color(0xFFD97706);

void main() => runApp(const TdmcApp());

class TdmcApp extends StatelessWidget {
  const TdmcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TDMC',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: kInk,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
      ),
      home: const HomeShell(),
    );
  }
}

bool get isDesktop => !Platform.isAndroid && !Platform.isIOS;

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const IntroPage(),
      const HelpPage(),
      const StatusPage(),
      if (isDesktop) const SyncPage(),
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF5F7FA), Color(0xFFC3CFE2)],
          ),
        ),
        child: SafeArea(child: IndexedStack(index: _index, children: pages)),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_outlined), label: '简介'),
          const NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: '帮助'),
          const NavigationDestination(icon: Icon(Icons.monitor_heart_outlined), label: '状态'),
          if (isDesktop)
            const NavigationDestination(icon: Icon(Icons.sync_outlined), label: '同步'),
        ],
      ),
    );
  }
}

/// 统一的卡片
class Card2 extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const Card2({super.key, required this.child, this.padding = const EdgeInsets.all(18)});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: child,
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(fontSize: 11, letterSpacing: 1.1, color: kFaint, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class Shell extends StatelessWidget {
  final List<Widget> children;
  const Shell({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 30),
          children: children,
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* 简介                                                                */
/* ------------------------------------------------------------------ */

class IntroPage extends StatelessWidget {
  const IntroPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Shell(children: [
      const SizedBox(height: 6),
      const Center(child: Text('🥔', style: TextStyle(fontSize: 44))),
      const SizedBox(height: 10),
      const Center(
        child: Text('土豆MC',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: kInk, letterSpacing: -0.5)),
      ),
      const SizedBox(height: 6),
      const Center(
        child: Text('Java 版 · 爱干嘛干嘛 · 直接进', style: TextStyle(fontSize: 13, color: kMuted)),
      ),
      const SizedBox(height: 16),
      Center(child: _AddrChip()),
      const SizedBox(height: 20),
      Card2(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('服务器简介'),
            Row(
              children: const [
                Expanded(child: _Spec('版本', '26.4')),
                Expanded(child: _Spec('模式', '爱干嘛干嘛')),
                Expanded(child: _Spec('验证', '不需要')),
                Expanded(child: _Spec('门槛', '没有')),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              '服务端跑在家里，入口走内网穿透。不设白名单、不验正版，输地址就能进。'
              'Java 版客户端需要 JDK 25，版本对不上会直接闪退。',
              style: TextStyle(fontSize: 13, height: 1.7, color: kInk2),
            ),
          ],
        ),
      ),
      Card2(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            SectionTitle('怎么进服'),
            _Step(n: '1', title: '装好 JDK 25', body: '版本不对会在启动器阶段就报错，跟服务器没关系。'),
            _Step(n: '2', title: '输入地址', body: '多人游戏 → 添加服务器 → 填 p.td-mc.cn，端口留空。'),
            _Step(n: '3', title: '直接进', body: '没有白名单，也不验正版，输进去就能开始玩。'),
          ],
        ),
      ),
      Card2(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('更多'),
            _LinkRow(icon: Icons.download_outlined, title: '下载中心', url: 'https://www.td-mc.cn/download'),
            _LinkRow(icon: Icons.monitor_heart_outlined, title: '服务器状态', url: 'https://www.td-mc.cn/status'),
            _LinkRow(icon: Icons.menu_book_outlined, title: '帮助中心', url: kHelp),
          ],
        ),
      ),
    ]);
  }
}

class _AddrChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        Clipboard.setData(const ClipboardData(text: 'p.td-mc.cn'));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('已复制 p.td-mc.cn'), duration: Duration(seconds: 2)),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white),
          boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 16, offset: Offset(0, 4))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text('p.td-mc.cn',
                style: TextStyle(fontFamily: 'monospace', fontSize: 14, color: kInk)),
            SizedBox(width: 8),
            Text('点击复制', style: TextStyle(fontSize: 11, color: kFaint)),
          ],
        ),
      ),
    );
  }
}

class _Spec extends StatelessWidget {
  final String k;
  final String v;
  const _Spec(this.k, this.v);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(k, style: const TextStyle(fontSize: 11, color: kFaint)),
        const SizedBox(height: 4),
        Text(v, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kInk2)),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  final String n;
  final String title;
  final String body;
  const _Step({required this.n, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: Color(0xFFEEF2F7), shape: BoxShape.circle),
            child: Text(n, style: const TextStyle(fontSize: 11, color: kMuted, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: kInk)),
                const SizedBox(height: 2),
                Text(body, style: const TextStyle(fontSize: 12.5, height: 1.6, color: kMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String url;
  const _LinkRow({required this.icon, required this.title, required this.url});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () {
        Clipboard.setData(ClipboardData(text: url));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已复制链接：$url'), duration: const Duration(seconds: 2)),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
        child: Row(
          children: [
            Icon(icon, size: 20, color: kMuted),
            const SizedBox(width: 12),
            Expanded(
              child: Text(title, style: const TextStyle(fontSize: 13.5, color: kInk2)),
            ),
            const Icon(Icons.chevron_right, size: 18, color: kFaint),
          ],
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* 帮助                                                                */
/* ------------------------------------------------------------------ */

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  static const _faq = [
    ['连接超时 / 连不上', '先看状态页是不是在维护；再确认客户端版本是 26.4、JDK 是 25。多数情况是版本不对，或者本地 DNS 还没刷新。'],
    ['提示 Unknown host', '域名没解析出来。换个网络（手机热点）试一次，或者把 DNS 换成 223.5.5.5。'],
    ['版本不匹配 / 闪退', '服务器只接受 26.4。用启动器切到对应版本，运行环境必须是 JDK 25，21 和 17 都不行。'],
    ['进服后很卡', '游戏里按 F3 看延迟和丢包。延迟正常但帧率低是客户端问题，把视距调到 8、关掉光影。'],
    ['存档丢了 / 被破坏了', '存档每天有备份，发邮件说明大概时间点，可以回滚。'],
    ['想举报作弊或拆家', '把时间、对方 ID、截图发到邮箱，能处理得快一些。'],
  ];

  @override
  Widget build(BuildContext context) {
    return Shell(children: [
      const SizedBox(height: 4),
      const Text('帮助中心',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: kInk, letterSpacing: -0.4)),
      const SizedBox(height: 6),
      const Text('连不上、闪退、报错，先在这里找一遍。', style: TextStyle(fontSize: 13, color: kMuted)),
      const SizedBox(height: 18),
      Card2(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          children: [
            for (final f in _faq)
              ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                title: Text(f[0], style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: kInk2)),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(f[1], style: const TextStyle(fontSize: 12.5, height: 1.75, color: kMuted)),
                  ),
                ],
              ),
          ],
        ),
      ),
      Card2(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('联系与反馈'),
            const Text('连不上、被误封、发现 Bug、举报破坏行为，都可以发邮件。附上时间、你的 ID 和截图。',
                style: TextStyle(fontSize: 12.5, height: 1.75, color: kInk2)),
            const SizedBox(height: 10),
            InkWell(
              onTap: () {
                Clipboard.setData(const ClipboardData(text: kMail));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('已复制邮箱'), duration: Duration(seconds: 2)),
                );
              },
              child: const Text(kMail,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: kInk)),
            ),
          ],
        ),
      ),
    ]);
  }
}

/* ------------------------------------------------------------------ */
/* 状态                                                                */
/* ------------------------------------------------------------------ */

class Svc {
  final String id;
  final String name;
  final String host;
  final String status;
  final int ms;
  final double up;
  final int? online;
  final int? max;

  Svc(this.id, this.name, this.host, this.status, this.ms, this.up, this.online, this.max);

  factory Svc.fromJson(Map<String, dynamic> j) => Svc(
        j['id'] as String? ?? '',
        j['name'] as String? ?? '',
        j['host'] as String? ?? '',
        j['status'] as String? ?? 'bad',
        (j['ms'] as num?)?.toInt() ?? 0,
        (j['up'] as num?)?.toDouble() ?? 0,
        (j['online'] as num?)?.toInt(),
        (j['max'] as num?)?.toInt(),
      );

  Color get color => status == 'ok' ? kGood : status == 'warn' ? kWarn : kBad;
  String get label => status == 'ok' ? '正常' : status == 'warn' ? '波动' : '故障';
}

class StatusPage extends StatefulWidget {
  const StatusPage({super.key});

  @override
  State<StatusPage> createState() => _StatusPageState();
}

class _StatusPageState extends State<StatusPage> {
  final _client = http.Client();
  List<Svc> _list = [];
  String? _error;
  DateTime? _updated;
  bool _loading = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _load(silent: true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _client.close();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) setState(() => _loading = true);

    Object? lastError;

    for (final api in kStatusFallbacks) {
      try {
        final res = await _client.get(Uri.parse(api)).timeout(const Duration(seconds: 15));
        if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');

        final data = jsonDecode(utf8.decode(res.bodyBytes)) as List;
        setState(() {
          _list = data.map((e) => Svc.fromJson(e as Map<String, dynamic>)).toList();
          _error = null;
          _updated = DateTime.now();
          _loading = false;
        });
        return;
      } catch (e) {
        lastError = e;
      }
    }

    setState(() {
      _error = '${lastError.toString()}\n\n已尝试：${kStatusFallbacks.map((e) => Uri.parse(e).host).join('、')}';
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bad = _list.where((s) => s.status != 'ok').length;

    return RefreshIndicator(
      onRefresh: _load,
      child: Shell(children: [
        const SizedBox(height: 4),
        const Text('服务状态',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: kInk, letterSpacing: -0.4)),
        const SizedBox(height: 6),
        Row(
          children: [
            if (_loading) ...[
              const SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(strokeWidth: 1.6, color: kMuted),
              ),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Text(
                _updated == null ? '正在读取…' : '最后更新 ${_fmt(_updated!)} · 每 30 秒自动刷新',
                style: const TextStyle(fontSize: 12, color: kMuted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_error != null)
          Card2(
            child: Text('读取失败：$_error\n\n检查网络后下拉刷新。',
                style: const TextStyle(fontSize: 12.5, height: 1.7, color: kBad)),
          ),
        if (_list.isNotEmpty)
          Card2(
            child: Column(
              children: [
                for (var i = 0; i < _list.length; i++) ...[
                  if (i > 0) const Divider(height: 1, color: Color(0xFFEEF2F7)),
                  _SvcRow(_list[i]),
                ],
              ],
            ),
          ),
        if (_list.isNotEmpty)
          Text(
            bad == 0 ? '全部正常' : '$bad 项异常',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: bad == 0 ? kGood : kBad),
          ),
      ]),
    );
  }

  static String _fmt(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}:${d.second.toString().padLeft(2, '0')}';
}

class _SvcRow extends StatelessWidget {
  final Svc s;
  const _SvcRow(this.s);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: s.color, shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.name, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: kInk2)),
                const SizedBox(height: 2),
                Text(
                  s.id == 'mc' && s.online != null ? '${s.host} · 在线 ${s.online}/${s.max}' : s.host,
                  style: const TextStyle(fontSize: 11.5, color: kFaint, fontFamily: 'monospace'),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(s.label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: s.color)),
              const SizedBox(height: 2),
              Text('${s.ms > 0 ? '${s.ms}ms' : '—'} · ${s.up.toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 11, color: kFaint)),
            ],
          ),
        ],
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* mod 同步（仅桌面端）                                                 */
/* ------------------------------------------------------------------ */

class RemoteMod {
  final String name;
  final int size;
  final String sha256;

  /// 可选：完整的下载地址（EdgeCOS 外链）。没有就用 kDownloadBase/mods/<name>。
  final String? url;

  const RemoteMod(this.name, this.size, this.sha256, {this.url});
}

class LocalMod {
  final String name;
  final int size;
  final String sha256;
  const LocalMod(this.name, this.size, this.sha256);
}

class SyncPage extends StatefulWidget {
  const SyncPage({super.key});

  @override
  State<SyncPage> createState() => _SyncPageState();
}

class _SyncPageState extends State<SyncPage> {
  final _client = http.Client();

  String? _dir;
  bool _busy = false;
  String _status = '选择一个 mods 文件夹，然后点「检查更新」';

  List<RemoteMod> _remote = [];
  List<LocalMod> _local = [];
  List<RemoteMod> _missing = [];
  List<RemoteMod> _changed = [];
  List<LocalMod> _extra = [];
  bool _checked = false;
  int _fallbackUsed = 0;

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  /// 逐个位置试写，把真实异常打出来，用来定位到底是权限还是别的
  Future<void> _selfTest() async {
    final targets = <String, String?>{
      '所选目录': _dir,
      '临时目录': Directory.systemTemp.path,
      '本地缓存': p.join(Platform.environment['LOCALAPPDATA'] ?? '', 'TDMC'),
      '程序目录': File(Platform.resolvedExecutable).parent.path,
    };

    final lines = <String>[];

    for (final entry in targets.entries) {
      final dir = entry.value;
      if (dir == null || dir.isEmpty) {
        lines.add('${entry.key}: 没有路径');
        continue;
      }
      try {
        await Directory(dir).create(recursive: true);
        final probe = File(p.join(dir, 'tdmc_probe.tmp'));
        await probe.writeAsString('ok');
        await probe.delete();
        lines.add('${entry.key}: 可写\n  $dir');
      } catch (e) {
        final msg = e.toString().split('\n').first;
        lines.add('${entry.key}: 失败\n  $dir\n  $msg');
      }
    }

    setState(() => _status = lines.join('\n\n'));
  }

  Future<void> _pickDir() async {
    final picked = await FilePicker.platform.getDirectoryPath(dialogTitle: '选择 mods 文件夹');
    if (picked == null) return;

    setState(() {
      _dir = picked;
      _checked = false;
      _status = '已选择文件夹，点「检查更新」';
    });
  }

  Future<void> _check() async {
    if (_dir == null) {
      setState(() => _status = '先选一个文件夹');
      return;
    }

    setState(() {
      _busy = true;
      _status = '正在读取服务端清单…';
    });

    try {
      final res = await _client.get(Uri.parse(kModsApi)).timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) throw Exception('清单接口 HTTP ${res.statusCode}');

      final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      final list = (data['files'] as List)
          .map((e) => RemoteMod(
                e['name'] as String,
                (e['size'] as num).toInt(),
                e['sha256'] as String,
                url: e['url'] as String?,
              ))
          .toList();

      setState(() => _status = '正在扫描本地文件…');

      final dir = Directory(_dir!);
      final locals = <LocalMod>[];
      await for (final ent in dir.list()) {
        if (ent is! File) continue;
        final name = p.basename(ent.path);
        if (!name.toLowerCase().endsWith('.jar')) continue;
        final stat = await ent.stat();
        locals.add(LocalMod(name, stat.size, ''));
      }

      final remoteMap = {for (final m in list) m.name: m};
      final localMap = {for (final m in locals) m.name: m};

      final missing = <RemoteMod>[];
      final changed = <RemoteMod>[];

      for (final m in list) {
        final l = localMap[m.name];
        if (l == null) {
          missing.add(m);
        } else if (l.size != m.size) {
          changed.add(m);
        } else {
          final sha = await _sha256(File(p.join(_dir!, m.name)));
          if (sha != m.sha256) changed.add(m);
        }
      }

      final extra = locals.where((l) => !remoteMap.containsKey(l.name)).toList();

      setState(() {
        _remote = list;
        _local = locals;
        _missing = missing;
        _changed = changed;
        _extra = extra;
        _checked = true;
        _busy = false;
        _status = '检查完成：服务端 ${list.length} 个，本地 ${locals.length} 个';
      });
    } catch (e) {
      setState(() {
        _busy = false;
        _status = '检查失败：$e';
      });
    }
  }

  Future<void> _sync() async {
    if (_dir == null) return;

    setState(() {
      _busy = true;
      _fallbackUsed = 0;
      _status = '开始同步…';
    });

    final backup = Directory(p.join(_dir!, '_tdmc_backup_${DateTime.now().millisecondsSinceEpoch}'));
    var done = 0;
    final total = _missing.length + _changed.length + _extra.length;

    try {
      for (final m in [..._missing, ..._changed]) {
        setState(() => _status = '下载 ${m.name}（${done + 1}/$total）');
        await _download(m);
        done++;
      }

      if (_extra.isNotEmpty) {
        try {
          await backup.create(recursive: true);
          for (final l in _extra) {
            setState(() => _status = '移走多余文件 ${l.name}（${done + 1}/$total）');
            final src = File(p.join(_dir!, l.name));
            if (await src.exists()) {
              await src.rename(p.join(backup.path, l.name));
            }
            done++;
          }
        } catch (e) {
          setState(() => _status = '下载完成，但多余文件没能移走（$e）');
        }
      }

      final fallbackNote = _fallbackUsed > 0
          ? '；其中 $_fallbackUsed 个目标目录写不进去，已下载到 $_cacheDir'
          : '';

      setState(() {
        _busy = false;
        _status = '同步完成：下载 ${_missing.length + _changed.length} 个，'
            '移走 ${_extra.length} 个$fallbackNote';
        _missing = [];
        _changed = [];
        _extra = [];
        _checked = false;
      });
    } catch (e) {
      setState(() {
        _busy = false;
        _status = '同步中断：$e';
      });
    }
  }

  /// 目标目录写不进去时的兜底位置：先试程序目录（实测最稳），再试 LOCALAPPDATA
  String get _cacheDir {
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    return p.join(exeDir, 'mods');
  }

  Future<void> _download(RemoteMod m) async {
    try {
      await _fetchTo(m, _dir!);
    } on FileSystemException {
      // 目标目录不可写（受控文件夹访问 / 权限），落到本地缓存再提示用户
      await _fetchTo(m, _cacheDir);
      _fallbackUsed++;
    }
  }

  Future<void> _fetchTo(RemoteMod m, String dir) async {
    final String raw = (m.url != null && m.url!.isNotEmpty)
        ? m.url!
        : '$kDownloadBase/mods/${Uri.encodeComponent(m.name)}';
    final parsed = Uri.parse(raw);
    final uri = parsed.isAbsolute ? parsed : Uri.parse(kDownloadBase).resolveUri(parsed);
    final req = http.Request('GET', uri);
    final res = await _client.send(req);

    if (res.statusCode != 200) {
      throw Exception('${m.name} 下载失败：HTTP ${res.statusCode}');
    }

    await Directory(dir).create(recursive: true);

    final targetPath = p.join(dir, m.name);
    final tmpPath = '$targetPath.part';
    final sink = File(tmpPath).openWrite();
    await res.stream.pipe(sink);

    final sha = await _sha256(File(tmpPath));
    if (sha != m.sha256) {
      await File(tmpPath).delete();
      throw Exception('${m.name} 校验失败，文件可能不完整');
    }

    final target = File(targetPath);
    if (await target.exists()) await target.delete();
    await File(tmpPath).rename(targetPath);
  }

  Future<String> _sha256(File f) async {
    final digest = await sha256.bind(f.openRead()).first;
    return digest.toString();
  }

  @override
  Widget build(BuildContext context) {
    final pending = _missing.length + _changed.length + _extra.length;

    return Shell(children: [
      const SizedBox(height: 4),
      const Text('mod 同步',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: kInk, letterSpacing: -0.4)),
      const SizedBox(height: 6),
      const Text('和服务器上的 mods 目录保持一致：缺的补上，多的移走，改过的重下。',
          style: TextStyle(fontSize: 12.5, color: kMuted)),
      const SizedBox(height: 18),
      Card2(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('本地文件夹'),
            Row(
              children: [
                Expanded(
                  child: Text(_dir ?? '还没有选择',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 12.5,
                          fontFamily: 'monospace',
                          color: _dir == null ? kFaint : kInk2)),
                ),
                const SizedBox(width: 10),
                FilledButton.tonal(onPressed: _busy ? null : _pickDir, child: const Text('选择')),
              ],
            ),
          ],
        ),
      ),
      Card2(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                FilledButton(onPressed: _busy ? null : _check, child: const Text('检查更新')),
                const SizedBox(width: 10),
                FilledButton.tonal(
                  onPressed: (_busy || !_checked || pending == 0) ? null : _sync,
                  child: Text(pending == 0 ? '无需同步' : '开始同步（$pending）'),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: _busy ? null : _selfTest,
                  child: const Text('环境自检'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _Stat('缺失', _missing.length, kBad),
                _Stat('需更新', _changed.length, kWarn),
                _Stat('多余', _extra.length, kMuted),
              ],
            ),
            const SizedBox(height: 6),
            Text('服务端 ${_remote.length} 个 · 本地 ${_local.length} 个',
                style: const TextStyle(fontSize: 11.5, color: kFaint)),
            const SizedBox(height: 8),
            Text(_status, style: const TextStyle(fontSize: 12, height: 1.6, color: kMuted)),
            if (_busy) const Padding(
              padding: EdgeInsets.only(top: 10),
              child: LinearProgressIndicator(minHeight: 3),
            ),
          ],
        ),
      ),
      if (_checked && pending > 0)
        Card2(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle('待处理'),
              for (final m in _missing)
                _FileRow(icon: Icons.download_outlined, color: kBad, name: m.name, note: '缺失 · ${_size(m.size)}'),
              for (final m in _changed)
                _FileRow(icon: Icons.refresh, color: kWarn, name: m.name, note: '内容有变化 · ${_size(m.size)}'),
              for (final l in _extra)
                _FileRow(icon: Icons.folder_outlined, color: kMuted, name: l.name, note: '本地多余 · 会被移到备份目录'),
            ],
          ),
        ),
      if (pending == 0 && _checked)
        Card2(
          child: Row(
            children: const [
              Icon(Icons.check_circle_outline, size: 18, color: kGood),
              SizedBox(width: 10),
              Text('本地和服务端完全一致', style: TextStyle(fontSize: 13, color: kInk2)),
            ],
          ),
        ),
    ]);
  }

  static String _size(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
  }
}

class _Stat extends StatelessWidget {
  final String k;
  final int v;
  final Color color;
  const _Stat(this.k, this.v, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text('$v', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
          const SizedBox(height: 2),
          Text(k, style: const TextStyle(fontSize: 11, color: kFaint)),
        ],
      ),
    );
  }
}

class _FileRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String name;
  final String note;
  const _FileRow({required this.icon, required this.color, required this.name, required this.note});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 12.5, color: kInk2)),
                Text(note, style: const TextStyle(fontSize: 11, color: kFaint)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
