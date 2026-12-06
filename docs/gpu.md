# GPU и локальные модели

**Карта:** MSI RTX 3060 12 ГБ в Proxmox (PCIe 3.0 x16), отдаётся в LXC 120 без полного passthrough — несколько
контейнеров могут делить одну карту.

## Хост Proxmox (`proxmox/nvidia/`)
- драйвер NVIDIA `.run` с download.nvidia.com, `--dkms --silent` (пересобирается при обновлении ядра);
  ядро Proxmox 7.0 требует свежий драйвер (595+), пакет из Debian не подходит;
- nouveau в blacklist; модули `nvidia`, `nvidia_uvm` грузятся при старте; udev-правило создаёт `/dev/nvidia-uvm`.

## LXC 120 «ollama»
- unprivileged, проброс устройств `dev0–dev3`: `/dev/nvidia0`, `nvidiactl`, `nvidia-uvm`, `nvidia-uvm-tools`;
- внутри — только библиотеки драйвера той же версии (`--no-kernel-modules`);
- **Ollama** `:11434`, модель qwen3:8b (~5,6 ГБ VRAM, ~62 ток/с) — разбор запросов бота в JSON-фильтры;
- **vision** `:8000` (код — в репозитории бота, `vision/`): SigLIP so400m (эмбеддинги кадров, pgvector) и InsightFace
  buffalo_l (лица актёров, только некоммерческое использование).

## Грабли, на которые наступили
- первый запуск модели в Ollama медленный (разогрев), дальше быстро;
- Hugging Face Xet-хранилище из РФ зависает → `HF_HUB_DISABLE_XET=1`;
- PyPI иногда рвёт соединение → домены pypi.org/pythonhosted.org пущены через VPS в sing-box;
- insightface тянет CPU-версию onnxruntime, она перекрывает GPU-версию — оставить только `onnxruntime-gpu`;
- OpenCV из зависимостей insightface требует `libxcb1 libgl1 libglib2.0-0` даже без экрана.
