#!/usr/bin/env python3
"""Restore the course app’s original images from a pinned public Git commit."""

import hashlib
import os
import tempfile
from pathlib import Path
from urllib.request import Request, urlopen

COMMIT = '7832b2870e8ba1f7681edb89df16642cfc46b347'
BASE_URL = f'https://raw.githubusercontent.com/Atharva93/Park-Share-Mobile-App/{COMMIT}/park_share/images/'
IMAGE_DIR = Path(__file__).resolve().parents[1] / 'images'

# File sizes and Git blob IDs from the original app tree.
IMAGES = {
    'commencement.png': (6470278, '3c2308bbb37fc98d8575ce7c1153024cab640070'),
    'founders1.png': (2584797, '22553afca67674d66305ed1b70ca7c2450c11e12'),
    'founders2.png': (5283743, 'f48bd205c2e3f9fce2a808066cda6a5dac9556a5'),
    'founders3.png': (4506232, '4a0d7c3261b93aa218069a46bbf14f2c6fc0eb8f'),
    'founders4.png': (4018485, 'c3a9a54d86c3919e440cbf27ca5ae2abc3b08c5c'),
    'founders5.png': (2859154, 'cc0eb0ea3d71669e613c4f7858e86dca733cb276'),
    'mary.png': (996420, '83e8cb9b4b914a92f74b95342a60bb1e9bc84413'),
    'mastercard.png': (23344, 'd43a190254d2994514e0ae8d000bbce299d1f9ea'),
    'paypal.png': (14660, 'b048dd5c9078029f2650c924766ff501e08a6759'),
    'profile.png': (16943, 'c2a96665efc6170827f29c4960b60cb377906fc4'),
    'ps.png': (16117, '5c12485dfd8df8bd449ff625fdb0300e5ac641c5'),
    'simcoe.png': (4538766, 'd2ca943c79c5826ecf6aa639a1aa5b743cdc0aa3'),
    'visa.jpg': (31539, 'e076c32cf485b5e94e1f2b65bec8760ff3e86fe7'),
}


def matches(path, size, object_id):
    if not path.is_file() or path.stat().st_size != size:
        return False
    digest = hashlib.sha1(f'blob {size}\0'.encode('ascii'))
    with path.open('rb') as source:
        for chunk in iter(lambda: source.read(128 * 1024), b''):
            digest.update(chunk)
    return digest.hexdigest() == object_id


def restore_image(name, size, object_id, destination, opener=urlopen):
    path = destination / name
    if matches(path, size, object_id):
        return 'verified'
    request = Request(BASE_URL + name, headers={'User-Agent': 'ParkShare-course-demo'})
    temporary = None
    try:
        with opener(request, timeout=45) as response:
            with tempfile.NamedTemporaryFile(dir=destination, delete=False) as output:
                temporary = Path(output.name)
                received = 0
                for chunk in iter(lambda: response.read(128 * 1024), b''):
                    received += len(chunk)
                    if received > size:
                        raise ValueError(f'{name} exceeds its expected size')
                    output.write(chunk)
        if not matches(temporary, size, object_id):
            raise ValueError(f'{name} did not match its original Git blob')
        os.replace(temporary, path)
        return 'restored'
    finally:
        if temporary is not None and temporary.exists():
            temporary.unlink()


def main():
    IMAGE_DIR.mkdir(parents=True, exist_ok=True)
    for name, (size, object_id) in IMAGES.items():
        status = restore_image(name, size, object_id, IMAGE_DIR)
        print(f'{status}: {name}')


if __name__ == '__main__':
    main()

