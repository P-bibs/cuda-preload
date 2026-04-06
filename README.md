# CUDA kernel launch tracing

A minimal working example for hooking CUDA kernel launch to get notified of arguments, grid configuration, and PTX code whenever a program launches a kernel.

Method:
1. Build the target with shared CUDA runtime so `LD_PRELOAD` can interpose the launch path.
2. Ensure the executable embeds PTX if you need PTX at runtime.
3. Launch the program under [`libcuda_trace_preload.so`](/home/paulbib/Development/cuda-trace/libcuda_trace_preload.so).

Required compile flags for the target:

```bash
nvcc -cudart shared \
  -gencode arch=compute_75,code=[sm_75,compute_75] \
  -o program program.cu
```
- `-cudart shared`: required for this tracer, because it hooks `__cudaRegisterFunction` and `cudaLaunchKernel` in `libcudart.so`.
- `code=compute_75`: keeps PTX in the fatbin. If you compile with only `code=sm_75`, the tracer still sees the launch but cannot recover PTX or parameter layout from the binary.

Build everything with `make`:

```bash
make # build all targets

make libcuda_trace_preload.so
make sample_with_ptx
make trace-sample
make trace-mangled
make clean
```

Run an arbitrary program under the tracer:

```bash
./trace_launch.sh ./program
```

What gets logged:

- CUDA runtime API used for the launch
- kernel identifier registered by CUDA
- PTX entry name
- grid and block dimensions
- shared-memory size and stream
- raw concrete argument values copied from the launch argument array
- inferred source argument types when the kernel name is C++-mangled
- the matching PTX entry body for the launched kernel

Files:

- [`cuda_trace_preload.cpp`](/home/paulbib/Development/cuda-trace/cuda_trace_preload.cpp): preload tracer implementation
- [`trace_launch.sh`](/home/paulbib/Development/cuda-trace/trace_launch.sh): helper wrapper for `LD_PRELOAD`
- [`sample.cu`](/home/paulbib/Development/cuda-trace/sample.cu): minimal repro matching the null-pointer example
- [`sample_mangled.cu`](/home/paulbib/Development/cuda-trace/sample_mangled.cu): C++-mangled repro used to infer argument types
