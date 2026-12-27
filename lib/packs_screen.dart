import 'package:dio/dio.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_database.dart';
import 'device.dart';
import 'expressive.dart';
import 'languages.dart';
import 'pack_manager.dart';
import 'theme/kyedae_theme.dart';
import 'theme/shapes.dart';
import 'word_widgets.dart';

enum _Filter { all, available, installed }

const _scripts = {
  'ja': 'Kana & Kanji',
  'ko': 'Hangul',
  'ru': 'Cyrillic',
  'zh': 'Hanzi & Pinyin',
};

const _leftPebble = BorderRadius.horizontal(
    left: Radius.circular(20), right: Radius.circular(14));
const _rightPebble = BorderRadius.horizontal(
    left: Radius.circular(14), right: Radius.circular(20));
const _drop = BorderRadius.only(
  topLeft: Radius.circular(22),
  topRight: Radius.circular(22),
  bottomLeft: Radius.circular(22),
  bottomRight: Radius.circular(6),
);

String _mb(num bytes) => (bytes / 1000000).toStringAsFixed(1);

class PacksScreen extends StatefulWidget {
  final AppDatabase db;
  const PacksScreen({super.key, required this.db});
  @override
  State<PacksScreen> createState() => _PacksScreenState();
}

class _PacksScreenState extends State<PacksScreen> {
  late final PackManager _manager = PackManager(widget.db);
  Map<String, PackInfo>? _packs;
  Set<String> _installed = {};
  final Map<String, int> _sizes = {};
  final Map<String, int> _versions = {};
  String? _active, _busy, _error;
  double? _progress;
  CancelToken? _cancel;
  _Filter _filter = _Filter.all;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final installed = await widget.db.getInstalledPacks();
    if (!mounted) return;
    // Show what is on the device first, so the screen works offline.
    setState(() {
      _installed = {for (final p in installed) p.code};
      for (final p in installed) {
        _versions[p.code] = p.version;
      }
      _active = prefs.getString('active_lang');
      _error = null;
    });
    for (final code in _installed.toList()) {
      await _measure(code);
    }
    try {
      await Languages.refresh();
      final packs = await _manager.fetchManifest();
      if (mounted) setState(() => _packs = packs);
    } catch (e) {
      if (mounted) {
        debugPrint('Language list failed: $e');
        setState(() => _error =
            'You are offline. Installed languages still work. Connect to the '
            'internet to get more.');
      }
    }
  }

  Future<void> _measure(String code) async {
    final bytes = await _manager.installedBytes(code);
    if (mounted) setState(() => _sizes[code] = bytes);
  }

  Future<void> _use(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('active_lang', code);
    if (mounted) setState(() => _active = code);
  }

  bool _hasUpdate(String code) =>
      _installed.contains(code) &&
      (_packs?[code]?.version ?? 0) > (_versions[code] ?? 0);

  /// Installs a new pack, or updates one in place. Review progress is stored
  /// separately and is never touched.
  Future<void> _download(PackInfo pack) async {
    final updating = _installed.contains(pack.code);
    final token = CancelToken();
    setState(() {
      _busy = pack.code;
      _progress = 0;
      _cancel = token;
    });
    try {
      await _manager.installPack(
        pack,
        cancelToken: token,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
        // Verifying and unzipping have no percentage.
        onStatus: (s) {
          if (mounted && !s.startsWith('Downloading')) {
            setState(() => _progress = null);
          }
        },
      );
      // Updating a pack should not switch the language being studied.
      if (!updating) await _use(pack.code);
      _installed.add(pack.code);
      _versions[pack.code] = pack.version;
      await _measure(pack.code);
      if (updating && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('${Languages.name(pack.code)} updated. '
                'Your progress is kept.')));
      }
    } catch (e) {
      final cancelled = e is DioException && CancelToken.isCancel(e);
      if (!cancelled && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(
                content: Text('Download failed. Check your connection.')));
      }
    }
    if (mounted) setState(() => _busy = null);
  }

  Future<void> _delete(String code) async {
    final name = Languages.name(code);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete $name?'),
        content: const Text(
            'Its words, audio and your learning progress will be removed. '
            'This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: buzz(() => Navigator.pop(context, false)),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: buzz(() => Navigator.pop(context, true)),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await _manager.uninstallPack(code);
      _installed.remove(code);
      _sizes.remove(code);
      if (_active == code) {
        if (_installed.isNotEmpty) {
          await _use(_installed.first);
        } else {
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('active_lang');
          _active = null;
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Delete failed: $e')));
      }
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final text = Theme.of(context).textTheme;
    final all = {...?_packs?.keys, ..._installed}.toList()
      ..sort((a, b) => Languages.name(a).compareTo(Languages.name(b)));
    final query = _query.trim().toLowerCase();
    final shown = [
      for (final code in all)
        if ((_filter == _Filter.all ||
                _installed.contains(code) == (_filter == _Filter.installed)) &&
            '$code ${Languages.name(code)} ${_scripts[code] ?? 'Latin'}'
                .toLowerCase()
                .contains(query))
          code
    ];
    final panel = cardFill(context, c.surfaceContainerHigh);
    final loading = _packs == null && _error == null;
    final skeleton = loading && _filter != _Filter.installed && query.isEmpty;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 20, 20, 12),
            child: Row(children: [
              IconButton(
                tooltip: 'Back',
                iconSize: 20,
                style: IconButton.styleFrom(
                    shape: Shapes.clover, fixedSize: const Size(44, 44)),
                color: c.onSurfaceVariant,
                onPressed: buzz(() => Navigator.of(context).pop()),
                icon: const Icon(Symbols.arrow_back),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Language Packs',
                    style: text.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ),
            ]),
          ),
          Expanded(
            child: ListView(
                padding: EdgeInsets.fromLTRB(
                    20, 8, 20, 48 + MediaQuery.paddingOf(context).bottom),
                children: [
                  TextField(
                    onChanged: (v) => setState(() => _query = v),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search languages or scripts',
                      hintStyle: text.bodyMedium
                          ?.copyWith(color: c.onSurfaceVariant),
                      prefixIcon: const Icon(Symbols.search, size: 18),
                      filled: true,
                      fillColor: dark
                          ? c.surfaceContainerHighest
                          : c.surfaceContainerLowest,
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(32),
                          borderSide: cardSide(context)),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(32),
                          borderSide: cardSide(context)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                        color: panel, borderRadius: Shapes.leaf),
                    child: Row(children: [
                      _tab('All', _Filter.all, _leftPebble),
                      const SizedBox(width: 6),
                      _tab('Available', _Filter.available, Shapes.leaf),
                      const SizedBox(width: 6),
                      _tab('Installed', _Filter.installed, _rightPebble),
                    ]),
                  ),
                  const SizedBox(height: 24),
                  _storage(loading ? null : all.length),
                  const SizedBox(height: 24),
                  if (_error != null) ...[
                    Text(_error!),
                    TextButton(
                        onPressed: buzz(_load), child: const Text('Try again')),
                    const SizedBox(height: 12),
                  ],
                  if (shown.isNotEmpty || skeleton)
                    Material(
                      color: panel,
                      borderRadius: Shapes.leaf,
                      clipBehavior: Clip.antiAlias,
                      child: Column(children: [
                        for (final (i, code) in shown.indexed) ...[
                          if (i > 0)
                            Divider(
                                height: 1,
                                color:
                                    c.outlineVariant.withValues(alpha: .25)),
                          _row(code, all.indexOf(code)),
                        ],
                        if (skeleton) const _LoadingRows(),
                      ]),
                    )
                  else if (!loading && all.isNotEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                          child: Text('No language packs match your filter.')),
                    ),
                ]),
          ),
        ]),
      ),
    );
  }

  Widget _tab(String label, _Filter filter, BorderRadius shape) {
    final c = Theme.of(context).colorScheme;
    final selected = _filter == filter;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: buzz(() => setState(() => _filter = filter)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: selected ? c.primary : c.primary.withValues(alpha: 0),
                borderRadius: shape),
            child: Text(label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: selected ? c.onPrimary : c.onSurfaceVariant)),
          ),
        ),
      ),
    );
  }

  /// [available] is null while the language list is still loading.
  Widget _storage(int? available) {
    final c = Theme.of(context).colorScheme;
    final on = c.onTertiaryContainer;
    final bytes = _sizes.values.fold(0, (a, b) => a + b);
    final count = _installed.length;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: c.tertiaryContainer, borderRadius: Shapes.leaf),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text('OFFLINE STORAGE', style: mono(on))),
          Text('${_mb(bytes)} MB · $count ${count == 1 ? 'PACK' : 'PACKS'}',
              style: mono(on, 14)),
        ]),
        const SizedBox(height: 12),
        // Share of the available languages that are installed.
        LinearProgressIndicator(
          value: available == null || available == 0 ? 0 : count / available,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
          color: on,
          backgroundColor: on.withValues(alpha: .2),
        ),
        const SizedBox(height: 12),
        Text('850 Basic English words, phonetics & examples stored locally.',
            style:
                Theme.of(context).textTheme.bodySmall?.copyWith(color: on)),
      ]),
    );
  }

  Widget _row(String code, int index) {
    final c = Theme.of(context).colorScheme;
    final script = _scripts[code] ?? 'Latin';
    final total = _packs?[code]?.sizeBytes;
    final onDisk = _sizes[code];
    var detail = script;
    if (_busy == code && total != null && _progress != null) {
      detail = '$script · ${_mb(total * _progress!)} / ${_mb(total)} MB';
    } else if (_hasUpdate(code)) {
      detail = '$script · Update available';
    } else if (_installed.contains(code) && onDisk != null) {
      detail = '$script · ${_mb(onDisk)} MB';
    } else if (total != null) {
      detail = '$script · ${_mb(total)} MB';
    }
    return Padding(
      key: ValueKey(code),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(children: [
        SizedBox(
          width: 34,
          child: Text(code.toUpperCase(),
              style: mono(
                  // Green when installed, red when not.
                  _installed.contains(code)
                      ? (Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF60DE95)
                          : const Color(0xFF006D3E))
                      : (Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFFFC7B89)
                          : const Color(0xFFA43848)),
                  20)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(Languages.name(code),
                style: const TextStyle(
                    fontFamily: KyedaeTheme.display,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            Text(detail, style: mono(c.onSurfaceVariant)),
          ]),
        ),
        const SizedBox(width: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOutBack,
          transitionBuilder: (child, a) =>
              ScaleTransition(scale: a, child: child),
          child: _action(code),
        ),
        if (_installed.contains(code) && _busy != code) ...[
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Delete ${Languages.name(code)}',
            style: IconButton.styleFrom(
                backgroundColor: c.surfaceContainerHighest,
                foregroundColor: c.onSurfaceVariant,
                shape: Shapes.clover),
            onPressed: buzz(() => _delete(code)),
            icon: const Icon(Symbols.delete, size: 20),
          ),
        ],
      ]),
    );
  }

  Widget _action(String code) {
    final c = Theme.of(context).colorScheme;
    final label = Theme.of(context).textTheme.labelMedium;

    if (_busy == code) {
      final progress = _progress;
      return SizedBox.square(
        key: const ValueKey('busy'),
        dimension: 48,
        child: progress == null
            ? const Loader(size: 36)
            : Stack(alignment: Alignment.center, children: [
                Wavy(progress, ring: true),
                IconButton(
                  tooltip: 'Cancel download',
                  onPressed: buzz(() => _cancel?.cancel()),
                  color: c.primary,
                  icon: const Icon(Symbols.close, size: 16),
                ),
              ]),
      );
    }

    if (_installed.contains(code) && !_hasUpdate(code)) {
      final on = c.onTertiaryContainer;
      final active = code == _active;
      return Material(
        key: const ValueKey('ready'),
        color: c.tertiaryContainer,
        borderRadius: _rightPebble,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: buzz(active ? null : () => _use(code)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 28,
                height: 28,
                decoration: ShapeDecoration(
                    color: on.withValues(alpha: .15), shape: Shapes.clover),
                child: Icon(Symbols.check, size: 16, color: on),
              ),
              const SizedBox(width: 8),
              Text(active ? 'In use' : 'Ready',
                  style: label?.copyWith(color: on)),
            ]),
          ),
        ),
      );
    }

    return FilledButton(
      key: ValueKey(_hasUpdate(code) ? 'update' : 'get'),
      style: FilledButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.fromLTRB(6, 0, 16, 0),
          shape: const RoundedRectangleBorder(borderRadius: _drop)),
      onPressed: buzz(_busy == null ? () => _download(_packs![code]!) : null),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 32,
          height: 32,
          decoration: ShapeDecoration(
              color: c.onPrimary.withValues(alpha: .15), shape: Shapes.burst),
          child: const Icon(Symbols.download, size: 18),
        ),
        const SizedBox(width: 8),
        Text(_hasUpdate(code) ? 'Update' : 'Get'),
      ]),
    );
  }
}

/// Pulsing placeholder rows shown while the language list downloads.
class _LoadingRows extends StatefulWidget {
  const _LoadingRows();
  @override
  State<_LoadingRows> createState() => _LoadingRowsState();
}

class _LoadingRowsState extends State<_LoadingRows>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface.withValues(alpha: .1);
    Widget bar(double width, double height) => Container(
          width: width,
          height: height,
          decoration:
              ShapeDecoration(color: color, shape: const StadiumBorder()),
        );
    return Semantics(
      label: 'Loading languages',
      child: FadeTransition(
        opacity: Tween(begin: .4, end: 1.0).animate(
            CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
        child: Column(children: [
          for (var i = 0; i < 3; i++)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Row(children: [
                bar(30, 18),
                const SizedBox(width: 16),
                Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      bar(96, 12),
                      const SizedBox(height: 8),
                      bar(128, 9),
                    ]),
                const Spacer(),
                bar(76, 40),
              ]),
            ),
        ]),
      ),
    );
  }
}
