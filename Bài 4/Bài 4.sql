use rikkeiclinicdb;


-- đầu vào là: mã bệnh nhân và số tiền thanh toán (IN)
-- đầu ra : nếu lỗi: hiển thị thông báo số tiền không đủ hoặc lỗi lệ thống (Signal SQLSTATE)
-- 			Nếu thành côgn thì hiển thị thông báo thành công (SELECT)
-- -> hiển thị thông báo có thể dùng biến OUT trên phần khai báo rồi gán giá trị cho từng trường hợp

-- -> chọn chiến lược 2


DELIMITER //
CREATE PROCEDURE controlPrice(
	IN p_patient_id INT,
    IN p_price DECIMAL(18,2),
    OUT p_message varchar(255)
)
BEGIN
	DECLARE v_balance_price DECIMAL(18,2);
	DECLARE v_status Varchar(20);
    
	START TRANSACTION;
    
    SELECT balance, status INTO v_balance_price, v_status
    FROM wallets
    WHERE patient_id = p_patient_id;
    
	IF p_price <= 0 THEN 
		SET p_message = 'Lỗi: số tiền nhập khôgn hợp lệ';
    -- ở ví còn có status là ví bị khóa nữa nên em thêm vào luôn ạ
	ELSEIF v_status = 'Inactive' THEN
		SET p_message = 'Lỗi: Ví đã bị khóa';
	
    ELSEIF p_price > v_balance_price THEN
		SET p_message = 'Lỗi: số tiền không đủ';   
        
	ELSE
		START TRANSACTION;
    -- trừ tiền trong ví nếu hợp lệ
		UPDATE wallets
		SET balance = balance - p_price
		WHERE patient_id = p_patient_id;
		
		-- trừ tiền nợ
		UPDATE patient_invoices
		SET total_due = total_due - p_price
		WHERE patient_id = p_patient_id;
    
		COMMIT;
    
		SET p_message = 'Xử lý thành công!';
	END IF;
END //
DELIMITER ;


-- Test 1. giao dịch hợp lệ
CALL controlPrice(1, 20000, @p_message);
SELECT @p_message;

-- 2. Lỗi: số dư ví khôgn đủ
CALL controlPrice(2, 50000, @p_message);
SELECT @p_message;

-- 3. khi truyền vào tiền âm
CALL controlPrice(2, -50000, @p_message);
SELECT @p_message;


SELECT * FROM patient_invoices;
SELECT * FROM wallets;