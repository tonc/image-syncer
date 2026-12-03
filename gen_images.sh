#!/bin/bash
# PREFIX="docker.cnb.cool/tonc5/img/"
PREFIX="swr.cn-north-4.myhuaweicloud.com/tonc/"
OUT="images.yaml"
> "$OUT"

while IFS= read -r line || [[ -n "$line" ]]; do
  # bash内置去首尾空白，兼容带空格镜像
  line="${line#"${line%%[![:space:]]*}"}"
  line="${line%"${line##*[![:space:]]}"}"
  [[ -z "$line" ]] && continue

  echo "\"$line\": \"${PREFIX}${line}\"" >> "$OUT"

  # # 目标镜像名若含多个 /，只保留最后一个（去掉 registry 等多余层级）
  # target="$line"
  # while [[ "$target" == */*/* ]]; do
  #   target="${target#*/}"
  # done

  # echo "\"$line\": \"${PREFIX}${target}\"" >> "$OUT"
done < source.list

cat "$OUT"
