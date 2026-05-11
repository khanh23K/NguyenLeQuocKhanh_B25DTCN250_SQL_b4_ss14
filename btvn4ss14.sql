use ss14;
CREATE TABLE patients (
    id INT PRIMARY KEY,
    patient_name VARCHAR(100),
    debt DECIMAL(10,2)
);
CREATE TABLE wallets (
    patient_id INT PRIMARY KEY,
    balance DECIMAL(10,2),
    FOREIGN KEY (patient_id) REFERENCES patients(id)
);
INSERT INTO patients
VALUES
(1, 'Nguyen Van A', 500000);

INSERT INTO wallets
VALUES
(1, 300000);
DELIMITER $$

CREATE PROCEDURE pay_medical_bill(
    IN p_patient_id INT,
    IN p_amount DECIMAL(10,2),
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_balance DECIMAL(10,2);
    DECLARE v_debt DECIMAL(10,2);

    -- Bắt lỗi hệ thống SQL
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Lỗi hệ thống, giao dịch đã hoàn tác';
    END;

    START TRANSACTION;

    -- Kiểm tra số tiền âm hoặc bằng 0
    IF p_amount <= 0 THEN

        ROLLBACK;

        SET p_message = 'Lỗi: Số tiền thanh toán không hợp lệ';

    ELSE

        -- Lấy dữ liệu ví và công nợ
        SELECT balance
        INTO v_balance
        FROM wallets
        WHERE patient_id = p_patient_id;

        SELECT debt
        INTO v_debt
        FROM patients
        WHERE id = p_patient_id;

        -- Kiểm tra đủ tiền không
        IF v_balance < p_amount THEN

            ROLLBACK;

            SET p_message = 'Lỗi: Số dư ví không đủ';

        ELSE

            -- Trừ tiền ví
            UPDATE wallets
            SET balance = balance - p_amount
            WHERE patient_id = p_patient_id;

            -- Giảm công nợ
            UPDATE patients
            SET debt = debt - p_amount
            WHERE id = p_patient_id;

            COMMIT;

            SET p_message = 'Thanh toán thành công';

        END IF;

    END IF;

END $$

DELIMITER ;
CALL pay_medical_bill(1, 100000, @msg);

SELECT @msg;