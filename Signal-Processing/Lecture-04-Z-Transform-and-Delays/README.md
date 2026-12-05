# Lecture 04 — Z-Transform and Sample Delays

## Objective

The objective of this assignment was to understand the relationship between discrete-time signals, sample delays, Z-transforms, and digital filter coefficients.

Two FIR systems with different coefficients were investigated using MATLAB and manual calculations.

## Development Environment

- MATLAB R2026b
- Visual Studio Code
- macOS (Apple Silicon)
- Git and GitHub

## Part 1 — Signal and Z-Transform

The original discrete-time signal is:

`x[n] = [1, 2, 1]`

Its Z-transform is:

`X(z) = 1 + 2z⁻¹ + z⁻²`

A one-sample delay was created by inserting a zero before the original signal.

`xDelayed = [0, 1, 2, 1]`

![Original and Delayed Signals](original_delayed.png)

### Question 1 — Identify the sample represented by each term in X(z)

| Term | Sample index | Sample value |
| --- | ---: | ---: |
| 1 | 0 | 1 |
| 2z⁻¹ | 1 | 2 |
| z⁻² | 2 | 1 |

Each negative power of z represents the corresponding sample position in the discrete-time sequence.

### Question 2 — Write the Z-transform of the delayed signal

The delayed sequence is `[0, 1, 2, 1]`.

Its Z-transform is:

`Xd(z) = z⁻¹ + 2z⁻² + z⁻³`

### Question 3 — Explain why delaying the signal by one sample multiplies X(z) by z⁻¹

A one-sample delay moves every sample one position forward in time. Consequently, every term in the Z-transform receives one additional negative power of z.

Therefore:

`Xd(z) = z⁻¹X(z)`

The sample values remain unchanged, but their positions are shifted by one sample.

## Part 2 — Equal-Weight FIR System

The first system averages the current input and the previous input equally.

`y[n] = 0.5x[n] + 0.5x[n−1]`

The transfer function is:

`H(z) = 0.5 + 0.5z⁻¹`

![Equal-Weight Filter Output](output_50_50.png)

### Question 4 — Calculate the output samples manually

| Sample | Calculation | Output |
| --- | --- | ---: |
| y[0] | 0.5 × 1 + 0.5 × 0 | 0.5 |
| y[1] | 0.5 × 2 + 0.5 × 1 | 1.5 |
| y[2] | 0.5 × 1 + 0.5 × 2 | 1.5 |
| y[3] | 0.5 × 0 + 0.5 × 1 | 0.5 |

The manually calculated output is:

`y = [0.5, 1.5, 1.5, 0.5]`

The MATLAB script includes an assertion to compare its calculated output against these expected values.

### Question 5 — Explain how b = [0.5 0.5] represents H(z)

The first coefficient represents the weight applied to the current input sample, while the second coefficient represents the weight applied to the previous input sample.

| Coefficient | Corresponding term | Purpose |
| --- | --- | --- |
| b(1) = 0.5 | 0.5 | Current input |
| b(2) = 0.5 | 0.5z⁻¹ | Previous input |

Both samples have equal influence on the output.

## Part 3 — Modified FIR System

The filter coefficients were changed to:

`b = [0.8, 0.2]`

The modified transfer function is:

`H(z) = 0.8 + 0.2z⁻¹`

The corresponding time-domain equation is:

`y[n] = 0.8x[n] + 0.2x[n−1]`

![Weighted Filter Output](output_80_20.png)

### Manual Calculations

| Sample | Calculation | Output |
| --- | --- | ---: |
| y[0] | 0.8 × 1 + 0.2 × 0 | 0.8 |
| y[1] | 0.8 × 2 + 0.2 × 1 | 1.8 |
| y[2] | 0.8 × 1 + 0.2 × 2 | 1.2 |
| y[3] | 0.8 × 0 + 0.2 × 1 | 0.2 |

The expected output is:

`y = [0.8, 1.8, 1.2, 0.2]`

### Question 6 — Which input sample now has more influence?

The current input sample has more influence because its coefficient is 0.8, compared with 0.2 for the previous sample.

The modified system responds more strongly to changes in the current input and provides less smoothing than the equal-weight system.

## Results Comparison

| Sample index | Original input | Equal-weight output | Weighted output |
| --- | ---: | ---: | ---: |
| 0 | 1 | 0.5 | 0.8 |
| 1 | 2 | 1.5 | 1.8 |
| 2 | 1 | 1.5 | 1.2 |
| 3 | 0 | 0.5 | 0.2 |

The equal-weight filter distributes the influence evenly between consecutive samples. The modified filter gives greater importance to the current input, producing an output closer to the original input sequence.

## Verification

The MATLAB script includes automatic numerical checks for:

- One-sample signal delay.
- Preservation of the original sample values.
- Equal-weight filter output.
- Modified weighted filter output.
- Comparison against manual calculations.

## AI Usage

**Tool used:** ChatGPT

**How I used it:**

ChatGPT assisted with understanding the Z-transform delay property, interpreting filter coefficients, performing manual calculations, and improving MATLAB figure formatting.

**What I verified or changed:**

The implementation was executed locally using MATLAB. Automatic numerical checks were included to compare the filter outputs against manually calculated values. Additional figure formatting and PNG export functionality were included.

## Running the MATLAB Script

Execute the following command from the assignment directory:

`matlab -batch "z_transform"`

The script generates three PNG figures and displays the numerical results.

## Conclusion

This assignment demonstrates how sample delays are represented in the Z-domain and how FIR filter coefficients control the influence of current and previous input samples. Changing the coefficients directly affects the smoothing behavior and responsiveness of the system.
