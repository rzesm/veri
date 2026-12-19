from dataclasses import dataclass

from installer.config import Config
from installer.hardware.hardware import Hardware
from installer.shell import sh
from installer.profile.packages import generate_packages
from installer.profile.services import generate_services
from installer.profile.gsettings import generate_gsettings
from installer.profile.filesystem import generate_filesystem

@dataclass
class Profile:
    packages_versions: list
    services: list[str]
    gsettings: list[str]
    filesystem_path: str

def generate_profile(config: Config, hardware: Hardware):
    print("Generating an installation profile...")
    
    packages = generate_packages(config, hardware)
    services = generate_services(config, hardware)
    gsettings = generate_gsettings(config)
    filesystem_path = generate_filesystem(config)
    
    return Profile(packages, services, gsettings, filesystem_path)