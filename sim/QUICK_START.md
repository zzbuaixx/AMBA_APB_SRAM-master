# 🚀 快速参考 - VCS & VERDI 快捷命令

## 📍 在 sim 目录中执行所有命令

```bash
cd sim/
```

---

## ⚡ 最常用的命令

### 完整流程（编译 → 仿真 → 查看波形）

```bash
make clean                          # 清理之前的编译文件
make gui_sim                        # 编译并以GUI模式运行仿真
make verdi                          # 打开VERDI查看波形
```

### 快速仿真（不需要GUI）

```bash
make sim                            # 编译并运行仿真（后台）
cat sim_*.log                       # 查看最新的仿真日志
```

### 只编译（不运行仿真）

```bash
make compile                        # 只编译，生成 simv 可执行文件
```

---

## 🧪 运行不同的测试用例

```bash
# 四种预定义的测试快捷方式：
make test_base                      # 基础测试
make test_rand                      # 随机测试
make test_directed                  # 直指测试
make test_por                       # POR 测试
make test_err                       # 从错误测试

# 或者用完整命令指定测试
make TEST=apb_rand_reg_write_read_test sim
make TEST=apb_directed_reg_write_read_test sim
make TEST=apb_reg_por_read_test sim
make TEST=apb_slv_err_test sim
```

---

## 🎲 高级选项

### 指定随机种子（可重复测试）

```bash
make SEED=12345 sim
make SEED=99999 TEST=apb_rand_reg_write_read_test sim
```

### 调整输出详细度

```bash
make VERBOSITY=UVM_FULL sim         # 最详细的输出
make VERBOSITY=UVM_DEBUG sim        # 调试信息
make VERBOSITY=UVM_INFO sim         # 标准信息
make VERBOSITY=UVM_MEDIUM sim       # 中等信息（默认）
make VERBOSITY=UVM_LOW sim          # 最少信息
```

### 组合多个选项

```bash
make TEST=apb_rand_reg_write_read_test SEED=12345 VERBOSITY=UVM_DEBUG gui_sim
```

---

## 🧹 清理

```bash
make clean                          # 删除临时文件，保留 simv 可执行文件
make distclean                      # 完全清理，包括 simv
```

---

## 📊 波形查看

### 方式1：使用预生成的数据库

```bash
make verdi                          # 从 simv.daidir 打开波形
```

### 方式2：手动打开波形

```bash
# 方式 A：从数据库目录
verdi -dbdir simv.daidir &

# 方式 B：从 VPD 文件
verdi -ssf inter.vpd &

# 方式 C：加载波形配置文件
verdi -dbdir simv.daidir -do wave_enhanced.do &
```

---

## 📋 查看帮助

```bash
make help                           # 显示所有可用的 make 目标和选项
```

---

## 🔍 日志和调试

### 查看最新的仿真日志

```bash
ls -lrt sim_*.log                   # 列出所有日志文件
tail -f sim_*.log                   # 实时查看最新日志
```

### 完整的编译和仿真日志

```bash
make compile 2>&1 | tee compile.log # 保存编译日志
make sim 2>&1 | tee simulation.log  # 保存仿真日志
```

---

## 💡 常用工作流程

### 场景1：开发并测试新的测试用例

```bash
make clean                          # 清理旧编译
make TEST=my_new_test gui_sim       # 开发和测试
make verdi                          # 查看波形进行调试
```

### 场景2：运行完整的回归测试

```bash
make test_base
make test_rand SEED=11111
make test_rand SEED=22222
make test_directed
make test_por
make test_err
```

### 场景3：调试特定问题

```bash
make SEED=12345 TEST=apb_rand_reg_write_read_test gui_sim   # 用GUI运行
# 在 VCS 中交互式调试
make verdi                                                   # 查看结果波形
```

---

## 🆘 故障排除

### VCS 命令未找到

```bash
# 检查 VCS 是否安装
which vcs
# 如果没有，需要 source VCS 环境脚本或添加到 PATH
```

### VERDI 命令未找到

```bash
# 检查 VERDI 是否安装
which verdi
# 如果没有，需要 source VERDI 环境脚本或添加到 PATH
```

### 编译失败

```bash
# 查看详细的编译错误
make compile 2>&1 | tee error.log
cat error.log | grep -i "error"     # 仅显示错误行
```

### 仿真没有生成波形

```bash
# 确保仿真成功运行
tail sim_*.log | grep -i "error"    # 检查仿真错误
# 再次运行 gui_sim 会重新生成波形数据库
```

---

## 📁 关键文件路径

```
sim/
├── Makefile                 # 主编译脚本
├── VCS_VERDI_USAGE.md      # 详细使用指南
├── wave_enhanced.do        # VERDI 波形配置
├── simv                    # VCS 可执行文件（编译后生成）
├── simv.daidir/            # VCS 波形数据库（运行后生成）
└── sim_*.log               # 仿真日志文件
```

---

## 🎯 建议的工作流程

1. **首次使用**

   ```bash
   make help                  # 查看所有选项
   make compile               # 编译一次
   ```

2. **开发测试**

   ```bash
   make gui_sim               # 每次运行新测试时
   ```

3. **查看结果**

   ```bash
   make verdi                 # 查看波形
   ```

4. **整理环境**

   ```bash
   make clean                 # 完成后清理
   ```

---

## 📞 获取更多信息

- 完整文档：查看 `VCS_VERDI_USAGE.md`
- 项目信息：查看 `../README.md`
- Makefile 注释：打开 `Makefile` 查看详细说明
