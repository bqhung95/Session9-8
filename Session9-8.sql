-- Bảng Customers

DROP TABLE IF EXISTS s9.Customers CASCADE;

CREATE TABLE s9.Customers (
       customer_id SERIAL PRIMARY KEY,
       name VARCHAR(100) NOT NULL,
       total_spent NUMERIC(10, 2) DEFAULT 0
);

-- Bảng Orders

drop table if exists s9.orders;
CREATE TABLE s9.Orders (
                        order_id SERIAL PRIMARY KEY,
                        customer_id INT NOT NULL,
                        total_amount NUMERIC(10, 2) NOT NULL,
                        FOREIGN KEY (customer_id) REFERENCES s9.Customers(customer_id)
);

INSERT INTO s9.Customers (name, total_spent) VALUES
                  ('Nguyen Van A', 1000000),
                  ('Tran Thi B', 2500000),
                  ('Le Van C', 500000);

CREATE OR REPLACE PROCEDURE s9.add_order_and_update_customer(
    p_customer_id INT,
    p_amount NUMERIC
)
    LANGUAGE plpgsql
AS $$
DECLARE
    customer_exists INT;
    v_old_total NUMERIC;
    v_new_total NUMERIC;
BEGIN
    -- Kiểm tra khách hàng có tồn tại không
    SELECT COUNT(*) INTO customer_exists
    FROM s9.Customers
    WHERE customer_id = p_customer_id;

    IF customer_exists = 0 THEN
        RAISE EXCEPTION 'Khách hàng với ID % không tồn tại trong hệ thống', p_customer_id;
    END IF;

    -- Lấy total_spent hiện tại để kiểm tra
    SELECT total_spent INTO v_old_total
    FROM s9.Customers
    WHERE customer_id = p_customer_id;

    -- Tính tổng mới
    v_new_total := v_old_total + p_amount;

    -- Sử dụng transaction block để đảm bảo cả hai thao tác đều thành công hoặc đều thất bại
    BEGIN
        -- Thêm đơn hàng mới vào bảng Orders
        INSERT INTO s9.Orders (customer_id, total_amount)
        VALUES (p_customer_id, p_amount);

        -- Cập nhật total_spent trong bảng Customers
        UPDATE s9.Customers
        SET total_spent = v_new_total
        WHERE customer_id = p_customer_id;

        -- Thông báo thành công
        RAISE NOTICE 'Đã thêm đơn hàng thành công cho khách hàng ID %', p_customer_id;
        RAISE NOTICE 'Số tiền đơn hàng: %, Tổng chi tiêu trước: %, Tổng chi tiêu sau: %',
            p_amount, v_old_total, v_new_total;

    EXCEPTION
        WHEN OTHERS THEN
            RAISE EXCEPTION 'Lỗi khi thêm đơn hàng: %', SQLERRM;
    END;
END;
$$;

SELECT * FROM s9.Customers;
SELECT * FROM s9.Orders;


-- Trường hợp 1: Khách hàng tồn tại (customer_id = 1)
CALL s9.add_order_and_update_customer(1, 500000);

-- Trường hợp 2: Khách hàng tồn tại (customer_id = 2)
CALL s9.add_order_and_update_customer(2, 750000);

-- Trường hợp 3: Khách hàng KHÔNG tồn tại (customer_id = 99)
-- Sẽ báo lỗi
CALL s9.add_order_and_update_customer(99, 100000);
