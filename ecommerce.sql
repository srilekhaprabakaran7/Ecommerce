-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: mysql:3306
-- Generation Time: Nov 26, 2026 at 02:09 PM
-- Server version: 8.4.13
-- PHP Version: 8.3.36

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `ecommerce`
--

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`root`@`%` PROCEDURE `sp_issue_book` (IN `p_book_id` INT, IN `p_user_id` INT, IN `p_due_date` DATE)   BEGIN
    DECLARE v_available INT DEFAULT NULL;
    DECLARE v_user_exists INT DEFAULT 0;
    DECLARE v_issue_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_due_date IS NULL OR p_due_date <= CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid due date';
    END IF;

    SELECT COUNT(*) INTO v_user_exists
    FROM Users
    WHERE User_ID = p_user_id;

    IF v_user_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'User not found';
    END IF;

    SELECT Available INTO v_available
    FROM Books
    WHERE Book_ID = p_book_id
    FOR UPDATE;

    IF v_available IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Book not found';
    END IF;

    IF v_available <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Book is not available';
    END IF;

    UPDATE Books
    SET Available = Available - 1
    WHERE Book_ID = p_book_id;

    INSERT INTO Book_Transactions
    (Book_ID, User_ID, Issue_Date, Due_Date, Status, Return_Date, Fine)
    VALUES
    (p_book_id, p_user_id, CURDATE(), p_due_date,
     'Issued', NULL, 0.00);

    SET v_issue_id = LAST_INSERT_ID();

    COMMIT;

    SELECT v_issue_id AS Issue_ID,
           'Book issued successfully' AS Message;
END$$

CREATE DEFINER=`root`@`%` PROCEDURE `sp_return_book` (IN `p_issue_id` INT, IN `p_fine_per_day` DECIMAL(8,2))   BEGIN
    DECLARE v_book_id INT;
    DECLARE v_due_date DATE;
    DECLARE v_status VARCHAR(20);
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_fine DECIMAL(8,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_fine_per_day IS NULL OR p_fine_per_day < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid fine rate';
    END IF;

    SELECT COUNT(*) INTO v_exists
    FROM Book_Transactions
    WHERE Issue_ID = p_issue_id;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Issue record not found';
    END IF;

    SELECT Book_ID, Due_Date, Status
    INTO v_book_id, v_due_date, v_status
    FROM Book_Transactions
    WHERE Issue_ID = p_issue_id
    FOR UPDATE;

    IF v_status <> 'Issued' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Book already returned';
    END IF;

    SET v_fine =
        GREATEST(DATEDIFF(CURDATE(), v_due_date), 0)
        * p_fine_per_day;

    UPDATE Books
    SET Available = Available + 1
    WHERE Book_ID = v_book_id;

    UPDATE Book_Transactions
    SET Status = 'Returned',
        Return_Date = CURDATE(),
        Fine = v_fine
    WHERE Issue_ID = p_issue_id;

    COMMIT;

    SELECT p_issue_id AS Issue_ID,
           v_book_id AS Book_ID,
           v_fine AS Fine,
           'Book returned successfully' AS Message;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `Books`
--

CREATE TABLE `Books` (
  `Book_ID` int NOT NULL,
  `Book_Name` varchar(100) NOT NULL,
  `Author` varchar(100) DEFAULT NULL,
  `Publisher` varchar(100) DEFAULT NULL,
  `Category` varchar(50) DEFAULT NULL,
  `Quantity` int NOT NULL,
  `Available` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `Books`
--

INSERT INTO `Books` (`Book_ID`, `Book_Name`, `Author`, `Publisher`, `Category`, `Quantity`, `Available`) VALUES
(5, 'Wings of Fire', 'A.P.J. Abdul Kalam', 'Universities Press', 'Biography', 5, 5),
(6, 'The Alchemist', 'Paulo Coelho', 'HarperCollins', 'Fiction', 4, 4),
(7, 'Atomic Habits', 'James Clear', 'Penguin', 'Self Help', 6, 6),
(8, 'Rich Dad Poor Dad', 'Robert Kiyosaki', 'Plata Publishing', 'Finance', 3, 3),
(9, 'Harry Potter', 'J.K. Rowling', 'Bloomsbury', 'Fantasy', 5, 5),
(10, 'The Guide', 'R.K. Narayan', 'Indian Thought Publications', 'Fiction', 4, 4),
(11, 'Think and Grow Rich', 'Napoleon Hill', 'Fingerprint Publishing', 'Motivation', 3, 3),
(12, 'The Discovery of India', 'Jawaharlal Nehru', 'Oxford University Press', 'History', 2, 2),
(13, 'Ponniyin Selvan', 'Kalki', 'Vikatan', 'Tamil Literature', 5, 5),
(14, 'Thirukkural', 'Thiruvalluvar', 'Tamil Publications', 'Tamil Literature', 10, 10);

-- --------------------------------------------------------

--
-- Table structure for table `Book_Transactions`
--

CREATE TABLE `Book_Transactions` (
  `Issue_ID` int NOT NULL,
  `Book_ID` int NOT NULL,
  `User_ID` int NOT NULL,
  `Issue_Date` date NOT NULL,
  `Due_Date` date NOT NULL,
  `Status` varchar(20) NOT NULL DEFAULT 'Issued',
  `Return_Date` date DEFAULT NULL,
  `Fine` decimal(8,2) NOT NULL DEFAULT '0.00'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `Book_Transactions`
--

INSERT INTO `Book_Transactions` (`Issue_ID`, `Book_ID`, `User_ID`, `Issue_Date`, `Due_Date`, `Status`, `Return_Date`, `Fine`) VALUES
(1, 5, 4, '2026-11-22', '2026-12-06', 'Returned', '2026-11-22', 0.00),
(2, 5, 4, '2026-11-24', '2026-12-08', 'Returned', '2026-11-24', 0.00),
(3, 5, 4, '2026-11-24', '2026-12-01', 'Returned', '2026-11-24', 0.00),
(4, 5, 4, '2026-11-26', '2026-12-10', 'Returned', '2026-11-26', 0.00);

-- --------------------------------------------------------

--
-- Table structure for table `Issue_Books`
--

CREATE TABLE `Issue_Books` (
  `Issue_ID` int NOT NULL,
  `Book_ID` int DEFAULT NULL,
  `User_ID` int DEFAULT NULL,
  `Issue_Date` date DEFAULT NULL,
  `Due_Date` date DEFAULT NULL,
  `Status` varchar(20) DEFAULT 'Issued'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `Issue_Books`
--

INSERT INTO `Issue_Books` (`Issue_ID`, `Book_ID`, `User_ID`, `Issue_Date`, `Due_Date`, `Status`) VALUES
(1, 5, 4, '2026-11-22', '2026-12-06', 'Returned'),
(2, 5, 4, '2026-11-24', '2026-12-08', 'Returned'),
(3, 5, 4, '2026-11-24', '2026-12-01', 'Returned');

-- --------------------------------------------------------

--
-- Table structure for table `Return_Books`
--

CREATE TABLE `Return_Books` (
  `Return_ID` int NOT NULL,
  `Issue_ID` int DEFAULT NULL,
  `Return_Date` date DEFAULT NULL,
  `Fine` decimal(8,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `Return_Books`
--

INSERT INTO `Return_Books` (`Return_ID`, `Issue_ID`, `Return_Date`, `Fine`) VALUES
(1, 1, '2026-11-22', 0.00),
(2, 2, '2026-11-24', 0.00),
(3, 3, '2026-11-24', 0.00);

-- --------------------------------------------------------

--
-- Table structure for table `Users`
--

CREATE TABLE `Users` (
  `User_ID` int NOT NULL,
  `User_Name` varchar(100) NOT NULL,
  `Email` varchar(100) DEFAULT NULL,
  `Phone` varchar(15) DEFAULT NULL,
  `Address` varchar(200) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `Users`
--

INSERT INTO `Users` (`User_ID`, `User_Name`, `Email`, `Phone`, `Address`) VALUES
(4, 'Arun Kumar', 'arun@gmail.com', '9876543210', 'Chennai'),
(5, 'Priya Sharma', 'priya@gmail.com', '9876543211', 'Madhavaram'),
(6, 'Karthik Raj', 'karthik@gmail.com', '9876543212', 'Ambattur'),
(7, 'Divya S', 'divya@gmail.com', '9876543213', 'Anna Nagar'),
(8, 'Rahul Kumar', 'rahul@gmail.com', '9876543214', 'Tambaram');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `Books`
--
ALTER TABLE `Books`
  ADD PRIMARY KEY (`Book_ID`);

--
-- Indexes for table `Book_Transactions`
--
ALTER TABLE `Book_Transactions`
  ADD PRIMARY KEY (`Issue_ID`),
  ADD KEY `fk_transaction_book` (`Book_ID`),
  ADD KEY `fk_transaction_user` (`User_ID`);

--
-- Indexes for table `Issue_Books`
--
ALTER TABLE `Issue_Books`
  ADD PRIMARY KEY (`Issue_ID`),
  ADD KEY `Book_ID` (`Book_ID`),
  ADD KEY `User_ID` (`User_ID`);

--
-- Indexes for table `Return_Books`
--
ALTER TABLE `Return_Books`
  ADD PRIMARY KEY (`Return_ID`),
  ADD UNIQUE KEY `Issue_ID` (`Issue_ID`);

--
-- Indexes for table `Users`
--
ALTER TABLE `Users`
  ADD PRIMARY KEY (`User_ID`),
  ADD UNIQUE KEY `Email` (`Email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `Books`
--
ALTER TABLE `Books`
  MODIFY `Book_ID` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT for table `Book_Transactions`
--
ALTER TABLE `Book_Transactions`
  MODIFY `Issue_ID` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `Issue_Books`
--
ALTER TABLE `Issue_Books`
  MODIFY `Issue_ID` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `Return_Books`
--
ALTER TABLE `Return_Books`
  MODIFY `Return_ID` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `Users`
--
ALTER TABLE `Users`
  MODIFY `User_ID` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `Book_Transactions`
--
ALTER TABLE `Book_Transactions`
  ADD CONSTRAINT `fk_transaction_book` FOREIGN KEY (`Book_ID`) REFERENCES `Books` (`Book_ID`),
  ADD CONSTRAINT `fk_transaction_user` FOREIGN KEY (`User_ID`) REFERENCES `Users` (`User_ID`);

--
-- Constraints for table `Issue_Books`
--
ALTER TABLE `Issue_Books`
  ADD CONSTRAINT `Issue_Books_ibfk_1` FOREIGN KEY (`Book_ID`) REFERENCES `Books` (`Book_ID`),
  ADD CONSTRAINT `Issue_Books_ibfk_2` FOREIGN KEY (`User_ID`) REFERENCES `Users` (`User_ID`);

--
-- Constraints for table `Return_Books`
--
ALTER TABLE `Return_Books`
  ADD CONSTRAINT `Return_Books_ibfk_1` FOREIGN KEY (`Issue_ID`) REFERENCES `Issue_Books` (`Issue_ID`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
