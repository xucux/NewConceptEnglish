/// 全局常量。
library;

const String kAppName = '新概念英语学习';
const String kAppVersion = '0.3.1';

/// 资源清单默认地址：GitHub 仓库 raw 直链（默认发布通道，公开仓库匿名可下）。
/// 由 tools/publish_resources.py 发布到 resources-v* Release 后，
/// 将清单提交到仓库 resource-manifest/ 目录生成。
/// 用户可在「离线资源管理」页自行改成本地资源服务等其他地址。
const String kDefaultManifestUrl =
    'https://raw.githubusercontent.com/xucux/NewConceptEnglish/main/resource-manifest/manifest.json';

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
