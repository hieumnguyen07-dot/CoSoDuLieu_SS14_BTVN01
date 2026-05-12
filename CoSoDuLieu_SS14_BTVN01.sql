USE RikkeiClinicDB;

CALL PayHospitalFee(1, 100000); 

SELECT * FROM Wallets 
WHERE patient_id = 1; 

SELECT * FROM Patient_Invoices 
WHERE patient_id = 1; 

DELIMITER //

DROP PROCEDURE IF EXISTS PayHospitalFee;

DELIMITER //

CREATE PROCEDURE PayHospitalFee(
    IN p_patient_id INT, 
    IN p_amount DECIMAL(18,2)
)
BEGIN
    DECLARE v_current_balance DECIMAL(18,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION 
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi hệ thống: Giao dịch thanh toán đã được hoàn tác để bảo vệ tiền của bệnh nhân!';
    END;

    START TRANSACTION;
    SELECT balance INTO v_current_balance FROM Wallets WHERE patient_id = p_patient_id;
    
    IF v_current_balance < p_amount THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Thất bại: Số dư ví không đủ để thanh toán!';
    END IF;

    UPDATE Wallets 
    SET balance = balance - p_amount 
    WHERE patient_id = p_patient_id;

    UPDATE Patient_Invoices 
    SET total_due = total_due - p_amount 
    WHERE patient_id = p_patient_id;

    COMMIT;
    SELECT 'Thành công: Đã khấu trừ ví và giảm nợ viện phí.' AS Result;
END //

DELIMITER ;