-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: mysql:3306
-- Generation Time: Nov 22, 2026 at 02:36 PM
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
(1, 5, 4, '2026-11-22', '2026-12-06', 'Returned');

-- --------------------------------------------------------

--
-- Table structure for table `Issue_Transactions`
--

CREATE TABLE `Issue_Transactions` (
  `issue_id` int NOT NULL,
  `book_id` int NOT NULL,
  `user_id` int NOT NULL,
  `issue_date` date NOT NULL,
  `due_date` date NOT NULL,
  `status` varchar(20) DEFAULT 'Issued'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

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
(1, 1, '2026-11-22', 0.00);

-- --------------------------------------------------------

--
-- Table structure for table `Return_Transactions`
--

CREATE TABLE `Return_Transactions` (
  `return_id` int NOT NULL,
  `issue_id` int NOT NULL,
  `return_date` date NOT NULL,
  `fine` decimal(8,2) DEFAULT '0.00'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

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
-- Indexes for table `Issue_Books`
--
ALTER TABLE `Issue_Books`
  ADD PRIMARY KEY (`Issue_ID`),
  ADD KEY `Book_ID` (`Book_ID`),
  ADD KEY `User_ID` (`User_ID`);

--
-- Indexes for table `Issue_Transactions`
--
ALTER TABLE `Issue_Transactions`
  ADD PRIMARY KEY (`issue_id`),
  ADD KEY `book_id` (`book_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `Return_Books`
--
ALTER TABLE `Return_Books`
  ADD PRIMARY KEY (`Return_ID`),
  ADD UNIQUE KEY `Issue_ID` (`Issue_ID`);

--
-- Indexes for table `Return_Transactions`
--
ALTER TABLE `Return_Transactions`
  ADD PRIMARY KEY (`return_id`),
  ADD UNIQUE KEY `issue_id` (`issue_id`);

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
-- AUTO_INCREMENT for table `Issue_Books`
--
ALTER TABLE `Issue_Books`
  MODIFY `Issue_ID` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `Issue_Transactions`
--
ALTER TABLE `Issue_Transactions`
  MODIFY `issue_id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `Return_Books`
--
ALTER TABLE `Return_Books`
  MODIFY `Return_ID` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `Return_Transactions`
--
ALTER TABLE `Return_Transactions`
  MODIFY `return_id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `Users`
--
ALTER TABLE `Users`
  MODIFY `User_ID` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `Issue_Books`
--
ALTER TABLE `Issue_Books`
  ADD CONSTRAINT `Issue_Books_ibfk_1` FOREIGN KEY (`Book_ID`) REFERENCES `Books` (`Book_ID`),
  ADD CONSTRAINT `Issue_Books_ibfk_2` FOREIGN KEY (`User_ID`) REFERENCES `Users` (`User_ID`);

--
-- Constraints for table `Issue_Transactions`
--
ALTER TABLE `Issue_Transactions`
  ADD CONSTRAINT `Issue_Transactions_ibfk_1` FOREIGN KEY (`book_id`) REFERENCES `Books` (`Book_ID`),
  ADD CONSTRAINT `Issue_Transactions_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `Users` (`User_ID`);

--
-- Constraints for table `Return_Books`
--
ALTER TABLE `Return_Books`
  ADD CONSTRAINT `Return_Books_ibfk_1` FOREIGN KEY (`Issue_ID`) REFERENCES `Issue_Books` (`Issue_ID`);

--
-- Constraints for table `Return_Transactions`
--
ALTER TABLE `Return_Transactions`
  ADD CONSTRAINT `Return_Transactions_ibfk_1` FOREIGN KEY (`issue_id`) REFERENCES `Issue_Transactions` (`issue_id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
