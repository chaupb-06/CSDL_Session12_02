drop table if exists sales;
drop table if exists products;

create table products (
    product_id serial primary key,
    name varchar(50),
    stock int
);

create table sales (
    sale_id serial primary key,
    product_id int references products(product_id),
    quantity int
);

create or replace function check_stock_before_insert()
returns trigger
as $$
declare
    current_stock int;
begin
    select stock
    into current_stock
    from products
    where product_id = new.product_id;

    if current_stock is null then
        raise exception 'product not found';
    end if;

    if new.quantity > current_stock then
        raise exception 'not enough stock. available: %, requested: %',
            current_stock, new.quantity;
    end if;

    return new;
end;
$$ language plpgsql;

create trigger trg_check_stock
before insert on sales
for each row
execute function check_stock_before_insert();

insert into products(name, stock) values
('laptop a', 10),
('phone b', 5),
('tablet c', 20);

-- insert hop le
insert into sales(product_id, quantity) values
(1, 3),
(2, 5);

-- insert vuot ton kho (se bi loi)
insert into sales(product_id, quantity) values
(1, 20),
(2, 6);
