CREATE DATABASE hospital_managerment;
USE hospital_managerment;
DROP DATABASE hospital_managerment;
-- Tạo bảng 
CREATE TABLE pantiens(
	patient_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(50) NOT NULL UNIQUE,
    gender VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL
);

CREATE TABLE doctors(
	doctor_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    specialty VARCHAR(100) NOT NULL,
    phone_number VARCHAR(50) NOT NULL UNIQUE,
    rating DECIMAL(2,1) DEFAULT 5.0 CHECK(rating BETWEEN 0.0 AND 5.0) 
);

CREATE TABLE appointments(
	appointment_id INT PRIMARY KEY,
    patient_id INT, 
    doctor_id INT,
    appointment_time DATETIME NOT NULL,
    fee INT,
    status ENUM('Booked','Completed','Cancelled'),
    FOREIGN KEY (patient_id) REFERENCES pantiens(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);

CREATE TABLE medical_records(
	record_id INT PRIMARY KEY,
    appointment_id INT,
    symptoms TEXT NOT NULL,
    diagnosis TEXT NOT NULL,
    prescription TEXT,
    record_date DATETIME DEFAULT(CURRENT_TIMESTAMP),
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
);

CREATE TABLE visit_log(
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    record_id INT,
    doctor_id INT,
    log_time DATETIME NOT NULL,
    note TEXT,
    FOREIGN KEY (record_id) REFERENCES medical_records(record_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);

-- Phần 2 
-- câu 1 
INSERT INTO patiens (patient_id, full_name, phone_number, gender, date_of_birth)
VALUES
(1,'Nguyen Thi Lan','0901234567','Femail','1999-03-12'),
(2,'Tran Van Minh','0902345678','Male','1996-11-25'),
(3,'Le Hoai Phuong','0903456789','Femail','2001-07-08'),
(4,'Pham Duc Anh','0984567890','Male','1998-01-19'),
(5,'Hoang Ngoc Mai','0975678901','Femail','2000-09-30');

INSERT INTO doctors (doctor_id, full_name, specialty, phone_number, rating)
VALUES
(1,'BS.Nguyen Van Hai','Noi','0931112223','4.8'),
(2,'BS.Tran Thu Ha','Nhi','092223334','5'),
(3,'BS.Le Quoc Tuan','Ngoai','0933334445','4.6'),
(4,'BS.Pham Minh Chau','Da lieu','0934445556','4.9'),
(5,'BS.Hoang Gia Bao','Tim mach','0935556667','4.7');

INSERT INTO appointments (appointment_id, patient_id, doctor_id, appointment_time, fee, status)
VALUES 
(7001,1,1,'2024-05-20 8:00:00',200000,'Booked'),
(7002,2,2,'2024-05-20 9:30:00',250000,'Completed'),
(7003,3,3,'2024-05-20 10:15:00',300000,'Booked'),
(7004,4,5,'2024-05-21 7:00:00',350000,'Completed'),
(7005,5,4,'2024-05-21 8:45:00',220000,'Cancelled');

INSERT INTO medical_records (record_id, appointment_id, symptoms, diagnosis, prescription, record_date)
VALUES 
(8001,7002,'Sốt cao, ho','Viêm họng','Paracetamol + Siro ho','2024-05-20 10:00:00'),
(8002,7004,'Đau ngực nhẹ','Theo dõi tim mạch','Vitamin + tái khám','2024-05-21 8:00:00'),
(8003,7001,'Đau bụng','Rối loạn tiêu hóa','Men tiêu hóa','2024-05-20 9:00:00'),
(8004,7003,'Đau vai gáy, ho','Cang cơ','Giảm đau + nghỉ ngơi','2024-05-20 11:00:00'),
(8005,7005,'Ngứa da','Dị ứng','Thuốc bôi ngoài da','2024-05-21 9:00:00');

INSERT INTO visit_log (log_id, record_id, doctor_id, log_time, note)
VALUES 
(1,8003,1,'2024-05-20 9:05:00','Đã khám lần đầu'),
(2,8001,2,'2024-05-20 10:05:00','Hoàn tất khám'),
(3,8004,3,'2024-05-20 11:10:00','Tư vấn vật lý trị liệu'),
(4,8002,5,'2024-05-21 8:10:00','Hướng dẫn tái khám'),
(5,8005,4,'2024-05-20 9:05:00','Bệnh nhân hủy hẹn');

-- câu 2
UPDATE appointments
SET fee = fee * 1.10
WHERE status = 'Completed'
AND patient_id IN (
	SELECT patient_id
    FROM pantiens
    WHERE YEAR(date_of_birth) < 2000
);

DELETE FROM visit_log
WHERE log_time > '2024-05-20';


-- Phần 3
-- câu 1
SELECT full_name, specialty, rating
FROM doctors
WHERE rating > 4.7 OR specialty = 'Nhi';

-- câu 2 
SELECT full_name, phone_number
FROM pantiens 
WHERE date_of_birth BETWEEN '1998-01-01' AND '2001-12-31'
AND phone_number LIKE '090%';

-- câu 3
SELECT appointment_id, appointment_time, fee
FROM appointments
ORDER BY fee DESC
LIMIT 2 OFFSET 2;

-- Phần 4 
-- câu 1
SELECT p.full_name, d.full_name, d.specialty, a.fee, a.appointment_time
FROM appointments AS a
INNER JOIN pantiens AS p
ON a.patient_id = p.patient_id
INNER JOIN doctors AS d
ON a.doctor_id = d.doctor_id;

-- câu 2
SELECT d.full_name, SUM(a.fee)
FROM doctors AS d
INNER JOIN appointments AS a
ON d.doctor_id = a.doctor_id
WHERE a.status = 'Completed'
GROUP BY d.doctor_id, d.full_name
HAVING SUM(a.fee) > 500000;

-- câu 3 
SELECT doctor_id, full_name, rating
FROM doctors
WHERE rating = (
	SELECT MAX(rating)
    FROM doctors
);

-- phần 5
-- câu 1 
CREATE INDEX idx_fee_status
ON appointments(fee, status);

-- câu 2
CREATE VIEW view_doctor AS 
SELECT d.full_name, COUNT(appointment_id), SUM(fee)
FROM doctors AS d
INNER JOIN appointments AS a
ON d.doctor_id = a.doctor_id
WHERE a.status <> 'Cancelled'
GROUP BY d.doctor_id, d.full_name;

-- Phần 6 
-- câu 1 
DELIMITER //
	CREATE TRIGGER trigger_after_update_appointments
    AFTER UPDATE ON appointments
    FOR EACH ROW 
    BEGIN
		
    END //
DELIMITER ;




