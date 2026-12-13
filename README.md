# UVM ALU Example

A complete, small UVM testbench for an 8-bit ALU. It is meant as a starting
point and a reference: every standard UVM piece is here (sequence item,
sequences, driver, monitor, agent, scoreboard with a reference model,
functional coverage, environment and tests), and nothing else.

It runs on JanusHDL, using the UVM that ships with it.

## The DUT

`rtl/alu.sv` is an 8-bit ALU with registered outputs, so a result comes out
one clock after its inputs.

| `op` | Operation | `carry`               |
|------|-----------|-----------------------|
| 0    | ADD a+b   | carry out             |
| 1    | SUB a-b   | borrow                |
| 2    | AND       | 0                     |
| 3    | OR        | 0                     |
| 4    | XOR       | 0                     |
| 5    | NOT a     | 0                     |
| 6    | SHL a     | bit shifted out (a[7])|
| 7    | SHR a     | bit shifted out (a[0])|

`zero` is 1 when the result is 0. `in_valid` marks valid inputs, and
`out_valid` follows it one cycle later.

## Testbench

```
tb_top
 └─ uvm_test_top (alu_*_test)
     └─ env (alu_env)
         ├─ agt (alu_agent)
         │   ├─ sqr  uvm_sequencer
         │   ├─ drv  alu_driver    ── drives in_valid/op/a/b
         │   └─ mon  alu_monitor   ── pairs inputs with outputs ─┐
         ├─ sb  (alu_scoreboard) ◄── reference model, compares ◄─┤
         └─ cov (alu_coverage)   ◄── covergroup ◄────────────────┘
```

| File | Contents |
|------|----------|
| `rtl/alu.sv`            | The DUT |
| `tb/alu_if.sv`          | Interface, with driver and monitor clocking blocks |
| `tb/alu_seq_item.sv`    | Transaction; operands are biased towards corner values |
| `tb/alu_sequences.sv`   | `alu_rand_seq` (random), `alu_corner_seq` (every op × every corner pair) |
| `tb/alu_driver.sv`      | Drives transactions, with random idle cycles between them |
| `tb/alu_monitor.sv`     | Matches each input with its result one cycle later |
| `tb/alu_agent.sv`       | Sequencer + driver + monitor |
| `tb/alu_scoreboard.sv`  | Reference model and checker |
| `tb/alu_coverage.sv`    | Ops, operand ranges, flags and their crosses |
| `tb/alu_env.sv`         | Connects the agent to the scoreboard and coverage |
| `tb/alu_tests.sv`       | Base test and the three tests below |
| `tb/alu_pkg.sv`         | Package that includes all classes |
| `tb/tb_top.sv`          | Clock, reset, DUT, `run_test()` |

### Tests

| Test | Stimulus |
|------|----------|
| `alu_rand_test`   | 500 random operations (default) |
| `alu_corner_test` | Every operation with every pair of 0x00, 0x01, 0x7F, 0x80, 0xFE, 0xFF (288 operations) |
| `alu_full_test`   | Corner test followed by 500 random operations |

A test passes when there are no `UVM_ERROR`s or `UVM_FATAL`s. It then prints
`*** TEST PASSED ***`, which is what the Makefile checks.

## Installing JanusHDL

JanusHDL is free and needs no installer: you unpack it and put its `bin`
folder on your `PATH`. UVM 1.2 and UVM 2020-3.2 come with it, so there is
nothing else to install. The manual and quick start are at
<https://que.no/janushdl>.

### Linux

Tested on Linux x86-64 with JanusHDL 0.30.0.

1. **Download** the Linux archive, `janushdl-<version>-linux-x86_64.tar.gz`.

2. **Unpack** it, for example into `~/tools`:

   ```sh
   mkdir -p ~/tools
   tar -xzf ~/Downloads/janushdl-0.30.0-linux-x86_64.tar.gz -C ~/tools
   ```

   This creates `~/tools/janushdl-0.30.0-linux-x86_64/`, which contains
   `bin/jhdl` (command line), `bin/jhdlw` (waveform viewer) and `uvm/`.

3. **Add it to your `PATH`** by appending these lines to your shell's
   startup file (`~/.bashrc` for bash, `~/.zshrc` for zsh):

   ```sh
   export JANUS_HOME="$HOME/tools/janushdl-0.30.0-linux-x86_64"
   export PATH="$JANUS_HOME/bin:$PATH"
   ```

   Then reload it, or open a new terminal:

   ```sh
   source ~/.bashrc        # or: source ~/.zshrc
   ```

4. **Check** it works:

   ```sh
   jhdl --version          # prints: jhdl 0.30.0
   ```

To upgrade later, unpack the new version next to the old one and change the
version in `JANUS_HOME`. If you'd rather not change your `PATH`, give the
folder to `make` each time:

```sh
make JANUS_HOME=~/tools/janushdl-0.30.0-linux-x86_64
```

### Windows

1. **Download** the Windows `.zip` archive of JanusHDL.

2. **Unzip** it, for example to `C:\Tools`: right-click the archive, choose
   **Extract All...** and enter `C:\Tools`. Or, in PowerShell:

   ```powershell
   Expand-Archive "$HOME\Downloads\janushdl-<version>-windows-x86_64.zip" -DestinationPath C:\Tools
   ```

   Use the name of the file you downloaded. The steps below call the folder
   it creates `C:\Tools\janushdl-<version>`; use its real name. It contains
   `bin\jhdl.exe`, `bin\jhdlw.exe` and `uvm\`.

3. **Add it to your `PATH`** for your user, either:

   - **Through Settings:** press Start, type *environment variables*, open
     **Edit environment variables for your account**, select **Path**, click
     **Edit... → New**, enter `C:\Tools\janushdl-<version>\bin`, then click
     **OK** twice.
   - **Or in PowerShell:**

     ```powershell
     $janus = "C:\Tools\janushdl-<version>\bin"
     $old   = [Environment]::GetEnvironmentVariable("Path", "User")
     [Environment]::SetEnvironmentVariable("Path", "$janus;$old", "User")
     ```

   Then close and reopen your terminal, so it picks up the new `PATH`.

4. **Check** it works, in a new PowerShell or Command Prompt:

   ```powershell
   jhdl --version
   ```

5. **Install `make` and `bash`.** The Makefile needs GNU make and a bash
   shell, which Windows does not have. The simplest way is
   [MSYS2](https://www.msys2.org):

   1. Install MSYS2, then open the **MSYS2 UCRT64** terminal.
   2. Install make:

      ```sh
      pacman -S make
      ```

   3. MSYS2 does not use the Windows `PATH` by default, so add JanusHDL to
      its own `PATH` too. Append this line to `~/.bashrc` (Windows' `C:\`
      is `/c/` in MSYS2), then run `source ~/.bashrc`:

      ```sh
      export PATH="/c/Tools/janushdl-<version>/bin:$PATH"
      ```

   4. Go to the repository and run it:

      ```sh
      cd /c/path/to/uvm-alu
      make
      ```

   Without make, you can still run a test from PowerShell, from the
   repository folder:

   ```powershell
   jhdl -f files.f --top tb_top --uvm 1.2 --seed 1 --stop-time 1ms +UVM_TESTNAME=alu_rand_test
   ```

## Running

```sh
make                                   # alu_rand_test
make TEST=alu_corner_test
make regress                           # all tests, PASS/FAIL table
make SEED=42 VERBOSITY=UVM_HIGH        # UVM_HIGH also prints every checked transaction
make UVM=2020                          # UVM 2020-3.2 instead of the default 1.2
make wave                              # record waveforms and open them in jhdlw
make clean
```

Logs and waveforms go to `out/<test>_<seed>.log` and `out/<test>_<seed>.jhw`.

Example output:

```
UVM_INFO tb/alu_coverage.sv(40) @ 2955000: uvm_test_top.env.cov [COV] Functional coverage: 100.00%
UVM_INFO tb/alu_scoreboard.sv(48) @ 2955000: uvm_test_top.env.sb [SB] Checked 288 transactions: 288 passed, 0 failed
UVM_INFO tb/alu_tests.sv(33) @ 2955000: uvm_test_top [TEST] *** TEST PASSED ***
```

## Extending it

- **New test:** extend `alu_base_test` and override `run_stimulus()`.
- **New operation:** add it to `alu_op_e`, the RTL `case` and `alu_scoreboard::predict()`.
- **Check the checker:** break something in `rtl/alu.sv` (for example, make
  XOR compute `a | b`) and run `make TEST=alu_corner_test`. The scoreboard
  reports each mismatch and the run fails.
