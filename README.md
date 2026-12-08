# AdaptAES | Adaptive AES-ARX Encryption & Cryptanalysis

**A research-driven cryptographic engineering project exploring the trade-off between encryption latency, adaptive round allocation and attack resilience.**

Built with Python, React, JavaScript, NumPy and Matplotlib at Manipal Institute of Technology, 2026.

## Project highlights

| Research milestone | Recorded result |
|---|---:|
| Network packets analyzed (HIKARI-2021) | 4,587,976 |
| Small-payload encryption latency reduction (original policy) | 61.11% |
| Small-payload decryption latency reduction (original policy) | 63.38% |
| AES-4 integral key recovery | 20/20 trials |
| AES-ARX integral key recovery using the same attack | 0/20 trials |

## Why AdaptAES?

Standard AES-128 applies ten rounds to every block. AdaptAES investigates whether workload-aware round allocation can reduce computational cost for short messages. Rather than treating statistical diffusion as proof of security, the project reproduces a practical weakness in the original design and develops an experimental hybrid cipher to address that specific weakness.

## Architecture

```mermaid
flowchart TD
 A[HIKARI-2021 PCAP metadata] --> B[TCP / UDP payload length extraction]
 B --> C[Deterministic synthetic plaintexts]
 C --> D[Payload-size round selection]
 D --> E[Original adaptive AES]
 D --> F[Experimental adaptive AES-ARX]
 E --> G[Performance and cryptanalytic evaluation]
 F --> G
 G --> H[Interactive React workbench and research visualizations]
```

The configurable AES engine implements encryption, inverse transformations, key expansion and PKCS#7 padding. The adaptive wrapper selects a round count before padding. The hybrid wrapper replaces the smallest-payload branch with keyed ARX mixing.

| Payload size | Original policy | Hybrid policy |
|---|---|---|
| 1-128 B | AES-4 | AES-4 + ARX |
| 129-512 B | AES-6 | AES-6 |
| 513-1024 B | AES-8 | AES-8 |
| Above 1024 B | AES-10 | AES-10 |

### Hybrid cipher engineering

The experimental cipher inserts a reversible keyed Add-Rotate-XOR layer after AES round two. The 128-bit state is represented as four 32-bit words, mixed through modular addition, circular rotation and XOR in two passes. Decryption reverses the operations. This introduces carry-based nonlinear mixing while keeping the measured overhead modest.

## Interactive cryptography workbench

The React interface and local Python HTTP API make the research explorable rather than just a collection of scripts:

- Encrypt and decrypt text or binary files with multiple cipher configurations.
- Inspect intermediate AES states and ARX words, and visualize bit-flip diffusion.
- Compare matched encryption timings and run bounded local security experiments.
- Explore recorded research tables, graphs and original source files.

## Experimental results

The original 300-payload benchmark showed the largest savings for small messages. Overall encryption latency fell by 0.88%, since most sampled messages used ten rounds. These are historical pure-Python measurements, not optimized AES-library or live-network results.

![Encryption timing comparison](results/plots/graph2_encryption_time.png)

### Security evaluation

| Experiment | Finding |
|---|---|
| Chosen-plaintext integral attack | Recovered AES-4 master keys in all 20 trials; no recovery from the hybrid using the same method |
| Internal ARX diagnostic | Disrupted the observed XOR-balance pattern |
| Differential and linear probes | No clear distinguishing bias in the tested sample sizes |
| Active-attacker substitution | All tested independent-block wrappers accepted modified ciphertext |

![ARX internal balance diagnostic](research/hybrid_final/figures/arx_internal_balance.png)

The hybrid's separate timing study measured 1.897 ms for 256 bytes versus 2.288 ms for five-round AES. This comparison is implementation-specific and is not a measurement of the integrated adaptive policy.

## Engineering and reproducibility

The pipeline extracts transport lengths from six anonymized captures, generates synthetic plaintexts of matching lengths, and evaluates latency, throughput, avalanche effect, entropy and correlation. Research scripts, summary CSVs and plots are retained alongside the application. The original hybrid research archive includes SHA-256 provenance.

## Live workbench

Deploy the complete React and Python workbench with [Render Blueprint](https://dashboard.render.com/select-repo?type=blueprint). Connect this repository, select the ender.yaml blueprint, and use the public service URL shown after deployment. The API and frontend share one origin, so encryption and research controls work together.

## Quick start

Requires Python 3.10+, Node.js 22+ and npm.

```bash
cd web
npm install
npm run build
cd ..
python -m api.server
```

Open http://127.0.0.1:8000 in your browser. For standalone research plots install `numpy` and `matplotlib`.

## Repository guide

| Directory | Contents |
|---|---|
| `scripts/` | AES engine, adaptive/hybrid routing, preprocessing and benchmarks |
| `api/` | Local workbench backend and experiment adapters |
| `web/` | React interface |
| `research/hybrid_final/` | Original hybrid research, attack experiments and evidence |
| `results/` | Recorded summary tables and visualizations |
| `tests/` | Cipher correctness, integration and provenance tests |
| `docs/` | Methodology, report and reproduction instructions |

See the [workbench guide](docs/workbench_usage.md), [hybrid integration notes](docs/adaptive_arx_integration.md) and [original reproduction instructions](docs/original_reproduction.md). Raw captures and packet-level address/timestamp exports are not included in this portfolio package; regenerate them locally for full dataset reproduction.

## Security scope

AdaptAES is an educational research prototype, not a production encryption standard. Failure of the tested integral attack does not establish general security or equivalence to AES-128. Reduced-round branches and unauthenticated block processing remain limitations. Production systems should use established authenticated encryption.

## Authors

Ireshi Rawat and Ayati Rauthan — Computer and Communication Engineering, Manipal Institute of Technology.

Dataset: [HIKARI-2021](https://doi.org/10.5281/zenodo.6463389). Standard: [NIST FIPS 197](https://doi.org/10.6028/NIST.FIPS.197-upd1).