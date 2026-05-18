# VCS 和 VERDI 使用指南

## 📋 概述

这个 Makefile 提供了一套完整的工具链用于：

- **编译**: 使用 VCS 编译 SystemVerilog/Verilog 代码
- **仿真**: 执行批处理或 GUI 仿真
- **波形查看**: 使用 VERDI 查看 VCD 波形文件

## 🚀 快速开始

### 1. 基本编译

```bash
cd sim/
make compile
```

这会使用 VCS 编译所有 RTL 和 Testbench 文件，生成可执行文件 `simv`。

### 2. 运行仿真（批处理模式）

```bash
make sim
```

这会编译并运行默认测试 `apb_base_test`，生成日志文件。

### 3. 运行仿真（GUI 模式）

```bash
make gui_sim
```

这会在 VCS GUI 中启动仿真，允许实时交互调试。

### 4. 查看波形

```bash
make verdi
```

打开 VERDI 波形查看器显示仿真波形。

---

## 📚 详细用法

### 运行特定的测试用例

```bash
# 随机测试
make TEST=apb_rand_reg_write_read_test sim

# 直指测试
make TEST=apb_directed_reg_write_read_test sim

# POR (Power-On-Reset) 测试
make TEST=apb_reg_por_read_test sim

# 从错误测试
make TEST=apb_slv_err_test sim
```

### 指定随机种子

```bash
make SEED=12345 sim
```

### 设置输出详细度

```bash
make VERBOSITY=UVM_FULL sim
make VERBOSITY=UVM_DEBUG sim
make VERBOSITY=UVM_INFO sim
```

### 预定义的测试快捷命令

```bash
make test_base          # 运行基础测试
make test_rand          # 运行随机测试
make test_directed      # 运行直指测试
make test_por           # 运行 POR 测试
make test_err           # 运行错误测试
```

---

## 🧹 清理

### 删除仿真文件

```bash
make clean
```

删除临时文件、日志和工作目录，但保留 `simv` 可执行文件。

### 完全清理

```bash
make distclean
```

删除所有生成的文件，包括编译后的 `simv` 可执行文件。

---

## 🔧 VCS 编译选项说明

| 选项 | 说明 |
|------|------|
| `-full64` | 使用 64 位编译器 |
| `-sverilog` | 启用 SystemVerilog 支持 |
| `-timescale=1ns/1ps` | 设置时间精度 |
| `-uvm` | 链接 UVM 库 |
| `-kdb` | 生成调试数据库 |
| `-debug_pp` | 启用后处理调试 |
| `+lint=all` | 启用所有 linting 检查 |
| `-assert svaext` | 启用 SVA 断言 |

---

## 📊 VERDI 工作流程

### 自动导入信号

如果仿真完成后自动生成了 `inter.vpd` 或 `inter.vpd.gz` 文件：

```bash
# 从 VCD 文件打开 VERDI
verdi -ssf inter.vpd

# 或者从数据库目录打开
verdi -dbdir simv.daidir
```

### 手动波形配置

编辑 `wave.do` 文件来定制波形显示：

```tcl
# 示例 wave.do 内容
onerror {resume}
quietly WaveActivateAllItemsInHierarchy -zeroparent
set time_units clickTime
if {$time_units == "auto"} {
    set time_units ps
}
configure_wave -timelineunits $time_units
set all_signals [get_objects -filter {kind==signal}]
foreach_in_collection sig $all_signals {
    add wave $sig
}
```

加载波形配置：

```bash
# 在 VERDI 中
do wave.do
```

---

## 📝 日志文件位置

仿真日志自动存储为：

```
sim_YYYYMMDD_HHMMSS.log
```

例如：`sim_20231215_143022.log`

查看日志：

```bash
cat sim_20231215_143022.log
```

---

## ⚙️ Makefile 变量

可以通过命令行覆盖这些变量：

```bash
# TEST: 指定运行的测试用例
make TEST=my_test sim

# VERBOSITY: 设置 UVM 消息详细度
make VERBOSITY=UVM_FULL sim

# SEED: 指定随机种子
make SEED=99999 sim

# 组合使用
make TEST=apb_rand_reg_write_read_test SEED=12345 VERBOSITY=UVM_DEBUG sim
```

---

## 🐛 调试

### 生成波形并进行调试

```bash
make gui_sim
# 然后在 VCS GUI 中设置断点并运行
```

### 查看编译错误

如果编译失败，检查日志输出中的错误信息：

```bash
make compile 2>&1 | tee compile.log
```

### 关键调试文件

- `simv.daidir/` - VCS 数据库目录，包含波形数据
- `inter.vpd` - 交互式波形数据文件
- `traffic.log` - 仿真日志

---

## 🔗 相关文件

- `Makefile` - 主编译脚本
- `wave.do` - VERDI 波形配置文件
- `tb_filelist.f` - 编译文件列表（可选）
- `tb_filelist_for_VRM.f` - VRM 回归测试文件列表

---

## 💡 常见问题

### Q: VCS 找不到怎么办？

A: 确保 VCS 已安装且在 PATH 中。运行 `which vcs` 验证。

### Q: VERDI 找不到怎么办？

A: 确保 VERDI 已安装且在 PATH 中。运行 `which verdi` 验证。

### Q: 如何并行运行多个测试？

A: 为每个测试创建一个独立的工作目录，或修改 Makefile 添加并行编译支持。

### Q: 波形文件很大怎么办？

A: 使用 `-waves` 限制记录的信号范围，或将 VPD 文件压缩为 gzip 格式。

---

## 📞 支持和反馈

如有任何问题或建议，请参考项目的 README.md 文件。
