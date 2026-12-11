# RDSSG Machine Browser

Machine vectorised memory browser — Adrian Lipa / Intention Lab.

**v0.1 · 2026-12-11 · bounded native field bridge / local CPU conformance**

Machine-first navigation through typed relational information, rather than rendering HTML for an agent to interpret. PNCS describes semantic objects and routes; PNV executes transformations; RDSSG provides geometric and phase readouts; the existing Hotel and PNV-State-Memory retain occurrence history. PAUX and PNAML remain the intended exact-state and transport interfaces. No separate state authority or second guest book is introduced.

## Implemented

- Exact fixed-graph lowering of RDSSG_MACHINE_FIELD_V0_1.pnv in x86-64 assembly. AVX triplet norm and dot product, scalar libm trigonometry, two complex branches returned without rendering.
- Existing Hotel occurrence-cycle, feedback simulation and serial-advance lowerings, copied byte-for-byte from the pinned Memory Ontology revision.
- RDSSG_MACHINE_VIEW_V0_1.pnv: a candidate composition of exact object and occurrence references, ordered relations, PAUX checkpoint, source geometry and owner-supplied query result. **Not executed or admitted**.
- No HTML, HTTP server, Python or JavaScript in the executable path. Bash, jq and awk are build/test tools only.

## Build and reproduce

Extract the owner's original archives PNCS_PNV36_TER12_Native_Codec_Research_v0_1.zip and ZOSIA_NATIVE_SPATIAL_BROWSER_V2.zip. They are required external dependencies, not distributed in this repository. Do not substitute another archive silently.

    bash build_browser.sh /path/to/extracted/codec /path/to/extracted/ZOSIA_NATIVE_SPATIAL_BROWSER_V2

Linux x86-64 with AVX2, GNU assembler/objcopy, cc, libc/libm, make, Bash, jq, awk and standard core utilities are needed. The build checks the pinned donor assembly and SOURCE_SHA256SUMS. It rebuilds the executor and runs the field, Hotel, legacy executor and codec tests. The V2 JSON files are parsed by jq only to construct test inputs; JSON is not the intended native transport.

    ./pnv-avx2-browser --rdssg-field RDSSG_MACHINE_FIELD_V0_1.pnv /path/to/query.bin

Fixture ABI: little-endian uint64 active mode count (1..12), four binary64 values x,y,z,t, then 36 binary64 lanes (12 triplets), 328 bytes total. Only active modes are evaluated. Inactive lanes must be zero padding. Finite absolute values <=1e100 are a bounded fixture domain, not an ontological or live runtime restriction. Diagnostic output reports the active count and both complex values. The V2 model-time convention is preserved. No fabricated ternary observation or phase-to-identity mapping.

The original RDSSG formats differ. RDSS_CLUSTER_FIELD_V1_0_REFERENCE carries geometry, amplitudes, frequencies, unwrapped phase and winding with trits12=NOT_OBSERVED; V2 field input uses RDSSG_SOLAR_MASS_BRAID_V1_CANDIDATE mode triplets. Neither is automatically an exact PAUX phase checkpoint. A general original RDSSG/SpinGrain decoder is not implemented.

## Dependencies and source authority

- [PNCS memory-native browser](https://github.com/AdrianLipa90/PhaseNav-Natural-Coding-System/blob/0322d440e6a2a311b1ebf0814e30d96651c93508/examples/PNCS_MEMORY_NATIVE_BROWSER_V0_3.pncs): formal semantic search and learning program.
- [PNAML semantic router](https://github.com/AdrianLipa90/PhaseNav-Natural-Coding-System/blob/0322d440e6a2a311b1ebf0814e30d96651c93508/native/PNAML10_PNCS_MACHINE_SEMANTIC_ROUTER.pnv): existing typed machine-route contract.
- [PNV-State-Memory](https://github.com/AdrianLipa90/PNV-State-Memory/blob/0330e77053f547725d93229619d11a118d887eb7/docs/NATIVE_CAUSAL_MEMORY.md): WHY, WHAT_FOLLOWED, RECALL, CAUSAL_DISTANCE, layer queries; SUPER_CURRENT and ADMIT remain the existing state authority and transition path.
- [PAUX exact-state bridge](https://github.com/AdrianLipa90/PNV-State-Memory/blob/0330e77053f547725d93229619d11a118d887eb7/docs/BIOOS_PAUX_EXACT_BRIDGE_V0_1.md): 288-byte phase payload plus reconstruction descriptor; DNCrypt and PNStore.
- [Hotel native backend](https://github.com/AdrianLipa90/Memory-Ontology/tree/3aac50f519c4a924ab3a8fbf6d31a07c4c5fbe5c/projects/pip-project/native): original graphs and fixed lowerings, not a replacement Hotel.
- [PNCore-BioOS](https://github.com/AdrianLipa90/PNCore-BioOS/tree/ca34f3746efdc35c04df551a70855d0d0419e7a4): native host integration target.

Pinned archive donor assembly SHA-256: 63dc3eaab17c88c6160ca87bc116e997983d4c88db015193495e8c696a6794a9. Original archives, private memory, live snapshots and compiled binaries are not republished. Source copies are byte-identical to their upstream Git blobs. Existing source licenses remain applicable.

## Local conformance

Rebuilt and rerun 2026-12-11. 18 field test groups, 8 negative tests; 128 room/prefix cases, 5 causal/replay groups, 2 advance groups, 16 negative cases; 96 feedback fixtures (384 graph assertions, 12,288 transitions), 12 negative cases; 32/32 legacy executor and 23/23 codec tests. The archived Jupiter sample matches to absolute tolerance 1e-12 for each of four scalar outputs. No physical field or semantic retrieval advantage is established. See evidence/LOCAL_REBUILD_20261211.txt.

## Remaining work

Resolve actual PNCS operator registry and provenance, bind the machine view to real PNV-State-Memory/PAUX owner results, implement native semantic queries and a lossless or explicitly scoped typed document import, bind live PNAML and persistence. Geometry is a navigational projection, not a lossless encoding of arbitrary content. Equal vectors cannot identify equal objects or occurrences. The current executable is a bounded fixed-graph lowering, not a general interpreter, full browser, or live NOEMA deployment. No GitHub Actions result is claimed; full rebuild currently needs the two external archives.

## License

CIEL Limited Open Access License v1.2. See LICENSE. Source-available, not OSI open source.
