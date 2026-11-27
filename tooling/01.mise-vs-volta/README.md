# 全局 npm 包：Volta vs mise 动手体验

每条命令后面的注释是我在本机实际跑出来的结果。请在**新开的终端**里操作（需要 `~/.zshrc` 里的 mise 激活生效）。

```
.
├── probe            # 探针：probe <命令>，让任何 Node CLI 自报跑在哪个 node 上
├── reset.sh         # 还原到第 1 步之前，可反复重玩
├── volta-demo/
│   └── proj-node20/ # package.json 用 volta 字段锁 node 20.20.2
└── mise-demo/
    ├── proj-a/      # mise.toml 锁 node 20.20.2
    └── proj-b/      # mise.toml 锁 node 22.23.5
```

先 `cd` 到本目录，后面的路径都相对这里。

## 一、Volta：全局包在安装时绑定 node

这里用 `semver` 当“随便一个全局 npm 命令”，它做什么不重要。
（它是个版本号小工具：`semver 1.2.3 -i minor` 表示“把 1.2.3 的次版本加一”，所以输出 `1.3.0`。）
只需要关注两件事：命令能不能跑、它跑在哪个 node 上。

```sh
cd volta-demo
node -v                          # v22.23.3（Volta 默认版本）
volta install semver             # 装一个全局 CLI

cd proj-node20
node -v                          # v20.20.2（被 package.json 的 volta 字段切走了）
semver 1.2.3 -i minor            # 输出 1.3.0 → 说明命令在这个项目里照常能用，没报错

../../probe node -e 0            # [probe] node v20.20.2   ← 项目的 node
../../probe semver 1.2.3         # [probe] node v22.23.3   ← semver 仍跑在安装时的 node 上
volta list | grep semver         # package semver@7.8.6 / semver / node@22.23.3
```

要点：项目切到了 node 20，但 `semver` 还是用它安装时的 node 22.23.3 跑。

## 二、mise：`npm i -g` 装的包跟着 node 版本走

```sh
cd ../../mise-demo/proj-a
node -v                          # v20.20.2
npm i -g cowsay
which cowsay                     # ~/.local/share/mise/installs/node/20.20.2/bin/cowsay
cowsay hi                        # 能用

cd ../proj-b
node -v                          # v22.23.5
cowsay hi
# mise ERROR cowsay is not provided by the active node@22.23.5
# cowsay is provided by: node@20.20.2
```

要点：包被装进了 node 20.20.2 自己的目录里，换一个 node 版本就没了。
把 `proj-a` 的版本从 20.20.2 升到下一个补丁版本，也会出同样的问题。

## 三、mise 的解法：把包声明成独立工具

```sh
cd ../proj-a
npm uninstall -g cowsay          # 先清掉上一步的残留，否则它在 proj-a 里会挡在前面
mise use -g npm:cowsay           # 写入 ~/.config/mise/config.toml
which cowsay                     # ~/.local/share/mise/installs/npm-cowsay/latest/node_modules/.bin/cowsay

../../probe cowsay hi            # [probe] node v20.20.2
cd ../proj-b
../../probe cowsay hi            # [probe] node v22.23.5
cd ../..
./probe cowsay hi                # [probe] node v22.23.3（这里没有 mise 的 node，落回 Volta 的）
```

要点：现在哪个目录都能用了，因为它装在独立目录、不属于任何 node 版本。
但和 Volta 不同，它**没有绑定 node**：在哪个目录跑，就用那个目录当前的 node。

## 重置

```sh
./reset.sh
```

卸掉 `semver`、`cowsay` 并撤销全局声明；已下载的 node 20.20.2 / 22.23.5 保留，重玩不用再下载。
