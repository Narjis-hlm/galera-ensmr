import time
from backend.crud import *

n = int(time.time())
o = ajouter("owners", nom="Test", email=f"test{n}@example.com")
d = ajouter("domains", name=f"test{n}.ensmr", owner_id=o)
r = ajouter("records", domain_id=d, name=f"www.test{n}.ensmr",
            type="A", content="10.0.0.1")

print("Lecture :", lire("records", r))
modifier("records", r, content="10.0.0.2")
print("Jointure :", enregistrements_du_proprietaire(o))
supprimer("domains", d)
supprimer("owners", o)
print("Après suppression :", lire("records", r))