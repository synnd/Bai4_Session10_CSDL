create table pharmacy_inventory(
	inventory_id int auto_increment primary key,
    drug_name varchar(255),
    batch_number varchar(50),
    expiry_date date,
    quantity int
);
insert into pharmacy_inventory (drug_name, batch_number, expiry_date, quantity) values
('paracetamol 500mg', 'lot2024a', '2026-12-31', 1000),
('amoxicillin 250mg', 'lot2024b', '2027-05-15', 500),
('ibuprofen 400mg', 'lot2024c', '2026-10-20', 200),
('omeprazole 20mg', 'lot2024d', '2026-08-01', 800),
('vitamin c 1000mg', 'lot2024e', '2027-11-30', 1500);
-- Trường hợp 1  : Tạo 2 index độc lập 
create index idx_drug_name on pharmacy_inventory(drug_name);
create index idx_expiry_date on pharmacy_inventory(expiry_date);
drop index idx_expiry_date on pharmacy_inventory;
-- ->-> Table scan on pharmacy_inventory  (cost=0.75 rows=5) 
-- (actual time=0.0521..0.0619 rows=5 loops=1)
 
-- Trường hợp 2 
create index idx_drug_expiry on pharmacy_inventory(drug_name, expiry_date);
drop index idx_drug_expiry on pharmacy_inventory ;
-- -> Table scan on pharmacy_inventory  (cost=0.75 rows=5) 
-- (actual time=0.0615..0.075 rows=5 loops=1)
 
explain analyze select * from pharmacy_inventory ;

-- Hiện tượng index bị vô hiệu hóa khi sử dụng LIKE 
-- Do trong mySQL index mặc định sử dụng cấu trúc B-Tree  ,dữ liệu được sắp xếp theot hứ tự từ trái sang phái
-- Khi  tìm like 'para%', hệ thống có thể dò theo nhánh có chữ "p", rồi "a", "r", "a" rất nhanh.
-- Nhưng dùng like '%acetamol' hoặc like '%cetamo%' Do B-Tree không biết phải bắt đầu rẽ vào nhánh nào từ gốc của cây
-- nên nó thực hiện Full Table Scan làm chi index bị vô hiệu hóa

-- Giải pháp: Sử dụng Full-text Search tạo ra một "từ điển" (inverted index) chia nhỏ các từ khóa.
-- tạo fulltext index
create fulltext index ft_idx_drug_name on pharmacy_inventory(drug_name);

-- câu lệnh tìm kiếm
select * from pharmacy_inventory 
where match(drug_name) against('paracetamol' in natural language mode);