/// 全局常量。
library;

const String kAppName = '新概念英语学习';
const String kAppVersion = '0.2.0';

/// 资源清单默认地址：Android 模拟器访问宿主机 localhost 的别名。
/// 真机请在「离线资源管理」里改成电脑局域网地址（资源服务启动时会打印）。
const String kDefaultManifestUrl = 'http://10.0.2.2:8000/manifest.json';

const String kPrefManifestUrl = 'resource.manifestUrl';

/// 外观与字体偏好（「我的」页可切换，重启保持）。
const String kPrefThemeStyle = 'appearance.themeStyle';
const String kPrefThemeMode = 'appearance.themeMode';
const String kPrefFontChoice = 'appearance.fontChoice';

/// 本地账户昵称（无账号体系，仅保存在本机）。
const String kPrefNickname = 'profile.nickname';
const String kDefaultNickname = '本地学习者';

/// 离线资源 GitHub 镜像加速预设/自定义前缀。
const String kPrefGithubMirrorPreset = 'resource.githubMirrorPreset';
const String kPrefGithubMirrorCustom = 'resource.githubMirrorCustom';

/// 端侧 TTS（word_tts 角色）模型配置在 app_settings 中的键前缀（安装模型时由模型中心写入）。
const String kModelTtsSpecPrefix = 'model.ttsSpec.';

/// 云端同步偏好（「账号与同步」页写入；默认关闭，开启后才会上传）。
const String kPrefSyncEnabled = 'sync.enabled';
const String kPrefSyncServerUrl = 'sync.serverUrl';
const String kPrefSyncToken = 'sync.token';
const String kPrefSyncUsername = 'sync.username';
const String kPrefSyncLastRev = 'sync.lastRev';
const String kPrefSyncLastSyncAtMs = 'sync.lastSyncAtMs';
