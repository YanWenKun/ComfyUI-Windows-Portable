import os
import sys
import json
import subprocess
from gooey import Gooey, GooeyParser

# Code mostly written by DeepSeek, Gemini and ChatGPT

# Configuration file path
CONFIG_FILE = "launcher_config.json"

def save_config(args):
    """Save user configuration to a file"""
    config = {
        "http_proxy": args.http_proxy,
        "https_proxy": args.https_proxy,
        "hf_token": args.hf_token,
        "pip_index_url": args.pip_index_url,
        "hf_endpoint": args.hf_endpoint,
        "github_endpoint": args.github_endpoint,
        "disable_auto_launch": args.disable_auto_launch,
        "fast_mode": args.fast_mode,
        "disable_smart_memory": args.disable_smart_memory,
        "vram_headroom": args.vram_headroom,
        "use_pytorch_cross_attention": args.use_pytorch_cross_attention,
        "use_sage_attention": args.use_sage_attention,
        "use_flash_attention": args.use_flash_attention,
        "extra_args": args.extra_args,
    }
    with open(CONFIG_FILE, "w") as f:
        json.dump(config, f)

def load_config():
    """Load user configuration from a file"""
    if os.path.exists(CONFIG_FILE):
        with open(CONFIG_FILE, "r") as f:
            return json.load(f)
    return None

@Gooey(program_name="ComfyUI Launcher", 
       language='english',
       tabbed_groups=True)  # Enable tabbed layout

def main():
    # Load the last configuration
    saved_config = load_config()

    parser = GooeyParser(description="Customize settings before launching ComfyUI")
    
    # Environment Variable Configuration Tab
    env_tab = parser.add_argument_group('Environment Variables', 
                                       'Configure the environment variables for ComfyUI',
                                       gooey_options={'show_border': True})
    env_tab.add_argument('--http_proxy', 
                         metavar='HTTP Proxy', 
                         help='Example: http://localhost:1080, leave empty to disable',
                         default=saved_config.get("http_proxy", "") if saved_config else '')
    env_tab.add_argument('--https_proxy', 
                         metavar='HTTPS Proxy', 
                         help='Example: http://localhost:1080, leave empty to disable',
                         default=saved_config.get("https_proxy", "") if saved_config else '')
    env_tab.add_argument('--hf_token', 
                         metavar='HuggingFace Token', 
                         help='Format: hf_xxxxxx, leave empty if not available (Invalid token may cause download issues)',
                         default=saved_config.get("hf_token", "") if saved_config else '')
    
    # PIP Mirror Settings (Text Box)
    env_tab.add_argument('--pip_index_url', 
                         metavar='PIP Mirror URL', 
                         help='If left empty, the default is https://pypi.org/simple',
                         default=saved_config.get("pip_index_url", "") if saved_config else '')
    
    # HuggingFace Mirror Settings (Text Box)
    env_tab.add_argument('--hf_endpoint', 
                         metavar='HuggingFace Mirror URL', 
                         help='If left empty, the default is https://huggingface.co/',
                         default=saved_config.get("hf_endpoint", "") if saved_config else '')
    
    # GitHub Mirror Settings (Text Box)
    env_tab.add_argument('--github_endpoint', 
                         metavar='GitHub Mirror URL', 
                         help='Used by ComfyUI-Manager. If left empty, the default is https://github.com',
                         default=saved_config.get("github_endpoint", "") if saved_config else '')

    # Launch Parameter Configuration Tab
    launch_tab = parser.add_argument_group('Launch Parameters', 
                                           'Configure the launch parameters for ComfyUI',
                                           gooey_options={'show_border': True})
    launch_tab.add_argument('--disable_auto_launch', 
                            metavar='Disable Auto Browser Launch', 
                            action='store_true',
                            help='Prevent automatic browser launch on startup (--disable-auto-launch)',
                            default=saved_config.get("disable_auto_launch", False) if saved_config else False)
    launch_tab.add_argument('--fast_mode', 
                            metavar='High-Performance Mode', 
                            action='store_true',
                            help='Enable experimental high-performance mode for RTX 40 series (Ada) and later GPUs (--fast)',
                            default=saved_config.get("fast_mode", False) if saved_config else False)
    launch_tab.add_argument('--disable_smart_memory', 
                            metavar='Disable Smart Memory Management', 
                            action='store_true',
                            help='Offloads models from VRAM to RAM more frequently to mitigate VRAM leaks (--disable-smart-memory)',
                            default=saved_config.get("disable_smart_memory", False) if saved_config else False)
    launch_tab.add_argument('--vram_headroom', 
                            metavar='Reserve VRAM Headroom', 
                            action='store_true',
                            help='Keep at least 0.5 GB of VRAM free. Models are unloaded more often. Reduce VRAM overflow. Slower (--vram-headroom=0.5)',
                            default=saved_config.get("vram_headroom", False) if saved_config else False)
    launch_tab.add_argument('--extra_args', 
                            metavar='Additional Launch Arguments', 
                            help='Refer to ComfyUI’s cli_args.py, add extra launch parameters (e.g., " --cpu" for CPU-only mode), mind spaces',
                            default=saved_config.get("extra_args", "") if saved_config else '')
    
    # Attention Implementation Configuration Tab
    attn_tab = parser.add_argument_group('Attention Implementation', 
                                           'Options are mutually exclusive. If nothing is selected, xFormers will be used by default',
                                           gooey_options={'show_border': True})
    attn_tab.add_argument('--use-pytorch-cross-attention', 
                                 metavar='Disable xFormers/FlashAttention/SageAttention', 
                                 action='store_true',
                                 help='Use native PyTorch cross-attention. More stable (not better) image generation. Not recommended for videos (--use-pytorch-cross-attention)',
                                 default=saved_config.get("use_pytorch_cross_attention", False) if saved_config else False)
    attn_tab.add_argument('--use-sage-attention',
                                 metavar='Use SageAttention',
                                 action='store_true',
                                 help='Better performance but less compatibility (--use-sage-attention)',
                                 default=saved_config.get("use_sage_attention", False) if saved_config else False)
    attn_tab.add_argument('--use-flash-attention',
                                 metavar='Use FlashAttention',
                                 action='store_true',
                                 help='On par with xFormers (--use-flash-attention)',
                                 default=saved_config.get("use_flash_attention", False) if saved_config else False)
    
    args = parser.parse_args()

    # Save the current configuration
    save_config(args)

    # Set environment variables
    if args.http_proxy:
        os.environ['HTTP_PROXY'] = args.http_proxy
    if args.https_proxy:
        os.environ['HTTPS_PROXY'] = args.https_proxy
    if args.hf_token:
        os.environ['HF_TOKEN'] = args.hf_token

    # Set PIP mirror
    os.environ['PIP_INDEX_URL'] = args.pip_index_url

    # Set HuggingFace mirror
    os.environ['HF_ENDPOINT'] = args.hf_endpoint

    # Set GitHub mirror
    os.environ['GITHUB_ENDPOINT'] = args.github_endpoint

    # Set HuggingFace cache directory
    os.environ['HF_HUB_CACHE'] = os.path.join(os.getcwd(), 'HuggingFaceHub')
    os.environ['TORCH_HOME'] = os.path.join(os.getcwd(), 'TorchHome')
    os.environ['PYTHONPYCACHEPREFIX'] = os.path.join(os.getcwd(), 'pycache') # Duplicate, but keeping this line for code readability.

    # Configure PATH environment variable
    os.environ['PATH'] += os.pathsep + os.path.join(os.getcwd(), 'MinGit', 'cmd')
    os.environ['PATH'] += os.pathsep + os.path.join(os.getcwd(), 'python_standalone', 'Scripts')

    # Construct the launch command
    command = [
        sys.executable,  # Use the current Python interpreter
        '-s',
        os.path.join(os.getcwd(), 'ComfyUI', 'main.py'),
        '--windows-standalone-build'
    ]

    if args.disable_auto_launch:
        command.append('--disable-auto-launch')
    if args.fast_mode:
        command.append('--fast')
    if args.disable_smart_memory:
        command.append('--disable-smart-memory')
    if args.vram_headroom:
        command.append('--vram-headroom=0.5')
    if args.use_pytorch_cross_attention:
        command.append('--use-pytorch-cross-attention')
    if args.use_sage_attention:
        command.append('--use-sage-attention')
    if args.use_flash_attention:
        command.append('--use-flash-attention')

    # Add user-defined extra parameters
    if args.extra_args:
        import shlex
        extra_args = shlex.split(args.extra_args)
        command.extend(extra_args)

    # Launch ComfyUI
    subprocess.run(command)

if __name__ == '__main__':
    main()
