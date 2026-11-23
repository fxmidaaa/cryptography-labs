"""Lab 4, task 2.6. Calculate the eight DES S-box input blocks."""

from random import getrandbits
from string import hexdigits


HALF_BITS = 32
ROUND_KEY_BITS = 48
GROUP_BITS = 6

# DES E bit-selection table from FIPS 46-3, with one row per 6-bit group.
EXPANSION_TABLE = (
    (32, 1, 2, 3, 4, 5),
    (4, 5, 6, 7, 8, 9),
    (8, 9, 10, 11, 12, 13),
    (12, 13, 14, 15, 16, 17),
    (16, 17, 18, 19, 20, 21),
    (20, 21, 22, 23, 24, 25),
    (24, 25, 26, 27, 28, 29),
    (28, 29, 30, 31, 32, 1),
)


def read_bits(name: str, width: int) -> str:
    hex_width = width // 4
    while True:
        value = input(f"Enter {name} ({width} bits or 0x + {hex_width} hex digits): ")
        value = "".join(value.split())
        if len(value) == width and all(bit in "01" for bit in value):
            return value
        if value.startswith(("0x", "0X")):
            digits = value[2:]
            if len(digits) == hex_width and all(digit in hexdigits for digit in digits):
                return f"{int(digits, 16):0{width}b}"
        print("Invalid input. Check the number of digits and the format.")


def random_bits(width: int) -> str:
    return f"{getrandbits(width):0{width}b}"


def expand_and_xor(right_half: str, round_key: str) -> tuple[str, str]:
    """Return E(R[i-1]) and the concatenated blocks B1...B8."""
    expanded = "".join(
        right_half[position - 1] for row in EXPANSION_TABLE for position in row
    )
    mixed = int(expanded, 2) ^ int(round_key, 2)
    return expanded, f"{mixed:0{ROUND_KEY_BITS}b}"


def print_steps(right_half: str, round_key: str) -> None:
    expanded, blocks = expand_and_xor(right_half, round_key)
    print(f"\nR[i-1] ({HALF_BITS} bits) = {right_half}")
    print(f"K[i]   ({ROUND_KEY_BITS} bits) = {round_key}")

    print("\n1. E bit-selection table (position 1 is the leftmost bit of R[i-1])")
    for row in EXPANSION_TABLE:
        print(" ".join(f"{position:2d}" for position in row))

    print(f"\n2. Expand R[i-1] to {ROUND_KEY_BITS} bits")
    print(f"E(R[i-1]) = {expanded}")

    print("\n3. XOR the expanded half with the round key")
    print(f"  {expanded}  E(R[i-1])")
    print(f"^ {round_key}  K[i]")
    print("  " + "-" * ROUND_KEY_BITS)
    print(f"  {blocks}  B1...B8")

    print("\n4. Split the result into eight 6-bit blocks")
    print("Block  E(R[i-1])  K[i]    XOR")
    for number, start in enumerate(range(0, ROUND_KEY_BITS, GROUP_BITS), start=1):
        end = start + GROUP_BITS
        print(f"B{number}     {expanded[start:end]:<11}{round_key[start:end]:<8}{blocks[start:end]}")


def main() -> None:
    print("Lab 4, task 2.6 - DES S-box inputs")
    mode = input("Choose input mode (1 = manual, 2 = random): ").strip()
    while mode not in ("1", "2"):
        mode = input("Enter 1 for manual or 2 for random: ").strip()

    if mode == "1":
        right_half = read_bits("R[i-1]", HALF_BITS)
        round_key = read_bits("K[i]", ROUND_KEY_BITS)
    else:
        right_half = random_bits(HALF_BITS)
        round_key = random_bits(ROUND_KEY_BITS)

    print_steps(right_half, round_key)


if __name__ == "__main__":
    main()
