# Computer-Based Memory and Stack Operation Simulator

A COAL (Computer Organization and Assembly Language) project written in 8086 assembly. It simulates how a computer handles the stack, arrays in memory, and loops, using three menu-driven programs.

## Modules

### 1. Stack Simulator (`stack_simulator.asm`)

A stack that holds up to 9 single digits (0-9).

| Option | Action |
|---|---|
| 1 | Push a value |
| 2 | Pop the top value |
| 3 | Display the stack (top to bottom) |
| 4 | Display the element count |
| 5 | Peek at the top element |
| 6 | Clear the stack |
| 7 | Exit |

It reports "STACK FULL" and "STACK EMPTY" errors. After 14 operations the screen is full, so press Run again to restart.

### 2. Array Simulator (`array_simulator.asm`)

An array of up to 9 elements, each a digit from 0-9.

| Option | Action |
|---|---|
| 1 | Create an array |
| 2 | Display the array |
| 3 | Update an element |
| 4 | Delete an element |
| 5 | Sort (bubble sort) |
| 6 | Reverse |
| 0 | Exit |

It checks for an empty array, an invalid index and an invalid size.

### 3. Loop Management Simulator (`loop_simulator.asm`)

Examples of loops in assembly.

| Option | Action |
|---|---|
| 1 | Count forward (1 to 10) |
| 2 | Count backward (10 to 1) |
| 3 | Sum of numbers 1 to 10 |
| 4 | Even numbers |
| 5 | Odd numbers |
| 6 | Multiplication table of a digit |
| 7 | Factorial of a digit (0-8) |
| 8 | Exit |

## How to run

1. Open the [8086 Online IDE](https://vgath-8086.github.io/ide/).
2. Copy the code of one module into the editor (`main.asm`).
3. Click **Compile**, then run the program.
4. Type the number of the menu option you want.

Each module is a separate program, so run them one at a time.

## Concepts used

Stack operations, arrays and memory addressing, loops, procedures (`call` / `ret`), DOS interrupts (`int 21h`), conditional jumps, and bubble sort.

## Tools

- Language: 8086 assembly
- Environment: 8086 Online IDE
