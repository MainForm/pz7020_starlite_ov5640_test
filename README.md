# PZ7020 StarLite OV5640 카메라 프로젝트

PZ7020 StarLite 보드에서 OV5640 MIPI CSI-2 카메라 영상을 캡처하고 네트워크로 전송하는 AMD EDF 기반 프로젝트입니다.
FPGA의 PL에서 센서 영상을 처리하고 Linux에서 NV12 프레임을 저장하거나 JPEG 영상을 RTP/UDP로 전송합니다.

이 저장소는 EDF 소스 버전과 보드 지원 레이어, Yocto 빌드 설정을 함께 관리합니다.
보드 부팅 후 PL 로드, 카메라 초기화, 영상 촬영 및 스트리밍 방법은 [meta-pz7020 레이어의 README](https://github.com/MainForm/meta-pz7020-ov5640-mipi#readme) 5~8절을 참고하세요.
로컬에서는 `sources/meta-pz7020/README.md`에서 확인할 수 있습니다.

| 항목 | 구성 |
| --- | --- |
| 개발 환경 | AMD EDF 2026.1, Yocto Scarthgap |
| 머신 / 배포판 | `pz7020-sdt-full` / `amd-edf` |
| 이미지 | `edf-linux-image` |
| PL 설계 | [Vivado 프로젝트](https://github.com/MainForm/pz7020_ov5640_hw) |
| BSP | [meta-pz7020](https://github.com/MainForm/meta-pz7020-ov5640-mipi) Git 서브모듈 |

## 1. 프로젝트 셋업

Linux 호스트의 Bash에서 일반 사용자로 진행합니다. 공백이 없는 작업 경로를 사용하세요.
기본 빌드에는 BSP에 포함된 SDT와 비트스트림을 사용하므로 Vivado 프로젝트를 별도로 빌드할 필요가 없습니다.

### 호스트 도구 준비

Ubuntu에서 사용하는 기본 빌드 도구 설치 예시입니다.

```bash
sudo apt update
sudo apt install build-essential chrpath cpio debianutils diffstat file gawk gcc git \
    iputils-ping libacl1 locales python3 python3-git python3-jinja2 python3-pexpect \
    python3-pip python3-subunit socat texinfo unzip wget xz-utils zstd liblz4-tool
```

### repo 설치 및 PATH 설정

`repo`는 EDF를 구성하는 여러 Git 저장소를 한 번에 내려받는 도구입니다.
이미 설치했다면 버전 확인만 진행하세요.

```bash
mkdir -p "$HOME/bin"
wget -O "$HOME/bin/repo" https://storage.googleapis.com/git-repo-downloads/repo
chmod +x "$HOME/bin/repo"
export PATH="$HOME/bin:$PATH"
repo version
```

새 터미널에서도 사용하려면 위 `export` 줄을 `~/.bashrc`에 추가합니다.

### 프로젝트 복제

아래의 `<저장소-URL>`에 이 프로젝트의 Git 주소를 입력하세요. `--recurse-submodules` 옵션으로 보드 지원 레이어인 `meta-pz7020`도 함께 내려받습니다.

```bash
git clone --recurse-submodules '<저장소-URL>' pz7020_starlite_ov5640_test
cd pz7020_starlite_ov5640_test
```

프로젝트를 이미 복제했지만 서브모듈을 받지 않았다면 프로젝트 최상위에서 서브모듈만 초기화합니다.

```bash
git submodule update --init --recursive
```

### EDF 소스 동기화

프로젝트 최상위에서 실행합니다.

```bash
./setup_edf.sh
```

[setup_edf.sh](setup_edf.sh)는 [edf-pinned.xml](manifests/edf-pinned.xml)을 독립 manifest로 사용해
EDF 저장소 18개를 지정된 커밋으로 동기화합니다. 완료되면 `sources/` 아래에 EDF 레이어가 생기고
최상위에 `edf-init-build-env`가 복사됩니다. 자체 BSP인 `sources/meta-pz7020`의 버전은 상위 저장소의 서브모듈 커밋으로 관리합니다.

## 2. 이미지 빌드

프로젝트 최상위에서 빌드 환경을 초기화합니다. 첫 번째 명령을 실행하면 현재 셸이 `build/`로 이동합니다.
새 터미널을 열 때마다 환경을 다시 초기화하세요.

```bash
source ./edf-init-build-env build
bitbake-layers show-layers
```

레이어 목록에 `meta-pz7020`이 있는지 확인합니다.
[local.conf](build/conf/local.conf)의 기본 머신은 `pz7020-sdt-full`, 배포판은 `amd-edf`입니다.
같은 터미널에서 이미지를 빌드합니다.

```bash
bitbake edf-linux-image
```

## 3. 빌드 산출물

프로젝트 최상위 기준으로 **`build/tmp/deploy/images/pz7020-sdt-full/`** 에 생성됩니다.
빌드가 끝난 터미널에서 다음 명령으로 확인할 수 있습니다.

```bash
cd "$BUILDDIR/tmp/deploy/images/pz7020-sdt-full"
ls -lhL edf-linux-image-pz7020-sdt-full.rootfs.* boot.bin boot.scr uImage system.dtb
```

SD 카드에 기록할 때는 **`edf-linux-image-pz7020-sdt-full.rootfs.wic.xz`** 를 사용합니다.
기록 도구가 XZ 압축을 지원하지 않으면 같은 디렉터리의 `.wic` 파일을 선택하세요.

| 파일 | 용도 |
| --- | --- |
| `edf-linux-image-pz7020-sdt-full.rootfs.wic.xz` | 배포용으로 압축한 SD 카드 디스크 이미지 |
| `edf-linux-image-pz7020-sdt-full.rootfs.wic` | 압축하지 않은 SD 카드 디스크 이미지 |
| `edf-linux-image-pz7020-sdt-full.rootfs.wic.bmap` | bmaptool에서 사용하는 블록 맵 |
| `edf-linux-image-pz7020-sdt-full.rootfs.tar.gz` | 루트 파일 시스템만 담은 압축 파일 |
| `edf-linux-image-pz7020-sdt-full.rootfs.manifest` | 이미지에 설치된 패키지와 버전 목록 |
| `boot.bin`, `boot.scr` | 부트 이미지와 U-Boot 부팅 스크립트 |
| `uImage`, `system.dtb` | Linux 커널 이미지와 기본 장치 트리 |

위 파일명 중 일부는 빌드별 파일을 가리키는 심볼릭 링크입니다.
다른 디렉터리로 배포 파일을 복사할 때는 `cp -L`을 사용하면 링크가 가리키는 실제 파일이 복사됩니다.
