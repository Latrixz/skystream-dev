import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/core/extensions/base_provider.dart';
import 'package:skystream/core/extensions/provider_lookup.dart';

class _Provider implements SkyStreamProvider {
  _Provider(this.packageName, this.name);
  @override
  final String packageName;
  @override
  final String name;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  final zxc = _Provider('cs3:103f09a617/Zxcstream/ZXCStream CS', 'ZXCStream CS');
  final kiss = _Provider('cs3:103f09a617/Kisskh/Kisskh Asia', 'Kisskh Asia');
  final js = _Provider('com.x.movies', 'Movies');
  final all = [js, kiss, zxc];

  test('a source is found by its id or its name', () {
    expect(providerNamed(all, zxc.packageName), zxc);
    expect(providerNamed(all, 'Kisskh Asia'), kiss);
    expect(providerNamed(all, 'com.x.movies'), js);
    expect(providerNamed(all, null), isNull);
  });

  test("another device's id for the same source finds it here", () {
    expect(providerNamed(all, 'cs3:87155466d9/Zxcstream/ZXCStream CS'), zxc);
    expect(providerNamed(all, 'cs3:87155466d9/Other/ZXCStream CS'), isNull);
    expect(providerNamed(all, 'com.y.movies'), isNull);
  });

  test('a source that is not here is not replaced by the active one', () {
    const gone = 'cs3:87155466d9/Gimy/Gimy';
    expect(providerFor(all, gone, active: kiss), isNull);
    expect(providerFor(all, 'com.y.gone', active: kiss), kiss);
    expect(providerFor(all, null, active: kiss), kiss);
  });

  test('its name is shown without the id', () {
    expect(
      providerLabel('cs3:87155466d9/Zxcstream/ZXCStream CS'),
      'ZXCStream CS',
    );
    expect(providerLabel('Movies'), 'Movies');
  });
}
