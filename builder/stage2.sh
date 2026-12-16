#!/bin/bash
set -eux

# Chores
git config --global core.autocrlf true
workdir=$(pwd)
gcs='git clone --depth=1 --no-tags --recurse-submodules --shallow-submodules'
export PYTHONPYCACHEPREFIX="$workdir/pycache2"
export PATH="$PATH:$workdir/ComfyUI_Windows_portable/python_standalone/Scripts"

ls -lahF

# Redirect HuggingFace-Hub model folder
export HF_HUB_CACHE="$workdir/ComfyUI_Windows_portable/HuggingFaceHub"
mkdir -p "${HF_HUB_CACHE}"
# Redirect Pytorch Hub model folder
export TORCH_HOME="$workdir/ComfyUI_Windows_portable/TorchHome"
mkdir -p "${TORCH_HOME}"

# Relocate python_standalone
# This move is intentional. It will fast-fail if this breaks anything.
mv  "$workdir"/python_standalone  "$workdir"/ComfyUI_Windows_portable/python_standalone

# Add MinGit (Portable Git)
curl -sSL https://github.com/git-for-windows/git/releases/download/v2.56.1.windows.2/MinGit-2.56.1.2-64-bit.zip \
    -o MinGit.zip
unzip -q MinGit.zip -d "$workdir"/ComfyUI_Windows_portable/MinGit
rm MinGit.zip

################################################################################
# ComfyUI main app
git clone https://github.com/Comfy-Org/ComfyUI.git \
    "$workdir"/ComfyUI_Windows_portable/ComfyUI
# Use latest stable version (has a release tag)
cd "$workdir"/ComfyUI_Windows_portable/ComfyUI
git reset --hard "$(git tag | grep -e '^v' | sort -V | tail -1)"
# Clear models folder (will restore in the next stage)
rm -vrf models
mkdir models

################################################################################
# ComfyUI-Manager
cd "$workdir"/ComfyUI_Windows_portable/ComfyUI/custom_nodes
$gcs https://github.com/Comfy-Org/ComfyUI-Manager.git

# Disable ComfyUI-Manager's cache update on startup ("FETCH ComfyRegistry Data")
cd "$workdir"/ComfyUI_Windows_portable/ComfyUI/custom_nodes/ComfyUI-Manager/glob
echo "Deleting the line in $(pwd)/manager_server.py:"
grep -n "run(default_cache_update())" ./manager_server.py
sed -i '/run(default_cache_update())/d' ./manager_server.py

################################################################################
# Custom Nodes
cd "$workdir"/ComfyUI_Windows_portable/ComfyUI/custom_nodes

# Performance
$gcs https://github.com/city96/ComfyUI-GGUF.git
$gcs https://github.com/woct0rdho/ComfyUI-RadialAttn.git

# Workspace
$gcs https://github.com/crystian/ComfyUI-Crystools.git
$gcs https://github.com/pydn/ComfyUI-to-Python-Extension.git
$gcs https://github.com/chrisgoringe/cg-use-everywhere.git
$gcs https://github.com/willmiao/ComfyUI-Lora-Manager.git
$gcs https://github.com/alexopus/ComfyUI-Image-Saver.git
$gcs https://github.com/SLAPaper/ComfyUI-Image-Selector.git

# General
$gcs https://github.com/ltdrdata/was-node-suite-comfyui.git
$gcs https://github.com/kijai/ComfyUI-KJNodes.git
$gcs https://github.com/bash-j/mikey_nodes.git
$gcs https://github.com/jags111/efficiency-nodes-comfyui.git
$gcs https://github.com/mirabarukaso/ComfyUI_Mira.git
$gcs https://github.com/pythongosssss/ComfyUI-Custom-Scripts.git
$gcs https://github.com/rgthree/rgthree-comfy.git
$gcs https://github.com/yolain/ComfyUI-Easy-Use.git

# Control
$gcs https://github.com/ltdrdata/ComfyUI-Impact-Pack.git
$gcs https://github.com/ltdrdata/ComfyUI-Impact-Subpack.git
$gcs https://github.com/ltdrdata/ComfyUI-Inspire-Pack.git
$gcs https://github.com/Fannovel16/comfyui_controlnet_aux.git
$gcs https://github.com/chflame163/ComfyUI_LayerStyle.git
$gcs https://github.com/florestefano1975/comfyui-portrait-master.git
$gcs https://github.com/huchenlei/ComfyUI-IC-Light-Native.git
$gcs https://github.com/huchenlei/ComfyUI-layerdiffuse.git
$gcs https://github.com/Jonseed/ComfyUI-Detail-Daemon.git
$gcs https://github.com/Kosinkadink/ComfyUI-Advanced-ControlNet.git
$gcs https://github.com/mcmonkeyprojects/sd-dynamic-thresholding.git
$gcs https://github.com/twri/sdxl_prompt_styler.git
$gcs https://github.com/pamparamm/ComfyUI-ppm.git
$gcs https://github.com/KohakuBlueleaf/z-tipo-extension.git
$gcs https://github.com/ClownsharkBatwing/RES4LYF.git

# Video
$gcs https://github.com/Fannovel16/ComfyUI-Frame-Interpolation.git
$gcs https://github.com/Kosinkadink/ComfyUI-AnimateDiff-Evolved.git
$gcs https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite.git
$gcs https://github.com/melMass/comfy_mtb.git
$gcs https://github.com/numz/ComfyUI-SeedVR2_VideoUpscaler.git

# More
$gcs https://github.com/akatz-ai/ComfyUI-DepthCrafter-Nodes.git
$gcs https://github.com/digitaljohn/comfyui-propost.git
$gcs https://github.com/kijai/ComfyUI-DepthAnythingV2.git
$gcs https://github.com/kijai/ComfyUI-Florence2.git
$gcs https://github.com/pythongosssss/ComfyUI-WD14-Tagger.git
$gcs https://github.com/ssitu/ComfyUI_UltimateSDUpscale.git
$gcs https://github.com/1038lab/ComfyUI-QwenVL.git

# To be removed in future
$gcs https://github.com/cubiq/ComfyUI_essentials.git
$gcs https://github.com/cubiq/ComfyUI_IPAdapter_plus.git
$gcs https://github.com/FizzleDorf/ComfyUI_FizzNodes.git
$gcs https://github.com/Suzie1/ComfyUI_Comfyroll_CustomNodes.git


################################################################################
# Copy attachments files (incl. start scripts)
cp -rf "$workdir"/attachments/. \
    "$workdir"/ComfyUI_Windows_portable/

du -hd2 "$workdir"/ComfyUI_Windows_portable

################################################################################
# TAESD models for image on-the-fly preview
cd "$workdir"
$gcs https://github.com/madebyollin/taesd.git
mkdir -p "$workdir"/ComfyUI_Windows_portable/ComfyUI/models/vae_approx
cp taesd/*.pth \
    "$workdir"/ComfyUI_Windows_portable/ComfyUI/models/vae_approx/
rm -rf taesd

# Enable TAESD preview by default
mkdir -p "$workdir"/ComfyUI_Windows_portable/ComfyUI/user/default
cat <<EOF > "$workdir"/ComfyUI_Windows_portable/ComfyUI/user/default/comfy.settings.json
{
    "Comfy.Execution.PreviewMethod": "taesd"
}
EOF

################################################################################
# Download models for Impact-Pack & Impact-Subpack
cd "$workdir"/ComfyUI_Windows_portable/ComfyUI/custom_nodes/ComfyUI-Impact-Pack
"$workdir"/ComfyUI_Windows_portable/python_standalone/python.exe -s -B install.py
cd "$workdir"/ComfyUI_Windows_portable/ComfyUI/custom_nodes/ComfyUI-Impact-Subpack
"$workdir"/ComfyUI_Windows_portable/python_standalone/python.exe -s -B install.py

################################################################################
# Run the test (CPU only), also let custom nodes download some models
cd "$workdir"/ComfyUI_Windows_portable
./python_standalone/python.exe -s -B ComfyUI/main.py --quick-test-for-ci --cpu

################################################################################
# Clean up
# DO NOT clean pymatting cache, they are nbi/nbc files for Numba, and won't be regenerated.
#rm -rf "$workdir"/ComfyUI_Windows_portable/python_standalone/Lib/site-packages/pymatting
rm -vf "$workdir"/ComfyUI_Windows_portable/*.log
rm -vf "$workdir"/ComfyUI_Windows_portable/ComfyUI/user/*.log
rm -vrf "$workdir"/ComfyUI_Windows_portable/ComfyUI/user/__manager

cd "$workdir"/ComfyUI_Windows_portable/ComfyUI/custom_nodes
rm -vf ./ComfyUI-Custom-Scripts/pysssss.json
rm -vf ./ComfyUI-Easy-Use/config.yaml
rm -vf ./ComfyUI-Impact-Pack/impact-pack.ini
rm -vf ./was-node-suite-comfyui/was_suite_config.json

cd "$workdir"/ComfyUI_Windows_portable/ComfyUI/custom_nodes/ComfyUI-Manager
git reset --hard
git clean -fxd

cd "$workdir"
