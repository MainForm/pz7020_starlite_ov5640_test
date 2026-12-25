#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

if ! command -v repo >/dev/null 2>&1; then
    echo "오류: repo 명령을 찾을 수 없습니다. repo를 설치하고 PATH에 추가해 주세요." >&2
    echo "설치 방법은 README.md의 'repo 설치 및 PATH 설정'을 참고하세요." >&2
    exit 1
fi

# 프로젝트에서 관리하는 고정 manifest로 EDF 작업 공간 초기화
repo init --standalone-manifest \
    -u "file://${PWD}/manifests/edf-pinned.xml"

# 고정된 커밋의 외부 소스 다운로드
repo sync -j4