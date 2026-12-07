# gpu-qwen4-fp8-s0 to -s3: Qwen4 35B-A3B on a rented GPU (paper §6.8, Table 16)

One run of the main protocol, split into four folders of four tasks each that ran in parallel on 2026-12-06 (23:32:30 to
23:35:17 EST). Task k of `tasks.yaml` went to folder `s(k mod 4)`. The seed depends only on the sample and the attempt, so
the four folders together are the same as one run; `bench/analyze.py --gpu-runs` reads them as one (its default).

- **Model:** `Qwen/Qwen4-35B-A3B-FP8` (the release's own 8-bit checkpoint), revision
  4d35041fcd017a5608bd83bb65388757919d029c, served as `qwen4-35b-a3b-fp8`.
- **Server:** vLLM 0.1.dev26393+gf247de72b (a development build) from the `vllm/vllm-openai:qwen4` image, built on
  3 December 2026 (the tag's digest on 7 December: `sha256:63a160daa7b2c7eac713d2097c6d84d52d4ccf9a935788acdd610a563d39d286`). Flags: `--trust-remote-code
  --enable-prefix-caching --max-model-len 131072 --kv-cache-dtype nvfp4 --attention-config.indexer_kv_dtype fp8
  --disable-flashinfer-autotune --limit-mm-per-prompt {"image": 0, "video": 0}`. No speculative decoding and no
  reasoning parser. The model's generation_config adds top-k 20 to the protocol's sampling.
- **Hardware:** one NVIDIA RTX PRO 6000 Blackwell Server Edition (96 GB), RunPod Secure Cloud, US-PA-1, US$2.69 an
  hour; US$1.07 for the whole test. The GPU served four atlas-extraction requests from another project at the same
  time, so the timings are not the model's alone.
- **Harness:** the frozen copy that ran the box sweep (`main-tiiny`, commit c43e250, with the v0.3.1 checker),
  standard protocol: temperature 0.2, top-p 0.95, seed per attempt, replies of up to 2,048 tokens, thinking off (sent as
  `chat_template_kwargs.enable_thinking: false` and checked before the run: "Reply with the single word OK." came back
  as `OK`, 2 tokens, no reasoning), up to 2 repairs with report feedback. The `meta_*.json` files have an empty
  `git_commit`, because that copy is not a git checkout.
- **Adapter:** `bench/ollama_openai_shim2.py` in this release, through RunPod's proxy URL with an API key. The runs used a
  copy whose `/api/version` says `0.0.0-openai-shim-qwen4` (recorded in each `meta_*.json` as `ollama`). It differed from
  the committed file only in lacking `--grammar`, in its User-Agent and version strings, and in accepting a `[DONE]` that
  arrives without a finish reason (vLLM always sent one). Its log shows all 63 of these runs' attempts: 62 ended normally
  (finish `stop`, none at the token cap) and in one run_bench hung up early; none failed. run_bench records 7 attempts as
  stopped at a complete code block: it looks for one every 16 pieces of the reply, and in 6 of them the server had
  already sent all of it.
- **Contamination checks** for this model: `bench/results/contamination_qwen4.json` (`bench/contamination.py`).
