#!/usr/bin/env bash

# Script for generating a CA root key as well as long term identitiy keys and certificates for a mTLS handshake between server and engineer

set -euo pipefail

#directory creation
mkdir -p firmware_gateway/certs firmware_client/certs
TMP_DIR=$(mktemp -d) #makes a temp directory with random name in tmp

trap "rm -rf $TMP_DIR" EXIT  # callback for when script exits or crashes, removes TMP_DIR

# Root CA private key gen
# using NIST P-256 as its hardware-accelerated on esp32
openssl ecparam -name prime256v1 -genkey -noout -out "$TMP_DIR/ca.key"

#X.509 root certificate creation
openssl req -x509 -new -nodes -key "$TMP_DIR/ca.key" -sha256 -days 365 -subj "/C=CA/ST=ON/O=FionaSec/CN=OT-Root-CA" -out "$TMP_DIR/ca.crt"

#gateway private key gen
openssl ecparam -name prime256v1 -genkey -noout -out firmware_gateway/certs/server.key

#gateway certificate signing request, bundles public key and information into file to be signed with server.key
openssl req -new -key firmware_gateway/certs/server.key -subj "/C=CA/ST=ON/O=FionaSec/CN=ot-gateway.local" -out "$TMP_DIR/server.csr"

#server certificate config, disables issuing sub-certificates, restricts to TLS handshake and key exchange and binds to esp32 soft-ap ip, could change once esp32 code completed, check back later
cat > "$TMP_DIR/server_ext.cnf" <<EOF
basicConstraints = CA:FALSE
keyUsage = digitalSignature, keyEncipherment
extendedKeyUsage = serverAuth
subjectAltName = DNS:ot-gateway.local,IP:192.168.4.1 
EOF

#signs csr with root ca key
openssl x509 -req -in "$TMP_DIR/server.csr" -CA "$TMP_DIR/ca.crt" -CAkey "$TMP_DIR/ca.key" -CAcreateserial -out firmware_gateway/certs/server.crt -days 365 -sha256 -extfile "$TMP_DIR/server_ext.cnf"


#now we do the same as above but for client certficate
openssl ecparam -name prime256v1 -genkey -noout -out firmware_client/certs/engineer.key

openssl req -new -key firmware_client/certs/engineer.key -subj "/C=CA/ST=ON/O=FionaSec/CN=engineer" -out "$TMP_DIR/engineer.csr"

cat > "$TMP_DIR/client_ext.cnf" <<EOF
basicConstraints = CA:FALSE
keyUsage = digitalSignature
extendedKeyUsage = clientAuth
EOF

openssl x509 -req -in "$TMP_DIR/engineer.csr" -CA "$TMP_DIR/ca.crt" -CAkey "$TMP_DIR/ca.key" -CAcreateserial -out firmware_client/certs/engineer.crt -days 365 -sha256 -extfile "$TMP_DIR/client_ext.cnf"


# Root CA certificate copied into firmware folders
cp "$TMP_DIR/ca.crt" firmware_gateway/certs/ca.crt
cp "$TMP_DIR/ca.crt" firmware_client/certs/ca.crt

#cleanup automated by trap (like a callback) at start of file