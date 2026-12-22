from hashlib import sha256

message = b"abc"
digest = sha256(message).hexdigest()
assert digest == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
assert sha256(b"abd").hexdigest() != digest
print(f"SHA-256: {digest}")
print("Değişen bayt için özet farkı doğrulandı.")
