#!/usr/bin/env python3
"""
Script de récupération des clés publiques JWKS depuis un cluster Kubernetes.

Usage:
    python3 retrieve_publics_keys.py <cluster_name> <api_server_url> <token>

Output (JSON):
    {
        "cluster_name": "nom-du-cluster",
        "jwks_base64": "base64_encoded_jwks",
        "pem_base64": "base64_encoded_pem",
        "source": "jwks"
    }
"""

import json
import base64
import sys
import urllib.request
import ssl


def fetch_jwks(api_server_url, token):
    jwks_url = f"{api_server_url}/openid/v1/jwks"
    try:
        ctx = ssl.create_default_context()
        ctx.check_hostname = False
        ctx.verify_mode = ssl.CERT_NONE

        req = urllib.request.Request(jwks_url)
        req.add_header('Authorization', f'Bearer {token}')

        with urllib.request.urlopen(req, context=ctx) as response:
            return response.read().decode('utf-8')
    except Exception as e:
        print(json.dumps({"error": f"Failed to retrieve JWKS: {str(e)}"}), file=sys.stderr)
        sys.exit(1)


def parse_jwks(jwks_response):
    try:
        jwks = json.loads(jwks_response)
        if 'keys' not in jwks or len(jwks['keys']) == 0:
            print(json.dumps({"error": "No keys found in JWKS"}), file=sys.stderr)
            sys.exit(1)
    except Exception as e:
        print(json.dumps({"error": f"Failed to parse JWKS: {str(e)}"}), file=sys.stderr)
        sys.exit(1)

    for key in jwks.get('keys', []):
        if key.get('kty') == 'RSA':
            return key

    print(json.dumps({"error": "No RSA key found in JWKS"}), file=sys.stderr)
    sys.exit(1)


def b64_to_int(data):
    missing_padding = len(data) % 4
    if missing_padding:
        data += '=' * (4 - missing_padding)
    data = data.replace('-', '+').replace('_', '/')
    return int.from_bytes(base64.b64decode(data), 'big')


def int_to_bytes(n):
    return n.to_bytes((n.bit_length() + 7) // 8, 'big')


def der_encode_length(length):
    if length < 128:
        return bytes([length])
    length_bytes = int_to_bytes(length)
    return bytes([0x80 | len(length_bytes)]) + length_bytes


def der_encode_integer(n):
    n_bytes = int_to_bytes(n)
    if n_bytes[0] & 0x80:
        n_bytes = bytes([0x00]) + n_bytes
    return bytes([0x02]) + der_encode_length(len(n_bytes)) + n_bytes


def der_encode_sequence(data):
    return bytes([0x30]) + der_encode_length(len(data)) + data


def jwks_to_pem(rsa_key):
    try:
        n = b64_to_int(rsa_key['n'])
        e = b64_to_int(rsa_key['e'])

        rsa_pubkey = der_encode_sequence(der_encode_integer(n) + der_encode_integer(e))
        algorithm = bytes.fromhex('300d06092a864886f70d0101010500')
        bit_string = bytes([0x03]) + der_encode_length(len(rsa_pubkey) + 1) + bytes([0x00]) + rsa_pubkey
        spki = der_encode_sequence(algorithm + bit_string)

        pem = base64.b64encode(spki).decode('ascii')
        pem_lines = ['-----BEGIN PUBLIC KEY-----']
        for i in range(0, len(pem), 64):
            pem_lines.append(pem[i:i+64])
        pem_lines.append('-----END PUBLIC KEY-----')

        return '\n'.join(pem_lines)
    except Exception as e:
        print(json.dumps({"error": f"Failed to convert JWKS to PEM: {str(e)}"}), file=sys.stderr)
        sys.exit(1)


def main():
    if len(sys.argv) != 4:
        print(json.dumps({"error": "Usage: retrieve_publics_keys.py <cluster_name> <api_server_url> <token>"}), file=sys.stderr)
        sys.exit(1)

    cluster_name = sys.argv[1]
    api_server_url = sys.argv[2]
    token = sys.argv[3]

    jwks_response = fetch_jwks(api_server_url, token)
    rsa_key = parse_jwks(jwks_response)
    pem_key = jwks_to_pem(rsa_key)

    jwks_b64 = base64.b64encode(jwks_response.encode()).decode()
    pem_b64 = base64.b64encode(pem_key.encode()).decode()

    print(json.dumps({
        "cluster_name": cluster_name,
        "jwks_base64": jwks_b64,
        "pem_base64": pem_b64,
        "source": "jwks"
    }))


if __name__ == "__main__":
    main()
