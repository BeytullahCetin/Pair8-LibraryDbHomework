-- CREATE
insert into language (name) values ('Turkish');

insert into publisher (name, address) values ('publish1', 'afyon');
insert into publisher (name, address) values ('publish2', 'ankara');

insert into author (name)  values ('Recaizade Mahmut Ekrem');
insert into author (name)  values ('Isaac Asimov');

insert into translator (name) values ('Translator 1');

insert into book (title, isbn, publish_date, page_count, publisher_id, language_id)
values ('Araba Sevdası', '123123', '05-09-2025', '220', 1, 1);

insert into book (title, isbn, publish_date, page_count, publisher_id, language_id)
values ('Ben, Robot', '234543', '05-09-2025', '250', 1, 1);

insert into book_author (book_id, author_id) values (1,1);
insert into book_author (book_id, author_id) values (2,2);
insert into book_translator (book_id, translator_id) values (2,1);


insert into book_copy (book_id, acquisiton_date) values (1, '05-09-2025');
insert into book_copy (book_id, acquisiton_date) values (1, '05-09-2025');
insert into book_copy (book_id, acquisiton_date) values (1, '05-09-2025');

insert into book_copy (book_id, acquisiton_date) values (2, '05-09-2025');
insert into book_copy (book_id, acquisiton_date) values (2, '05-09-2025');

insert into customer (name, email, phone, register_date) 
values ('Beytullah Çetin', 'beytullah@mail.com', '5555555555', '05-09-2025')

insert into borrow (customer_id, book_copy_id, borrow_date, return_date)
values (1, 1, '05-09-2025', '09-20-2025');


-- UPDATE
update book b set page_count = 180 where b.id = 1;
update customer c set phone = '1231231231' where c.id = 1;

-- DELETE
delete from book_copy bc where bc.id = 2;


-- 10 Sorgu
-- 1) Müşterilerin ödünç aldığı kitap sayısını getir
SELECT c.name, COUNT(br.id) AS borrow_count
FROM public.customer c
LEFT JOIN public.borrow br ON br.customer_id = c.id
GROUP BY c.name;

-- 2) Yazarların kitap sayılarını getir
SELECT a.name, COUNT(ba.book_id) AS book_count
FROM public.author a
LEFT JOIN public.book_author ba ON ba.author_id = a.id
GROUP BY a.name;

-- 3) Her dilde kaç kitap olduğunu getir
SELECT l.name AS language, COUNT(b.id) AS book_count
FROM public.language l
LEFT JOIN public.book b ON b.language_id = l.id
GROUP BY l.name;

--4) En yüksek ödeme yapan müşteriler
SELECT c.name, SUM(p.amount) AS total_paid
FROM customer c
JOIN borrow bo ON c.id = bo.customer_id
JOIN fine f ON bo.id = f.borrow_id
JOIN payment p ON f.id = p.fine_id
GROUP BY c.id
ORDER BY total_paid DESC;

--5) Ortalama puanı 4 üzeri olan kitaplar
SELECT b.title, AVG(r.rating) AS avg_rating
FROM book b
JOIN review r ON b.id = r.book_id
GROUP BY b.id
HAVING AVG(r.rating) > 4;

-- 6) Kitapların aldığı ortalama puanı getir
SELECT b.title, AVG(r.rating) AS avg_rating
FROM public.book b
LEFT JOIN public.review r ON r.book_id = b.id
GROUP BY b.title;

-- 7) Çevirmenlerin çalıştıkları kitap sayısını getir
SELECT t.name, COUNT(bt.book_id) AS translated_books
FROM public.translator t
LEFT JOIN public.book_translator bt ON bt.translator_id = t.id
GROUP BY t.name;

--8) Her yayıncı için ortalama sayfa sayısı
SELECT p.name AS publisher, AVG(b.page_count) AS avg_pages
FROM publisher p
JOIN book b ON p.id = b.publisher_id
GROUP BY p.id
ORDER BY avg_pages DESC;

--9) En çok ödünç verilen kitap
SELECT b.title, COUNT(bo.id) AS borrow_count
FROM borrow bo
JOIN book_copy bc ON bo.book_copy_id = bc.id
JOIN book b ON bc.book_id = b.id
GROUP BY b.id
ORDER BY borrow_count DESC
LIMIT 1;

--10) Publisher'a göre kitapların toplam ödünç alınma sayılarını getir.
select p.name, COUNT(p.name) from publisher p
inner join book b on b.publisher_id = p.id
inner join book_copy bc on bc.book_id = b.id
inner join borrow bor on bor.book_copy_id = bc.id
group by p.name