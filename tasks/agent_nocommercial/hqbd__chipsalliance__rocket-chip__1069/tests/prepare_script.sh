#!/bin/bash
set -euo pipefail

export NUM_JOBS="${NUM_JOBS:-4}"
export MAKEFLAGS="-j${NUM_JOBS}"
export ROCKETCHIP_HOME=/home/rocket-chip
export COURSIER_CACHE="${COURSIER_CACHE:-/tools/coursier}"
export SBT_BOOT_DIR="${SBT_BOOT_DIR:-/tools/sbt/boot}"
export SBT_GLOBAL_BASE="${SBT_GLOBAL_BASE:-/tools/sbt/global}"
export SBT_IVY_HOME="${SBT_IVY_HOME:-/tools/sbt/ivy}"
export RISCV=/tools/riscv
export RISCV_HOME=/tools/riscv
export VERILATOR_ROOT=/tools/verilator
export JAVA_HOME=/opt/jdk8
export PATH="$JAVA_HOME/bin:/tools/bin:/tools/verilator/bin:/tools/riscv/bin:$PATH"

cd /home/rocket-chip
git reset --hard
git clean -fdx
git checkout 897b6863776329cccc5222acbe360a1dfc0a34cc
git submodule sync chisel3 firrtl hardfloat || true
git submodule update --init chisel3 firrtl hardfloat

cat > project/plugins.sbt <<'EOF'
addSbtPlugin("org.xerial.sbt" % "sbt-pack" % "0.8.0")
EOF

cat > project/CompatPlugins.scala <<'EOF'
import sbt._
import Keys._

object SiteScaladocPlugin extends AutoPlugin
object GhpagesPlugin extends AutoPlugin

object ScalaUnidocPlugin extends AutoPlugin {
  object autoImport {
    val ScalaUnidoc = config("scala-unidoc")
  }

  import autoImport._

  override def projectConfigurations: Seq[Configuration] = Seq(ScalaUnidoc)
  override def projectSettings: Seq[Setting[_]] = inConfig(ScalaUnidoc)(Seq(
    doc := {
      val out = target.value / "scala-unidoc-stub"
      IO.createDirectory(out)
      out
    }
  ))
}

object BuildInfoPlugin extends AutoPlugin {
  object autoImport {
    type BuildInfoKey = Any

    object BuildInfoOption {
      case object BuildTime
    }

    val buildInfoPackage = settingKey[String]("stub buildInfoPackage")
    val buildInfoOptions = settingKey[Seq[Any]]("stub buildInfoOptions")
    val buildInfoUsePackageAsPath = settingKey[Boolean]("stub buildInfoUsePackageAsPath")
    val buildInfoKeys = settingKey[Seq[Any]]("stub buildInfoKeys")
  }

  import autoImport._

  override def projectSettings: Seq[Setting[_]] = Seq(
    buildInfoPackage := "",
    buildInfoOptions := Seq.empty,
    buildInfoUsePackageAsPath := false,
    buildInfoKeys := Seq.empty
  )
}

object GitPluginCompat extends AutoPlugin {
  object autoImport {
    object git {
      val remoteRepo = settingKey[String]("stub git.remoteRepo")
    }
  }
}

object ScoverageCompat extends AutoPlugin {
  object autoImport {
    val coverageReport = taskKey[Unit]("stub coverageReport")
  }
}
EOF

cat > chisel3/src/main/scala/chisel3/BuildInfo.scala <<'EOF'
package chisel3

object BuildInfo {
  val buildInfoPackage = "chisel3"
  val version = "3.1-SNAPSHOT"
  val scalaVersion = "2.11.11"
  val sbtVersion = "0.13.16"

  override def toString: String =
    s"buildInfoPackage: $buildInfoPackage, version: $version, scalaVersion: $scalaVersion, sbtVersion: $sbtVersion"
}
EOF

timeout 900 /usr/local/bin/sbt -Dsbt.log.noformat=true -DfirrtlVersion=1.0-SNAPSHOT_2017-10-06 about
