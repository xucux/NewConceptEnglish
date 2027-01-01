"""OpenAI 兼容 LLM 客户端（默认 DeepSeek），仅依赖标准库 urllib。

配置（环境变量优先于 `.env` 文件；按顺序读取 `<repo>/.env`、`tools/.env`）：
- DEEPSEEK_API_KEY      必填（只存在构建机，不进 App / 不进仓库）
- DEEPSEEK_BASE_URL     默认 https://api.deepseek.com
- DEEPSEEK_MODEL        默认 deepseek-v4.1-flash（以控制台实际模型 ID 为准，可改）
- DEEPSEEK_TIMEOUT_S    默认 60
- DEEPSEEK_MAX_RETRIES  默认 3（仅对 429/5xx/网络错误退避重试）

稳健性：`response_format={"type":"json_object"}` 不被支持（400）时自动降级为纯文本 +
JSON 提取；模型输出可能带 ```json 代码块或前后说明文字，`extract_json` 做兜底解析。
"""

from __future__ import annotations

import json
import os
import re
import socket
import time
import urllib.error
import urllib.request
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Callable, Mapping

DEFAULT_BASE_URL = "https://api.deepseek.com"
DEFAULT_MODEL = "deepseek-v4.1-flash"
DEFAULT_TIMEOUT_S = 60.0
DEFAULT_MAX_RETRIES = 3
RETRYABLE_STATUS = {408, 409, 429, 500, 502, 503, 504}

_REPO_ROOT = Path(__file__).resolve().parents[3]


class LlmConfigError(Exception):
    """缺少配置（如 DEEPSEEK_API_KEY）。"""


class LlmError(Exception):
    """LLM 调用/解析错误基类。"""


class LlmHttpError(LlmError):
    def __init__(self, status: int, body: str):
        self.status = status
        self.body = body
        super().__init__(f"HTTP {status}: {body[:300]}")


class LlmNetworkError(LlmError):
    pass


def default_env_files() -> list[Path]:
    return [_REPO_ROOT / ".env", _REPO_ROOT / "tools" / ".env"]


def read_dotenv(path: str | Path) -> dict[str, str]:
    """极简 .env 解析：KEY=VALUE，支持 export 前缀、引号与 # 注释。"""
    p = Path(path)
    out: dict[str, str] = {}
    if not p.exists():
        return out
    for raw_line in p.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#"):
            continue
        if line.startswith("export "):
            line = line[len("export ") :].strip()
        if "=" not in line:
            continue
        key, value = line.split("=", 1)
        key = key.strip()
        value = value.strip()
        if len(value) >= 2 and value[0] == value[-1] and value[0] in ("'", '"'):
            value = value[1:-1]
        else:
            # 去掉未加引号值后面的行内注释
            hash_idx = value.find(" #")
            if hash_idx >= 0:
                value = value[:hash_idx].strip()
        if key:
            out[key] = value
    return out


def resolve_llm_env(
    env_files: list[Path] | None = None,
    environ: Mapping[str, str] | None = None,
) -> dict[str, str]:
    """合并 .env 与进程环境变量（环境变量优先），只保留 DEEPSEEK_ 前缀键。"""
    merged: dict[str, str] = {}
    for path in env_files if env_files is not None else default_env_files():
        for key, value in read_dotenv(path).items():
            if key.startswith("DEEPSEEK_"):
                merged[key] = value
    env = os.environ if environ is None else environ
    for key, value in env.items():
        if key.startswith("DEEPSEEK_") and value:
            merged[key] = value
    return merged


@dataclass(frozen=True)
class LlmConfig:
    api_key: str
    base_url: str = DEFAULT_BASE_URL
    model: str = DEFAULT_MODEL
    timeout_s: float = DEFAULT_TIMEOUT_S
    max_retries: int = DEFAULT_MAX_RETRIES
    temperature: float = 0.2

    @property
    def chat_url(self) -> str:
        base = self.base_url.strip().rstrip("/")
        if base.endswith("/chat/completions"):
            return base
        return f"{base}/chat/completions"

    @classmethod
    def from_env(
        cls,
        env_files: list[Path] | None = None,
        environ: Mapping[str, str] | None = None,
    ) -> "LlmConfig":
        env = resolve_llm_env(env_files, environ)
        api_key = (env.get("DEEPSEEK_API_KEY") or "").strip()
        if not api_key:
            raise LlmConfigError(
                "缺少 DEEPSEEK_API_KEY：请在 tools/.env 或仓库根目录 .env 配置"
            )
        try:
            timeout_s = float(env.get("DEEPSEEK_TIMEOUT_S") or DEFAULT_TIMEOUT_S)
        except ValueError:
            timeout_s = DEFAULT_TIMEOUT_S
        try:
            max_retries = int(env.get("DEEPSEEK_MAX_RETRIES") or DEFAULT_MAX_RETRIES)
        except ValueError:
            max_retries = DEFAULT_MAX_RETRIES
        return cls(
            api_key=api_key,
            base_url=(env.get("DEEPSEEK_BASE_URL") or DEFAULT_BASE_URL).strip(),
            model=(env.get("DEEPSEEK_MODEL") or DEFAULT_MODEL).strip(),
            timeout_s=timeout_s,
            max_retries=max(0, max_retries),
        )


def is_llm_configured(
    env_files: list[Path] | None = None,
    environ: Mapping[str, str] | None = None,
) -> bool:
    return bool((resolve_llm_env(env_files, environ).get("DEEPSEEK_API_KEY") or "").strip())


@dataclass
class LlmResponse:
    content: str
    model: str
    usage: dict[str, int] = field(default_factory=dict)
    attempts: int = 1
    used_json_mode: bool = True
    finish_reason: str | None = None


def extract_json(text: str) -> Any:
    """从模型输出提取 JSON：支持纯 JSON、```json 代码块、前后有说明文字。"""
    if not isinstance(text, str) or not text.strip():
        raise LlmError("模型返回内容为空")
    s = text.strip()
    fenced = re.search(r"```(?:json)?\s*(.*?)```", s, flags=re.DOTALL | re.IGNORECASE)
    if fenced:
        candidate = fenced.group(1).strip()
        try:
            return json.loads(candidate)
        except json.JSONDecodeError:
            pass
    try:
        return json.loads(s)
    except json.JSONDecodeError:
        pass
    start = s.find("{")
    end = s.rfind("}")
    if start >= 0 and end > start:
        try:
            return json.loads(s[start : end + 1])
        except json.JSONDecodeError:
            pass
    start_arr = s.find("[")
    end_arr = s.rfind("]")
    if start_arr >= 0 and end_arr > start_arr:
        try:
            return json.loads(s[start_arr : end_arr + 1])
        except json.JSONDecodeError:
            pass
    raise LlmError(f"无法从模型输出解析 JSON：{s[:200]!r}")


def _normalize_usage(raw: Any) -> dict[str, int]:
    if not isinstance(raw, dict):
        return {}
    out: dict[str, int] = {}
    for key in ("prompt_tokens", "completion_tokens", "total_tokens"):
        value = raw.get(key)
        if isinstance(value, int):
            out[key] = value
    return out


class LlmClient:
    """OpenAI 兼容 `POST {base}/chat/completions` 客户端。"""

    def __init__(
        self,
        config: LlmConfig,
        *,
        opener: Callable[..., Any] | None = None,
        sleep: Callable[[float], None] = time.sleep,
    ):
        self.config = config
        self._opener = opener or urllib.request.urlopen
        self._sleep = sleep

    def _post_once(self, payload: dict) -> dict:
        data = json.dumps(payload).encode("utf-8")
        request = urllib.request.Request(
            self.config.chat_url,
            data=data,
            method="POST",
            headers={
                "Content-Type": "application/json",
                "Authorization": f"Bearer {self.config.api_key}",
            },
        )
        try:
            with self._opener(request, timeout=self.config.timeout_s) as resp:
                body = resp.read().decode("utf-8", errors="replace")
        except urllib.error.HTTPError as exc:
            err_body = ""
            try:
                err_body = exc.read().decode("utf-8", errors="replace")
            except Exception:  # pragma: no cover - 读取错误体失败时忽略
                pass
            raise LlmHttpError(exc.code, err_body) from exc
        except (urllib.error.URLError, socket.timeout, TimeoutError, OSError) as exc:
            raise LlmNetworkError(f"网络错误：{exc}") from exc
        try:
            parsed = json.loads(body)
        except json.JSONDecodeError as exc:
            raise LlmError(f"响应不是 JSON：{body[:200]!r}") from exc
        if not isinstance(parsed, dict):
            raise LlmError("响应 JSON 不是对象")
        if parsed.get("error"):
            raise LlmError(f"服务端错误：{parsed.get('error')}")
        return parsed

    def chat(
        self,
        messages: list[dict[str, str]],
        *,
        max_tokens: int = 4096,
        temperature: float | None = None,
        json_mode: bool = True,
    ) -> LlmResponse:
        payload: dict[str, Any] = {
            "model": self.config.model,
            "messages": messages,
            "temperature": self.config.temperature if temperature is None else temperature,
            "max_tokens": max_tokens,
        }
        if json_mode:
            payload["response_format"] = {"type": "json_object"}

        max_attempts = self.config.max_retries + 1
        # 额外的 response_format 降级尝试不计入重试次数
        json_mode_downgrades = 0
        attempt = 0
        last_error: Exception | None = None
        while attempt < max_attempts:
            attempt += 1
            try:
                parsed = self._post_once(payload)
                choices = parsed.get("choices")
                if not isinstance(choices, list) or not choices:
                    raise LlmError("响应缺少 choices")
                message = choices[0].get("message") or {}
                content = message.get("content")
                if not isinstance(content, str):
                    raise LlmError("响应 content 不是字符串")
                return LlmResponse(
                    content=content,
                    model=str(parsed.get("model") or self.config.model),
                    usage=_normalize_usage(parsed.get("usage")),
                    attempts=attempt,
                    used_json_mode=json_mode,
                    finish_reason=choices[0].get("finish_reason"),
                )
            except LlmHttpError as exc:
                last_error = exc
                if (
                    exc.status == 400
                    and json_mode
                    and json_mode_downgrades < 1
                    and "response_format" in (exc.body or "").lower()
                ):
                    json_mode = False
                    json_mode_downgrades += 1
                    payload.pop("response_format", None)
                    continue
                if exc.status in RETRYABLE_STATUS and attempt < max_attempts:
                    self._sleep(self._backoff(attempt))
                    continue
                raise
            except (LlmNetworkError, LlmError) as exc:
                last_error = exc
                if isinstance(exc, LlmError) and not isinstance(exc, LlmNetworkError):
                    raise
                if attempt < max_attempts:
                    self._sleep(self._backoff(attempt))
                    continue
                raise
        raise last_error or LlmError("LLM 调用失败")

    @staticmethod
    def _backoff(attempt: int) -> float:
        return min(8.0, 1.5 * (2 ** (attempt - 1)))

    def chat_json(
        self,
        messages: list[dict[str, str]],
        *,
        max_tokens: int = 4096,
        temperature: float | None = None,
    ) -> tuple[Any, LlmResponse]:
        resp = self.chat(messages, max_tokens=max_tokens, temperature=temperature)
        return extract_json(resp.content), resp
