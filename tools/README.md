# Reading App 脚手架

快速生成标准化的代码模块（FastAPI 后端 + Flutter 前端）。Mason 风格，但用纯 Python 实现，无外部依赖。

## 用法

### 3 种模式

#### 1. 默认（列模板 + 提示）—— 推荐 PowerShell / CI

```powershell
cd reading_app
python tools/scaffold.py
```

只打印模板列表 + 提示用法，**不进入交互模式**（避免 PowerShell stdin EOF 问题）。

#### 2. 交互式 —— 需要 tty（git bash on Windows）

```bash
cd reading_app
python tools/scaffold.py -i
```

按提示选择模板编号 + 输入模块名（默认有值，回车即可）。

> **Git Bash on Windows 注意**：所有 prompt 都是英文避免中文乱码。模板列表的描述保留中文以便辨识。

#### 3. 参数式 —— CI 友好 / 跨平台

```powershell
python tools/scaffold.py list                              # 列出所有模板
python tools/scaffold.py create article_module essay
python tools/scaffold.py create vocab_card flip
python scaffold.py create api_module annotation
python scaffold.py create feature_module notes
```

### 非交互式（CI 友好）

```powershell
# 完整模块（含后端 + 前端）
python tools/scaffold.py create article_module essay

# 仅生词卡片组件
python tools/scaffold.py create vocab_card flip

# 仅后端 API 路由
python tools/scaffold.py create api_module annotation

# 仅 Flutter feature 目录
python tools/scaffold.py create feature_module notes
```

### 列出所有模板

```powershell
python tools/scaffold.py list
```

---

## 4 类模板

### 1. `article_module` — 完整阅读文章模块

适用：新增一种文章类型（如 essay / news / story）

生成：
- **后端** (5 文件)：
  - `backend/app/models/{snake}.py` — SQLAlchemy 模型
  - `backend/app/schemas/{snake}.py` — Pydantic schemas
  - `backend/app/repositories/{snake}_repo.py` — 仓储
  - `backend/app/services/{snake}_service.py` — 服务层
  - `backend/app/api/{snake}.py` — FastAPI 路由（list/get/create）
  - 自动注册到 `app/api/__init__.py`
- **前端** (4 文件)：
  - `frontend/lib/features/{snake}/view/{snake}_page.dart` — 列表页
  - `frontend/lib/features/{snake}/cubit/{snake}_cubit.dart` — 业务逻辑
  - `frontend/lib/features/{snake}/cubit/{snake}_state.dart` — 状态
  - `frontend/lib/repositories/{snake}_repository.dart` — 仓储

**生成的代码已可用**（list/get/create 端点全通）。

**必须手动做**：
1. 在 `app/dependencies.py` 加 `get_{snake}_service` 工厂（参考现有 `get_article_service`）
2. 在 `app/database.py` 的 `_create_tables()` 里 import 新模型（如果用 `Base.metadata.create_all`）
3. 跑 `alembic revision --autogenerate` 生成迁移（如果用 alembic）

### 2. `vocab_card` — 生词卡片 Flutter 组件

适用：生词展示卡（不同风格：列表/网格/详情弹窗）

生成：
- `frontend/lib/widgets/vocab_{snake}_card.dart`

**特性**：
- `compact: true` → 小尺寸（网格用）
- `compact: false` → 完整（word + definition + context）
- 支持 `onTap` 回调

### 3. `api_module` — 纯后端 API 路由

适用：仅后端接口（无前端 UI）

生成：4 个 stub 文件（model / schema / repo / service / router），router 有 list/get 占位

### 4. `feature_module` — Flutter feature 目录

适用：仅前端业务模块

生成：4 个前端文件（同 article_module 的 frontend 4 个）

---

## 模板变量

| 占位符 | 含义 | 例 (`name=essay`) |
|---|---|---|
| `{{name}}` | 原始名 | `essay` |
| `{{snake}}` | snake_case | `essay` |
| `{{camel}}` | CamelCase | `Essay` |
| `{{ClassName}}` | 同 {{camel}} | `Essay` |

---

## 设计原则

1. **代码即可用**：生成的代码不是空壳，导入即可跑（待补 dependencies 即可）
2. **不破坏现有结构**：用 `append_to_file` 增量写 `app/api/__init__.py`
3. **不引入 Python 模板引擎依赖**：用 `str.replace` 而非 jinja2
4. **驼峰/蛇形自动转换**：传 `essay` 自动产出 `Essay` / `essay`

---

## 扩展：自定义模板

1. 在 `tools/templates/` 下新建文件夹（如 `tools/templates/my_template/`）
2. 在 `templates/` 下放模板文件（后缀 `.j2`）
3. 在 `scaffold.py` 的 `TEMPLATE_REGISTRY` 里注册：

```python
"my_template": {
    "label": "我的自定义模板",
    "use_case": "...",
    "files": [
        ("my_file.py.j2", "backend/app/utils/{snake}.py"),
    ],
    "after_create": [
        ("backend/app/utils/__init__.py", "from app.utils.{snake} import *\n"),
    ],
},
```

4. 跑 `python scaffold.py list` 看是否出现
5. 跑 `python scaffold.py create my_template mything` 验证

---

## 与 Mason 的差异

| 维度 | Mason (Dart) | 本脚手架 (Python) |
|---|---|---|
| 模板语言 | mustache `{{var}}` | Python str.replace `{{var}}` |
| 依赖 | build_runner + mason | 纯 Python 3.10+ |
| 启动方式 | `dart run mason` | `python scaffold.py` |
| 体积 | ~10MB | 几个 KB |
| 跨项目复用 | 通过 bricks_global | 直接复制 `tools/` |

选择本方案的理由：
- 避免给 Flutter 端再装 100+ MB 的 build_runner
- 后端项目本身用 Python，工具也用 Python 一致
- 面试时容易现场跑通展示
