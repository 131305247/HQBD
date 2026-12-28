#!/bin/bash
set -euo pipefail

cd /home/rocket-chip

git checkout 40416beda7586455f74cf90fdf457ee0640315f6
git submodule update --init chisel3 firrtl hardfloat

cat > /home/rocket-chip/.sbt-repositories <<'EOF'
[repositories]
  local
  maven-central
  sonatype-releases: https://oss.sonatype.org/content/repositories/releases
  sonatype-snapshots: https://oss.sonatype.org/content/repositories/snapshots
  sbt-plugin-releases: https://repo.scala-sbt.org/scalasbt/sbt-plugin-releases/, [organization]/[module]/scala_[scalaVersion]/sbt_[sbtVersion]/[revision]/[type]s/[artifact](-[classifier]).[ext]
  typesafe-ivy-releases: https://repo.typesafe.com/typesafe/ivy-releases/, [organization]/[module]/(scala_[scalaVersion]/)(sbt_[sbtVersion]/)[revision]/[type]s/[artifact](-[classifier]).[ext]
EOF

export JAVA_HOME=/opt/jdk8
export PATH="$JAVA_HOME/bin:$PATH"
export RISCV=/tools/riscv
export RISCV_HOME=/tools/riscv

SBT_CMD='java -Dsbt.override.build.repos=true -Dsbt.repository.config=/home/rocket-chip/.sbt-repositories -Dsbt.log.noformat=true -Xmx3G -Xss8M -jar /home/rocket-chip/sbt-launch.jar'

timeout 1200 make -C firrtl SBT="$SBT_CMD" root_dir=/home/rocket-chip/firrtl build-scala

mkdir -p /home/rocket-chip/lib /home/rocket-chip/chisel3/lib
cp -p /home/rocket-chip/firrtl/utils/bin/firrtl.jar /home/rocket-chip/lib/firrtl.jar
cp -p /home/rocket-chip/firrtl/utils/bin/firrtl.jar /home/rocket-chip/chisel3/lib/firrtl.jar
