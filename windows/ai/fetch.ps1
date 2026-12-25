# AI photo tools on Windows: puts Microsoft's ONNX Runtime (MIT), the MODNet
# portrait model (Apache-2.0, background removal) and the YuNet face model
# (MIT, exam-ready photos) into a folder, checked against fixed checksums.
#
#   pwsh windows/ai/fetch.ps1 -Out build\windows\x64\runner\Release
#
# Result:  <Out>\onnxruntime.dll
#          <Out>\models\portrait_matting.onnx
#          <Out>\models\face_detection_yunet.onnx  (+ licence files)
# The app finds them next to its exe; without them it offers the plain
# background method only.
param([Parameter(Mandatory = $true)][string]$Out)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$ortVersion = '1.32.0'
$ortSha256 = 'aaa1d04fcf86bd31e84b90bc0cbde80e632bd0720dcc5d8ba05c4fe45c09d127'
# Xenova/modnet on Hugging Face, pinned to one revision (fp32 model).
$modelUrl = 'https://huggingface.co/Xenova/modnet/resolve/fa2fa546052fba4c08921230a26cc69a333fca12/onnx/model.onnx'
$modelSha256 = '07c308cf0fc7e6e8b2065a12ed7fc07e1de8febb7dc7839d7b7f15dd66584df9'
# opencv/face_detection_yunet on Hugging Face (OpenCV Zoo), pinned.
$faceUrl = 'https://huggingface.co/opencv/face_detection_yunet/resolve/3cc26e7f1014a5ee5d74a42acee58bafc9d0a310/face_detection_yunet_2023mar.onnx'
$faceSha256 = '8f2383e4dd3cfbb4553ea8718107fc0423210dc964f9f4280604804ed2552fa4'

function Get-Checked([string]$Url, [string]$File, [string]$Sha256) {
  for ($try = 1; $try -le 3; $try++) {
    try {
      Invoke-WebRequest -Uri $Url -OutFile $File
      break
    } catch {
      if ($try -eq 3) { throw }
      Start-Sleep -Seconds (5 * $try)
    }
  }
  $actual = (Get-FileHash $File -Algorithm SHA256).Hash.ToLowerInvariant()
  if ($actual -ne $Sha256) { throw "Checksum mismatch for $Url (got $actual)" }
}

$temp = if ($env:RUNNER_TEMP) { $env:RUNNER_TEMP } else { [System.IO.Path]::GetTempPath() }
$work = Join-Path $temp 'csc-ai'
$models = Join-Path $Out 'models'
New-Item -ItemType Directory -Force $work, $models | Out-Null

$zip = Join-Path $work 'onnxruntime.zip'
Get-Checked "https://github.com/microsoft/onnxruntime/releases/download/v$ortVersion/onnxruntime-win-x64-$ortVersion.zip" $zip $ortSha256
Expand-Archive $zip $work -Force
$ort = Join-Path $work "onnxruntime-win-x64-$ortVersion"
Copy-Item (Join-Path $ort 'lib\onnxruntime.dll') $Out
Copy-Item (Join-Path $ort 'lib\onnxruntime_providers_shared.dll') $Out
Copy-Item (Join-Path $ort 'LICENSE') (Join-Path $models 'onnxruntime-LICENSE.txt')
Copy-Item (Join-Path $ort 'ThirdPartyNotices.txt') (Join-Path $models 'onnxruntime-ThirdPartyNotices.txt')

Get-Checked $modelUrl (Join-Path $models 'portrait_matting.onnx') $modelSha256
Copy-Item (Join-Path $PSScriptRoot 'MODNet-LICENSE.txt') $models
Get-Checked $faceUrl (Join-Path $models 'face_detection_yunet.onnx') $faceSha256
Copy-Item (Join-Path $PSScriptRoot 'YuNet-LICENSE.txt') $models
Copy-Item (Join-Path $PSScriptRoot 'NOTICE.txt') $models

Get-ChildItem $Out -Filter 'onnxruntime*.dll'
Get-ChildItem $models
