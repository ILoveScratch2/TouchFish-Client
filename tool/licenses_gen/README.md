# License Gen

当前工具用于生成项目依赖的许可证文件。

## 使用方法

1. 进入工具目录：

```bash
cd tool/licenses_gen
```

2. 获取依赖：

```bash
dart pub get
```

3. 生成许可证文件：

```bash
dart run dart_pubspec_licenses:generate --project-root ../..
```

生成的许可证文件将会保存在项目根目录下的 `LICENSES` 文件中。

## Why this

~~因为 flutter 自带的许可证查看器怎么这么丑啊~~
