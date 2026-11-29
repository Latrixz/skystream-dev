/// The SkyStream Dev release this build is: the release's tag without its `v`.
///
/// The package version stays upstream's (2.9.0) across our releases, so the
/// update check compares this instead. **Change it before building a release**:
/// `<upstream version>-dev.<yyyymmdd>`, with `.1`, `.2`… for another on the same
/// day. They order as versions do: dev.20261129 < dev.20261129.1 < dev.20261130.
const String appRelease = '2.9.0-dev.20261129.2';
