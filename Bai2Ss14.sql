DELIMITER //
-- Xóa thủ tục cũ nếu đã tồn tại
DROP PROCEDURE IF EXISTS TransferBed //
CREATE PROCEDURE TransferBed(IN p_patient_id INT, IN p_new_bed_id INT)
BEGIN
    -- Khai báo Exception Handler: Tự động bắt mọi lỗi (SQLEXCEPTION) xảy ra trong khối lệnh
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        -- Báo lỗi và HOÀN TÁC TOÀN BỘ thay đổi (bệnh nhân vẫn ở giường cũ)
        ROLLBACK;
        RESIGNAL; -- Trả lỗi về cho ứng dụng/server để ghi log hoặc cảnh báo
    END;
    -- Khởi tạo Transaction
    START TRANSACTION;
        -- Thao tác 1: Giải phóng giường cũ
        UPDATE Beds 
        SET patient_id = NULL 
        WHERE patient_id = p_patient_id;
        -- Thao tác 2: Gán giường mới
        UPDATE Beds 
        SET patient_id = p_patient_id 
        WHERE bed_id = p_new_bed_id;
    -- Nếu cả 2 lệnh trên đều chạy suôn sẻ, XÁC NHẬN LƯU thay đổi vào cơ sở dữ liệu
    COMMIT;
END //

DELIMITER ;