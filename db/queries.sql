-- Q1 : requête de PowerDNS
ANALYZE SELECT content, ttl FROM records
WHERE name = 'www.site1234.ensmr' AND type = 'A';

-- Q2 : jointure des 3 tables pour un propriétaire
ANALYZE SELECT o.nom, d.name, r.type, r.content
FROM owners o
JOIN domains d ON d.owner_id = o.id
JOIN records r ON r.domain_id = d.id
WHERE o.email = 'user42@example.com';

-- Q3 : domaines qui expirent dans 30 jours
ANALYZE SELECT name, expires_at FROM domains
WHERE expires_at BETWEEN CURDATE() AND CURDATE() + INTERVAL 30 DAY;