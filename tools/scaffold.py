#!/usr/bin/env python3
"""
Reading App Scaffold CLI.

Generates standardized code modules (FastAPI backend + Flutter frontend).
Mason-style, but pure Python, zero external deps.

Usage:
    python scaffold.py                              # interactive
    python scaffold.py create <type> <name>         # non-interactive
    python scaffold.py create article_module essay  # example
    python scaffold.py list                        # list all templates
"""
from __future__ import annotations
import argparse
import os
import sys
import textwrap
from pathlib import Path
from typing import Any

# 项目根目录（reading_app/）—— 模板路径相对这里写
ROOT = Path(__file__).resolve().parent.parent
TEMPLATES = ROOT / "tools" / "templates"

# ---------- 模板注册表 ----------
TEMPLATE_REGISTRY: dict[str, dict[str, Any]] = {
    "article_module": {
        "label": "阅读文章完整模块（含后端 + 前端）",
        "use_case": "新增一种文章类型（essay/news/story/...）",
        "files": [
            ("backend/router.py.j2", "app/api/{snake}.py"),
            ("backend/service.py.j2", "app/services/{snake}_service.py"),
            ("backend/repo.py.j2", "app/repositories/{snake}_repo.py"),
            ("backend/schema.py.j2", "app/schemas/{snake}.py"),
            ("backend/model.py.j2", "app/models/{snake}.py"),
            ("frontend/page.dart.j2", "lib/features/{snake}/view/{snake}_page.dart"),
            ("frontend/cubit.dart.j2", "lib/features/{snake}/cubit/{snake}_cubit.dart"),
            ("frontend/state.dart.j2", "lib/features/{snake}/cubit/{snake}_state.dart"),
            ("frontend/repo.dart.j2", "lib/repositories/{snake}_repository.dart"),
        ],
        "after_create": [
            ("app/api/__init__.py", "from app.api.{snake} import router as {snake}_router\n"),
        ],
    },
    "vocab_card": {
        "label": "生词卡片组件（Flutter widget）",
        "use_case": "生词展示卡片（不同风格：列表/网格/详情弹窗）",
        "files": [
            ("frontend/widget.dart.j2", "lib/widgets/vocab_{snake}_card.dart"),
        ],
    },
    "api_module": {
        "label": "API 路由模块（仅后端）",
        "use_case": "纯后端接口（不涉及前端 UI）",
        "files": [
            ("backend/router.py.j2", "app/api/{snake}.py"),
            ("backend/service.py.j2", "app/services/{snake}_service.py"),
            ("backend/repo.py.j2", "app/repositories/{snake}_repo.py"),
            ("backend/schema.py.j2", "app/schemas/{snake}.py"),
        ],
        "after_create": [
            ("app/api/__init__.py", "from app.api.{snake} import router as {snake}_router\n"),
        ],
    },
    "feature_module": {
        "label": "Flutter feature 目录（仅前端）",
        "use_case": "新增 Flutter 业务模块（页面 + 状态 + 仓储）",
        "files": [
            ("frontend/page.dart.j2", "lib/features/{snake}/view/{snake}_page.dart"),
            ("frontend/cubit.dart.j2", "lib/features/{snake}/cubit/{snake}_cubit.dart"),
            ("frontend/state.dart.j2", "lib/features/{snake}/cubit/{snake}_state.dart"),
            ("frontend/repo.dart.j2", "lib/repositories/{snake}_repository.dart"),
        ],
    },
}


# ---------- 工具函数 ----------
def to_snake(name: str) -> str:
    """CamelCase → snake_case: EssayList → essay_list"""
    out = []
    for i, c in enumerate(name):
        if c.isupper() and i > 0 and not name[i - 1].isupper():
            out.append("_")
        out.append(c.lower())
    return "".join(out)


def to_camel(name: str) -> str:
    """essay_list → EssayList"""
    return "".join(p.capitalize() for p in name.split("_"))


def render_template(content: str, name: str) -> str:
    """简单 {{var}} 模板渲染。"""
    snake = to_snake(name)
    camel = to_camel(name)
    return (
        content
        .replace("{{name}}", name)
        .replace("{{snake}}", snake)
        .replace("{{camel}}", camel)
        .replace("{{ClassName}}", camel)
        .replace("{{className}}", snake)
    )


def write_file(rel_path: str, content: str) -> None:
    """写入文件（自动创建目录）。路径相对项目根。"""
    full = ROOT / rel_path
    full.parent.mkdir(parents=True, exist_ok=True)
    full.write_text(content, encoding="utf-8")
    print(f"  ✓ {rel_path}")


def append_to_file(rel_path: str, content: str) -> None:
    """向文件末尾追加内容（如果还不存在）。"""
    full = ROOT / rel_path
    full.parent.mkdir(parents=True, exist_ok=True)
    if full.exists() and content.strip() in full.read_text(encoding="utf-8"):
        return
    mode = "a" if full.exists() else "w"
    with full.open(mode, encoding="utf-8") as f:
        f.write(content)
    action = "appended" if mode == "a" else "created"
    print(f"  ✓ {rel_path} ({action})")


def append_router(path: str) -> None:
    """在 app/api/__init__.py 注册新路由。"""
    append_to_file(path, f"from app.api.{{snake}} import router as {{snake}}_router\n")


# ---------- 核心命令 ----------
def cmd_create(template: str, name: str) -> None:
    if template not in TEMPLATE_REGISTRY:
        print(f"[error] unknown template: {template}")
        print(f"可用模板: {', '.join(TEMPLATE_REGISTRY)}")
        sys.exit(1)

    if not name or not name.replace("_", "").isalnum():
        print("[error] name must be a-z, 0-9, _")
        sys.exit(1)

    spec = TEMPLATE_REGISTRY[template]
    print(f"\n[>>] create {template}: {name}")
    print(f"     use case: {spec['use_case']}\n")

    for tpl_subpath, dest_pattern in spec["files"]:
        tpl_path = TEMPLATES / template / tpl_subpath
        if not tpl_path.exists():
            print(f"  [warn] template file missing: {tpl_path}")
            continue
        dest_rel = dest_pattern.replace("{snake}", to_snake(name)).replace("{camel}", to_camel(name))
        content = render_template(tpl_path.read_text(encoding="utf-8"), name)
        write_file(dest_rel, content)

    # 自动注册
    for reg_path_tpl, reg_text_tpl in spec.get("after_create", []):
        reg_path = reg_path_tpl.replace("{snake}", to_snake(name))
        reg_text = reg_text_tpl.replace("{snake}", to_snake(name)).replace("{camel}", to_camel(name))
        append_to_file(reg_path, reg_text)

    print(f"\n[OK] done")
    print(f"   1. cd reading_app && flutter pub get")
    print(f"   2. cd reading-backend && pip install -r requirements.txt  # 如有新依赖")
    print(f"   3. restart backend + flutter run\n")


def cmd_list() -> None:
    print("Available templates:\n")
    for i, (name, spec) in enumerate(TEMPLATE_REGISTRY.items(), 1):
        print(f"  [{i}] {name}")
        print(f"      {spec['label']}")
        print(f"      use case: {spec['use_case']}")
        files = ", ".join(p.split("/")[-1].replace(".j2", "") for p, _ in spec["files"])
        print(f"      files:    {files}\n")


def interactive() -> None:
    print("\n" + "=" * 60)
    print("  Reading App Scaffold (interactive)")
    print("=" * 60)
    cmd_list()

    # 用纯英文 prompt + 数字选择（避免 git bash 中文乱码）
    keys = list(TEMPLATE_REGISTRY.keys())
    while True:
        try:
            choice = input(
                f"\nSelect template [1-{len(keys)}] or name (q to quit): "
            ).strip()
        except (EOFError, KeyboardInterrupt):
            print("\n[cancelled]")
            return

        if not choice:
            continue
        if choice.lower() in ("q", "quit", "exit"):
            print("[bye]")
            return

        # 数字 → 索引
        if choice.isdigit():
            i = int(choice) - 1
            if 0 <= i < len(keys):
                tpl = keys[i]
            else:
                print(f"  out of range, valid: 1-{len(keys)}")
                continue
        # 名字 → 直接匹配
        elif choice in TEMPLATE_REGISTRY:
            tpl = choice
        else:
            print(f"  unknown: {choice}. use number 1-{len(keys)} or: {', '.join(keys)}")
            continue

        # 输入模块名（默认是模板名简化版）
        spec = TEMPLATE_REGISTRY[tpl]
        default_name = tpl.replace("_module", "")
        try:
            raw = input(
                f"  module name (snake_case) [default: {default_name}]: "
            ).strip()
        except EOFError:
            raw = ""
        name = raw or default_name
        if not name.replace("_", "").isalnum():
            print(f"  invalid name (only a-z, 0-9, _): {name}")
            continue

        try:
            cmd_create(tpl, name)
        except Exception as e:
            print(f"[error] create failed: {e}")
            import traceback
            traceback.print_exc()
            sys.exit(1)
        break


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Reading App Scaffold - generate standardized code modules",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=textwrap.dedent("""\
            Examples:
              python scaffold.py list                     # list all templates
              python scaffold.py create article_module essay
              python scaffold.py create vocab_card flip
              python scaffold.py create api_module annotation
              python scaffold.py create feature_module notes
              python scaffold.py -i                       # interactive (needs tty: git bash on Windows)
        """),
    )
    parser.add_argument(
        "-i", "--interactive",
        action="store_true",
        help="run interactive mode (requires a tty, e.g. git bash on Windows)",
    )

    subparsers = parser.add_subparsers(dest="command")

    sub_create = subparsers.add_parser("create", help="create module (non-interactive)")
    sub_create.add_argument("template", choices=list(TEMPLATE_REGISTRY))
    sub_create.add_argument("name", help="module name (snake_case)")

    subparsers.add_parser("list", help="list all templates")

    args = parser.parse_args()

    if args.command == "create":
        cmd_create(args.template, args.name)
    elif args.command == "list":
        cmd_list()
    elif args.interactive:
        interactive()
    else:
        # 默认：列模板 + 提示用法（避免 input() 在 PowerShell 下 EOF）
        cmd_list()
        print("\nTip:")
        print("  - To create, use: python scaffold.py create <template> <name>")
        print("  - For interactive mode, use: python scaffold.py -i  (requires git bash on Windows)")


if __name__ == "__main__":
    main()
