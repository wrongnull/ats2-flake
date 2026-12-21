# ats2-flake

[English version](README.md)

Отдельный Nix flake и overlay для [ATS2/Postiats](https://github.com/githwxi/ATS-Postiats). Исходники компилятора не копируются в этот репозиторий; основной репозиторий ATS2 не нужно изменять.

| Атрибут | Набор инструментов |
| --- | --- |
| `stable` (по умолчанию) | Релиз `ats2` из Nixpkgs (0.4.2 с текущим `flake.lock`). |
| `git` | Сборка закреплённой ревизии `postiats` с помощью архива загрузочного компилятора ATS1 из того же дерева исходников. Включает стандартную библиотеку из той же ревизии. |

Пакеты, приложения, окружения разработки и проверки пока доступны для `x86_64-linux`. Overlay не заменяет `pkgs.ats2`, а добавляет `pkgs.ats2Toolchains`. На других системах он предоставляет только `stable`, если ATS2 поддерживается в Nixpkgs.

## Использование из локальной копии

```sh
nix run .#stable -- --version
nix run .#git -- --version
nix build .#git

# Окружение включает компилятор C и настраивает выбранный ATS2.
nix develop .#git
patscc -DATS_MEMALLOC_LIBC -o hello tests/hello.dats -latslib
./hello
```

При обращении к flake через `.` Nix видит только файлы, отслеживаемые Git. Если файлы ещё не добавлены в Git, используй `path:.#git` вместо `.#git`.

## Подключение overlay в другом Nix-проекте

```nix
{
  inputs.ats2.url = "github:wrongnull/ats2-flake";
  inputs.nixpkgs.follows = "ats2/nixpkgs";

  outputs = { ats2, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; overlays = [ ats2.overlays.default ]; };
    in {
      devShells.${system}.default = (pkgs.mkShell.override { stdenv = pkgs.gcc13Stdenv; }) {
        nativeBuildInputs = [ pkgs.ats2Toolchains.git ];
      };
    };
}
```

URL GitHub заработает после публикации репозитория. Для локальной проверки используй `path:/абсолютный/путь/к/ats2-flake`. Если проект использует собственную версию Nixpkgs вместо `follows`, то `stable` берётся из этой версии Nixpkgs, а для сборки `git` в ней должен быть `gcc13Stdenv`.

## Проверки и обновление

Команда `nix flake check` компилирует, компонует и запускает тестовую программу каждым набором инструментов. Чтобы обновить `git`, измени `rev` в `inputs.postiats.url`, выполни `nix flake update postiats` и запусти проверки заново. Чтобы проверить локальную копию исходников компилятора, не меняя закреплённую ревизию:

```sh
nix flake check --override-input postiats path:/абсолютный/путь/к/ATS-Postiats
```

`git` — это закреплённый снимок исходников, а не автоматически обновляемая ночная сборка. Бинарного кэша и набора исторических релизов пока нет.

## Лицензия

Этот проект распространяется на условиях [GNU General Public License версии 3](LICENSE). Для ATS2/Postiats и других зависимостей продолжают действовать их собственные лицензии.
