
--Για τις στήλες 'price' και 'adjusted_price' του πίνακα calendar και τη στήλη 'price' του πίνακα listing κάναμε ένα data cleaning μετά την 
--εισαγωγή τους στη βάση. Οι στήλες αυτές είχαν , εκτός από την αριθμητική τιμή , το σύμβολο του δολαρίου και κόμμα στις χιλιάδες. 
--Αυτά έπρεπε να αφαιρεθούν πριν την μετατροπή των στηλών σε float , το οποίο χρειάζεται για να επιστραφούν οι σωστές τιμές στα αντίστοιχα queries


--Αφαίρεση δολαρίου και κόμμα 
UPDATE calendar
SET price = REPLACE(REPLACE(price, '$', ''), ',', '');

UPDATE calendar
SET adjusted_price = REPLACE(REPLACE(adjusted_price, '$', ''), ',', '');

UPDATE listings
SET price = REPLACE(REPLACE(price, '$', ''), ',', '');

--Μετατροπή της στήλης από varchar σε float

ALTER TABLE calendar
ALTER COLUMN price FLOAT;

ALTER TABLE calendar
ALTER COLUMN adjusted_price FLOAT;

ALTER TABLE listings
ALTER COLUMN price FLOAT;


--------------------------------------EΡΩΤΗΜΑΤΑ--------------------------------------
--1. Πόσα καταλύματα υπάρχουν;

SELECT COUNT (*) AS number_of_listings FROM listings;

--2. Πόσες αξιολογήσεις έχουν γίνει;

SELECT COUNT (*) AS number_of_reviews FROM reviews ;

--3. Πόσες κρατήσεις έχουν γίνει;

SELECT COUNT (*) AS number_of_bookings FROM calendar WHERE available= '0' ;

--4. Πόσοι μοναδικοί οικοδεσπότες υπάρχουν;

SELECT COUNT (DISTINCT host_id) AS number_of_hosts FROM listings ;

--5. Ποιες είναι οι μοναδικές περιοχές που προσφέρονται τα καταλύματα;

SELECT  DISTINCT neighbourhood_cleansed FROM listings ;

--6. Ποιο είναι το ποσοστό καταλυμάτων ανά περιοχή; 

SELECT DISTINCT neighbourhood_cleansed, COUNT(*) * 100.0/(SELECT COUNT(*) FROM listings) 
AS number_of_listings FROM listings
GROUP BY neighbourhood_cleansed;

--7. Ποιος τύπος οικοδεσπότη (superhost/nonsuperhost) έχει τα περισσότερα καταλύματα;

SELECT TOP 1
host_is_superhost,
COUNT(*) AS number_of_listings
FROM listings
GROUP BY host_is_superhost
ORDER BY number_of_listings DESC;

--8. Πόσα καταλύματα έχει ο κάθε οικοδεσπότης (να φέρετε το όνομά του).

SELECT  COUNT(*) AS number_of_listings,host_id 
FROM listings 
GROUP BY host_id;


--9. Αντλήστε τα καταλύματα των οποίων η περιοχή που βρίσκονται ξεκινά από Π.

SELECT  * 
FROM listings 
WHERE neighbourhood_cleansed LIKE 'Π%';

--10. Αντλήστε τα καταλύματα των οποίων η τιμή είναι μεταξύ 0 και 100.

SELECT *
FROM listings
WHERE price BETWEEN 0 AND 100;

--11. Ποια καταλύματα δεν έχουν καμία αξιολόγηση; 

SELECT id FROM listings
WHERE id NOT IN (SELECT listing_id FROM reviews)

--12. Πόσοι οικοδεσπότες έχουν φωτογραφία προφίλ;

SELECT  COUNT(DISTINCT host_name) AS number_of_hosts_with_profile_pic
FROM listings 
WHERE host_has_profile_pic = '1' ;

--13. Ποια είναι η μέση τιμή ανά περιοχή (neighborhood);

SELECT AVG(price) AS average_price,neighbourhood
FROM listings
GROUP BY neighbourhood;

--14. Ποιος τύπος property έχει την μεγαλύτερη μέση τιμή;

SELECT TOP 1
AVG(price) AS average_price,property_type
FROM listings
GROUP BY property_type
ORDER BY average_price DESC;

--15. Ποιες περιοχές έχουν μέση τιμή μεγαλύτερη από 200 ευρώ ανά βραδιά;

SELECT AVG(price) AS average_price, neighbourhood
FROM listings
GROUP BY neighbourhood
HAVING AVG(price)>200;

--16. Πόσες κρατήσεις έχουν γίνει ανά τύπο property; 

SELECT listings.property_type,COUNT(*) AS number_of_bookings
FROM listings LEFT JOIN calendar ON listings.id = calendar.listing_id
GROUP BY listings.property_type
ORDER BY number_of_bookings DESC;

--17. Ποιος είναι ο τύπος δωματίου με τις περισσότερες αξιολογήσεις;

SELECT TOP 1 
listings.property_type,COUNT(reviews.id) AS number_of_reviews
FROM listings LEFT JOIN reviews ON listings.id = reviews.listing_id
GROUP BY listings.property_type
ORDER BY number_of_reviews DESC;

--18. Εμφανίστε την ονομασία ενός καταλύματος, την ονομασία του οικοδεσπότη, την τιμή, το πλήθος αξιολογήσεων, το πλήθος κρατήσεων.

SELECT listings.id,listings.name,listings.host_name,listings.price,r.number_of_reviews, c.number_of_bookings
FROM listings
LEFT JOIN (
    SELECT listing_id,
    COUNT(*) AS number_of_reviews
    FROM reviews
    GROUP BY listing_id
) r
ON listings.id = r.listing_id 

LEFT JOIN (
    SELECT listing_id,
    COUNT(*) AS number_of_bookings
    FROM calendar
    WHERE available = 1
    GROUP BY listing_id
) c 
ON listings.id = c.listing_id