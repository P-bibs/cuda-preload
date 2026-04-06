CUDA_HOME ?= /home/paulbib/Builds/cuda-toolkit/toolkit
NVCC ?= nvcc
CXX ?= g++

CUDA_INCLUDE := $(CUDA_HOME)/include
PTX_GENCODE ?= arch=compute_75,code=[sm_75,compute_75]

CXXFLAGS += -std=c++17 -fPIC
CPPFLAGS += -I$(CUDA_INCLUDE)
LDFLAGS += -ldl -pthread

.PHONY: all clean samples trace-sample trace-mangled

all: libcuda_trace_preload.so sample sample_mangled sample_with_ptx sample_no_ptx sample_static

libcuda_trace_preload.so: cuda_trace_preload.cpp
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -shared -o $@ $< $(LDFLAGS)

sample: sample.cu
	$(NVCC) -cudart shared -o $@ $<

sample_static: sample.cu
	$(NVCC) -cudart static -o $@ $<

sample_mangled: sample_mangled.cu
	$(NVCC) -cudart shared -o $@ $<

sample_with_ptx: sample_mangled.cu
	$(NVCC) -cudart shared -gencode $(PTX_GENCODE) -o $@ $<

sample_no_ptx: sample_mangled.cu
	$(NVCC) -cudart shared -gencode arch=compute_75,code=sm_75 -o $@ $<

samples: sample sample_mangled sample_with_ptx sample_no_ptx sample_static

trace-sample: libcuda_trace_preload.so sample
	./trace_launch.sh ./sample

trace-mangled: libcuda_trace_preload.so sample_with_ptx
	./trace_launch.sh ./sample_with_ptx

clean:
	rm -f libcuda_trace_preload.so sample sample_static sample_mangled sample_with_ptx sample_no_ptx
