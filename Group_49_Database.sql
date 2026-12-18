-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Apr 13, 2026 at 04:01 AM
-- Server version: 11.6.2-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `happypaws`
--

-- --------------------------------------------------------

--
-- Table structure for table `auth_group`
--

CREATE TABLE `auth_group` (
  `id` int(11) NOT NULL,
  `name` varchar(150) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `auth_group_permissions`
--

CREATE TABLE `auth_group_permissions` (
  `id` bigint(20) NOT NULL,
  `group_id` int(11) NOT NULL,
  `permission_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `auth_permission`
--

CREATE TABLE `auth_permission` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `content_type_id` int(11) NOT NULL,
  `codename` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `auth_permission`
--

INSERT INTO `auth_permission` (`id`, `name`, `content_type_id`, `codename`) VALUES
(1, 'Can add log entry', 1, 'add_logentry'),
(2, 'Can change log entry', 1, 'change_logentry'),
(3, 'Can delete log entry', 1, 'delete_logentry'),
(4, 'Can view log entry', 1, 'view_logentry'),
(5, 'Can add permission', 3, 'add_permission'),
(6, 'Can change permission', 3, 'change_permission'),
(7, 'Can delete permission', 3, 'delete_permission'),
(8, 'Can view permission', 3, 'view_permission'),
(9, 'Can add group', 2, 'add_group'),
(10, 'Can change group', 2, 'change_group'),
(11, 'Can delete group', 2, 'delete_group'),
(12, 'Can view group', 2, 'view_group'),
(13, 'Can add user', 4, 'add_user'),
(14, 'Can change user', 4, 'change_user'),
(15, 'Can delete user', 4, 'delete_user'),
(16, 'Can view user', 4, 'view_user'),
(17, 'Can add content type', 5, 'add_contenttype'),
(18, 'Can change content type', 5, 'change_contenttype'),
(19, 'Can delete content type', 5, 'delete_contenttype'),
(20, 'Can view content type', 5, 'view_contenttype'),
(21, 'Can add user_happypaws', 6, 'add_user_happypaws'),
(22, 'Can change user_happypaws', 6, 'change_user_happypaws'),
(23, 'Can delete user_happypaws', 6, 'delete_user_happypaws'),
(24, 'Can view user_happypaws', 6, 'view_user_happypaws'),
(25, 'Can add session', 7, 'add_session'),
(26, 'Can change session', 7, 'change_session'),
(27, 'Can delete session', 7, 'delete_session'),
(28, 'Can view session', 7, 'view_session'),
(29, 'Can add user', 11, 'add_user'),
(30, 'Can change user', 11, 'change_user'),
(31, 'Can delete user', 11, 'delete_user'),
(32, 'Can view user', 11, 'view_user'),
(33, 'Can add feedback', 8, 'add_feedback'),
(34, 'Can change feedback', 8, 'change_feedback'),
(35, 'Can delete feedback', 8, 'delete_feedback'),
(36, 'Can view feedback', 8, 'view_feedback'),
(37, 'Can add shelter', 10, 'add_shelter'),
(38, 'Can change shelter', 10, 'change_shelter'),
(39, 'Can delete shelter', 10, 'delete_shelter'),
(40, 'Can view shelter', 10, 'view_shelter'),
(41, 'Can add product_form', 9, 'add_product_form'),
(42, 'Can change product_form', 9, 'change_product_form'),
(43, 'Can delete product_form', 9, 'delete_product_form'),
(44, 'Can view product_form', 9, 'view_product_form'),
(45, 'Can add order_table', 12, 'add_order_table'),
(46, 'Can change order_table', 12, 'change_order_table'),
(47, 'Can delete order_table', 12, 'delete_order_table'),
(48, 'Can view order_table', 12, 'view_order_table'),
(49, 'Can add pet', 13, 'add_pet'),
(50, 'Can change pet', 13, 'change_pet'),
(51, 'Can delete pet', 13, 'delete_pet'),
(52, 'Can view pet', 13, 'view_pet'),
(53, 'Can add pet health', 14, 'add_pethealth'),
(54, 'Can change pet health', 14, 'change_pethealth'),
(55, 'Can delete pet health', 14, 'delete_pethealth'),
(56, 'Can view pet health', 14, 'view_pethealth'),
(57, 'Can add password reset token', 15, 'add_passwordresettoken'),
(58, 'Can change password reset token', 15, 'change_passwordresettoken'),
(59, 'Can delete password reset token', 15, 'delete_passwordresettoken'),
(60, 'Can view password reset token', 15, 'view_passwordresettoken'),
(61, 'Can add boarding request', 16, 'add_boardingrequest'),
(62, 'Can change boarding request', 16, 'change_boardingrequest'),
(63, 'Can delete boarding request', 16, 'delete_boardingrequest'),
(64, 'Can view boarding request', 16, 'view_boardingrequest'),
(65, 'Can add order_item', 17, 'add_order_item'),
(66, 'Can change order_item', 17, 'change_order_item'),
(67, 'Can delete order_item', 17, 'delete_order_item'),
(68, 'Can view order_item', 17, 'view_order_item'),
(69, 'Can add shelter payment', 18, 'add_shelterpayment'),
(70, 'Can change shelter payment', 18, 'change_shelterpayment'),
(71, 'Can delete shelter payment', 18, 'delete_shelterpayment'),
(72, 'Can view shelter payment', 18, 'view_shelterpayment'),
(73, 'Can add chat history', 19, 'add_chathistory'),
(74, 'Can change chat history', 19, 'change_chathistory'),
(75, 'Can delete chat history', 19, 'delete_chathistory'),
(76, 'Can view chat history', 19, 'view_chathistory');

-- --------------------------------------------------------

--
-- Table structure for table `auth_user`
--

CREATE TABLE `auth_user` (
  `id` int(11) NOT NULL,
  `password` varchar(128) NOT NULL,
  `last_login` datetime(6) DEFAULT NULL,
  `is_superuser` tinyint(1) NOT NULL,
  `username` varchar(150) NOT NULL,
  `first_name` varchar(150) NOT NULL,
  `last_name` varchar(150) NOT NULL,
  `email` varchar(254) NOT NULL,
  `is_staff` tinyint(1) NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  `date_joined` datetime(6) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `auth_user`
--

INSERT INTO `auth_user` (`id`, `password`, `last_login`, `is_superuser`, `username`, `first_name`, `last_name`, `email`, `is_staff`, `is_active`, `date_joined`) VALUES
(1, 'pbkdf2_sha256$720000$TgRjLKlESX92LS0XRr4px6$WsT66l4gIzFDHAOdG12vCp2G5fUYRYE2hz5BrH9d+9M=', NULL, 1, 'sakshi', '', '', 'skmodi2005@gmail.com', 1, 1, '2026-04-12 12:28:11.116874');

-- --------------------------------------------------------

--
-- Table structure for table `auth_user_groups`
--

CREATE TABLE `auth_user_groups` (
  `id` bigint(20) NOT NULL,
  `user_id` int(11) NOT NULL,
  `group_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `auth_user_user_permissions`
--

CREATE TABLE `auth_user_user_permissions` (
  `id` bigint(20) NOT NULL,
  `user_id` int(11) NOT NULL,
  `permission_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `boarding_request`
--

CREATE TABLE `boarding_request` (
  `request_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `pet_id` int(11) NOT NULL,
  `shelter_id` int(11) NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `boarding_status` enum('pending','approved','cancelled') NOT NULL,
  `timestamp` timestamp NOT NULL DEFAULT current_timestamp(),
  `price_per_day` decimal(10,2) DEFAULT NULL,
  `total_amount` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `boarding_request`
--

INSERT INTO `boarding_request` (`request_id`, `user_id`, `pet_id`, `shelter_id`, `start_date`, `end_date`, `boarding_status`, `timestamp`, `price_per_day`, `total_amount`) VALUES
(1, 1, 1, 2, '2026-01-04', '2026-01-15', 'approved', '2026-02-02 06:03:39', 0.00, 0.00),
(2, 2, 2, 5, '2025-12-01', '2025-12-31', 'approved', '2026-02-02 06:03:39', 0.00, 0.00),
(3, 3, 3, 4, '2026-01-18', '2026-01-20', 'approved', '2026-02-02 06:04:50', 0.00, 0.00),
(4, 4, 4, 3, '2026-02-01', '2026-02-04', 'approved', '2026-02-02 06:04:50', 0.00, 0.00),
(5, 17, 18, 1, '2026-03-19', '2026-03-21', 'cancelled', '2026-03-19 04:52:51', 0.00, 0.00),
(6, 17, 18, 2, '2026-03-22', '2026-03-23', 'approved', '2026-03-20 23:53:11', 900.00, 1800.00),
(7, 17, 18, 2, '2026-03-22', '2026-03-23', 'approved', '2026-03-21 16:38:36', 900.00, 1800.00),
(8, 17, 18, 8, '2026-03-26', '2026-03-27', 'approved', '2026-03-26 11:15:39', 500.00, 1000.00),
(9, 26, 20, 1, '2026-03-27', '2026-03-28', 'pending', '2026-03-27 01:14:20', 1200.00, 2400.00),
(10, 26, 21, 1, '2026-03-28', '2026-03-29', 'pending', '2026-03-27 01:24:46', 1200.00, 2400.00),
(11, 26, 20, 9, '2026-03-28', '2026-03-29', 'approved', '2026-03-27 01:35:14', 50.00, 100.00),
(12, 26, 20, 9, '2026-03-28', '2026-03-31', 'pending', '2026-03-27 01:38:40', 50.00, 200.00),
(13, 26, 20, 1, '2026-03-27', '2026-03-28', 'pending', '2026-03-27 02:15:17', 1200.00, 2400.00),
(14, 17, 18, 2, '2026-04-10', '2026-04-11', 'pending', '2026-04-09 00:30:30', 900.00, 1800.00),
(15, 17, 18, 4, '2026-04-11', '2026-04-12', 'pending', '2026-04-11 02:03:06', 1300.00, 2600.00),
(16, 17, 18, 1, '2025-12-25', '2026-01-01', 'pending', '2026-04-12 02:54:03', 1200.00, 9600.00),
(17, 30, 25, 10, '2026-04-12', '2026-04-18', 'approved', '2026-04-12 18:56:54', 500.00, 2500.00),
(18, 30, 26, 10, '2026-04-14', '2026-04-18', 'approved', '2026-04-12 19:22:19', 500.00, 2500.00),
(19, 30, 25, 10, '2026-04-28', '2026-04-29', 'pending', '2026-04-12 19:23:46', 500.00, 1000.00);

-- --------------------------------------------------------

--
-- Table structure for table `chat_history`
--

CREATE TABLE `chat_history` (
  `chat_id` int(11) NOT NULL,
  `user_query` longtext NOT NULL,
  `ai_response` longtext NOT NULL,
  `timestamp` datetime(6) NOT NULL,
  `user_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `chat_history`
--

INSERT INTO `chat_history` (`chat_id`, `user_query`, `ai_response`, `timestamp`, `user_id`) VALUES
(1, 'hi', 'Hello! It’s a pleasure to meet you. \n\nAs a professional dog expert, I’m here to help you with anything related to our canine companions. Whether you have questions about a specific breed, need advice on behavior and training, or want tips on nutrition and health, I’ve got you covered.\n\n**How can I help you and your four-legged friend today?** Here are a few things we could discuss:\n\n*   **Training & Behavior:** From potty training a new puppy to managing separation anxiety or leash pulling.\n*   **Breed Selection:** Finding the perfect dog to match your lifestyle.\n*   **Health & Wellness:** Advice on diet, exercise needs, or spotting common health issues.\n*   **Fun & Enrichment:** Best toys, games, and mental stimulation for your pup.\n\nWhat’s on your mind?', '2026-03-23 13:46:53.596555', 17),
(2, 'my dog has fever what should I do', 'As a professional dog expert, I must start with a critical disclaimer: **A fever in a dog can be a sign of a serious underlying infection or inflammatory condition. If your dog’s temperature is 103°F (39.4°C) or higher, you should contact your veterinarian immediately.**\n\nA dog\'s normal body temperature is between **101°F and 102.5°F (38.3°C to 39.2°C)**. If it reaches **106°F**, it is a life-threatening emergency that can lead to internal organ damage.\n\nHere is exactly what you should do right now:\n\n### 1. Confirm the Fever\nYou cannot tell if a dog has a fever just by feeling their nose. While warm ears and red eyes are indicators, the only way to be sure is with a **rectal thermometer** (digital is easiest). \n*   Use a lubricant (like petroleum jelly).\n*   Gently insert the thermometer about one inch into the rectum.\n*   If the reading is above 103°F, they have a fever.\n\n### 2. Help Cool Them Down (Safely)\nDo not try to \"shock\" their system. The goal is a gradual cooling.\n*   **Use Lukewarm Water:** Apply cool (not ice-cold) water to their fur, focusing on the **paws and ears**.\n*   **Use a Fan:** Place the dog in front of a fan while their coat is damp to help with evaporative cooling.\n*   **Stop at 103°F:** Once their temperature drops to 103°F, stop the cooling process. You don\'t want them to become hypothermic.\n\n### 3. Encourage Hydration\nOffer small amounts of fresh, cool water frequently. Do not force-feed water with a syringe, as this can lead to aspiration (water in the lungs). If they won’t drink, this is a sign that medical intervention (IV fluids) is necessary.\n\n### 4. What NOT to do (Very Important)\n*   **NEVER give human medication:** Do not give your dog Tylenol (Acetaminophen), Advil (Ibuprofen), or Aspirin. These are **highly toxic** to dogs and can cause liver failure or fatal stomach ulcers.\n*   **Do not use ice baths:** Extremely cold water can cause the blood vessels to constrict, which actually traps heat inside the body and makes the fever worse.\n\n### 5. Monitor for Other Symptoms\nA fever is rarely a standalone issue. Look for:\n*   Lethargy or shivering.\n*   Loss of appetite.\n*   Vomiting or diarrhea.\n*   Coughing or nasal discharge.\n*   Decreased activity.\n\n### When to go to the Vet Immediately:\n*   The temperature is **above 104.5°F**.\n*   The fever does not break within a few hours of home cooling.\n*   The dog is lethargic, won\'t eat, or is acting disoriented.\n*   You suspect they ingested something toxic (antifreeze, toxic plants, etc.).\n\n**Summary for the Expert Perspective:** \nA fever is the body’s way of fighting infection or inflammation. While you can provide temporary comfort at home, a vet needs to diagnose *why* the fever is happening. It could be anything from a simple ear infection to a tick-borne illness or an immune-mediated disease. **Call your vet now to report the temperature and ask for an urgent appointment.**', '2026-03-23 13:47:35.455797', 17),
(3, 'how many tails does the dog have?', 'As a professional dog expert, I can confirm that a standard, healthy dog has **one tail**.\n\nBiologically, the tail is an extension of the dog\'s vertebral column. It is made up of a varying number of small bones called **caudal vertebrae** (usually between 5 and 20), along with muscles, nerves, and skin.\n\nHere are a few expert insights regarding the dog\'s tail:\n\n1.  **Purpose:** The tail is not just for show. It is a vital tool for **balance** (especially when turning at high speeds) and a primary means of **communication** (conveying emotions like happiness, aggression, or fear).\n2.  **Variations:** While every dog is born with one tail, the appearance varies wildly by breed. Some are long and plumed (like a Golden Retriever), some are tightly curled (like a Pug), and some are naturally \"bobbed\" or very short due to genetics (like the Australian Stumpy Tail Cattle Dog).\n3.  **Medical Anomalies:** In extremely rare cases of genetic mutation or developmental abnormalities (such as *polymelia*), a dog could technically be born with an extra appendage that resembles a tail, but this is considered a rare medical deformity and is not a natural trait of any breed.\n\n**In short: One dog, one tail.**', '2026-03-23 13:48:10.964666', 17),
(4, 'hi', 'Hello there! It’s a pleasure to meet you.\n\nAs a professional dog expert, I’m here to help you with all things canine. Whether you have questions about puppy training, understanding complex behaviors, choosing the right breed for your lifestyle, or looking for tips on health and nutrition, I’ve got you covered.\n\nHow can I assist you and your four-legged friend today?', '2026-03-24 07:42:56.950815', 17),
(5, 'my dog has fever what should I do', 'As a professional dog expert, I must emphasize that a fever in a dog is often a sign of an underlying infection, inflammation, or ingestion of a toxin. Because dogs’ bodies are different from ours, a fever can become dangerous very quickly.\n\nHere is a step-by-step guide on what you should do right now:\n\n### 1. Confirm the Temperature\nYou cannot accurately judge a dog\'s temperature by feeling their nose or ears. You must use a thermometer (rectal is most accurate, but a specialized pet ear thermometer can work).\n*   **Normal range:** 101.0°F to 102.5°F (38.3°C to 39.2°C).\n*   **Fever:** Anything over **103°F (39.4°C)**.\n*   **Emergency:** Anything over **106°F (41.1°C)** is a life-threatening emergency that can lead to organ failure.\n\n### 2. Immediate \"Do’s\" (How to Cool Them Safely)\nIf your dog has a moderate fever, you can try to lower their temperature safely while you prepare to contact a vet:\n*   **Apply Cool Water:** Use a cloth soaked in **lukewarm to cool water** (never ice-cold) and apply it to their paws, ears, and chest. \n*   **Use a Fan:** Place the dog in front of a fan while their fur is damp to help with evaporative cooling.\n*   **Offer Water:** Encourage them to drink small amounts of water, but do not force-feed liquids, as they could inhale them into their lungs.\n*   **Monitor:** Once their temperature drops to **103°F**, stop the cooling process so they don’t become too cold or go into shock.\n\n### 3. The \"Absolute Don\'ts\" (Critical)\n*   **NEVER give human medication:** Do not give your dog Tylenol (Acetaminophen), Advil (Ibuprofen), or Aspirin. These are **highly toxic** to dogs and can cause fatal liver failure or stomach ulcers.\n*   **Do not use ice or ice-cold water:** This can cause the blood vessels to constrict, which actually traps heat inside the body and makes the fever worse.\n\n### 4. When to See a Veterinarian\n**A fever should always be taken seriously.** You should call a vet immediately if:\n*   The temperature is **103°F or higher**.\n*   The fever lasts for more than 24 hours.\n*   The fever is accompanied by other symptoms like lethargy, vomiting, diarrhea, loss of appetite, or shivering.\n*   The dog’s gums are very red or very pale.\n\n### 5. Potential Causes to Consider\nWhen you speak to the vet, be ready to mention if your dog has:\n*   Had a recent vaccination (mild fevers are common for 24–48 hours after shots).\n*   Been bitten by a tick.\n*   Eaten something unusual (toxins).\n*   An obvious injury or wound that looks red/swollen (abscess).\n\n**The Bottom Line:** If your dog’s temperature is above 103°F, please call your veterinarian or a local emergency animal clinic now. A fever is a symptom, not a disease; a professional needs to find the \"why\" behind the heat.', '2026-03-24 07:43:20.837686', 17),
(6, 'Dhpp vaccine', 'As a professional dog expert, I can tell you that the **DHPP vaccine** is considered the \"core\" foundation of canine preventative health. Often referred to as the \"distemper shot,\" it is actually a 5-in-1 (or 4-in-1) combination vaccine that protects against four highly contagious and potentially fatal diseases.\n\nHere is a comprehensive breakdown of what the DHPP vaccine covers, the schedule for administration, and why it is essential.\n\n---\n\n### 1. What does DHPP stand for?\n\nEach letter represents a specific disease:\n\n*   **D – Distemper:** A severe viral disease that attacks the respiratory, gastrointestinal, and nervous systems. It is often fatal, and dogs that survive frequently suffer permanent neurological damage.\n*   **H – Infectious Canine Hepatitis (Adenovirus Type 1):** This virus targets the liver, kidneys, and lungs. It can cause everything from mild symptoms to sudden death.\n*   **P – Parainfluenza:** A highly contagious respiratory virus. While not usually fatal on its own, it is a primary contributor to \"Kennel Cough\" and can lead to pneumonia.\n*   **P – Parvovirus:** This is perhaps the most feared by owners. It is an extremely hardy virus that causes severe vomiting and bloody diarrhea. Without intensive treatment, the mortality rate is over 90% in puppies.\n\n*Note: You may also see this listed as **DAPP**, where the \"A\" stands for Adenovirus (the cause of Hepatitis).*\n\n---\n\n### 2. The Vaccination Schedule\n\nBecause puppies have \"maternal antibodies\" from their mother\'s milk that can interfere with vaccines, they require a series of shots to ensure their own immune system takes over.\n\n*   **Puppy Series:**\n    *   **6–8 weeks:** First dose\n    *   **10–12 weeks:** Second dose\n    *   **14–16 weeks:** Third (and usually final) puppy dose\n*   **Adult Boosters:**\n    *   A booster is given **one year** after the final puppy dose.\n    *   After that, the American Animal Hospital Association (AAHA) guidelines generally recommend a booster **every 3 years**.\n\n---\n\n### 3. Why is it \"Core\"?\n\nIn the veterinary world, vaccines are categorized as **Core** or **Non-Core**. \n*   **Core vaccines** (like DHPP and Rabies) are recommended for *every* dog, regardless of location or lifestyle, because the diseases are widespread and dangerous.\n*   **Non-core vaccines** (like Lyme, Lepto, or Bordetella) are recommended based on your dog\'s specific risk factors (e.g., hiking in woods, going to daycare).\n\n---\n\n### 4. Side Effects and Safety\n\nLike any medical procedure, there can be side effects, though they are usually mild:\n*   **Common:** Lethargy, mild fever, or slight soreness/swelling at the injection site for 24–48 hours.\n*   **Rare (Emergency):** Anaphylactic reactions (hives, facial swelling, vomiting, or difficulty breathing). If these occur, contact a vet immediately.\n\n---\n\n### 5. Expert Tips for Owners\n\n1.  **The \"Window of Vulnerability\":** Your puppy is not fully protected until about two weeks *after* their final 16-week shot. Avoid high-traffic dog areas (parks, pet stores) until this series is complete.\n2.  **Titer Testing:** If you are concerned about over-vaccinating an adult dog, you can ask your vet for a **titer test**. This is a blood test that measures the level of antibodies in your dog’s system to see if they still have immunity from their previous shots.\n3.  **Don\'t Skip the 1-Year Booster:** The booster given at one year of age is the most critical one, as it \"locks in\" the immunity established during the puppy stages.\n\n**The Bottom Line:** The DHPP vaccine is the single most effective way to prevent some of the most painful and expensive diseases in the canine world. It is the hallmark of responsible dog ownership.', '2026-03-27 06:34:22.992938', 17),
(7, 'give informations about DHPP vaccine', 'As a professional dog expert, I can tell you that the **DHPP vaccine** is considered the \"core\" foundation of canine preventative health. It is often referred to as the \"distemper shot\" or the \"5-in-1\" vaccine because it protects against four highly contagious and potentially fatal diseases in one injection.\n\nHere is a comprehensive breakdown of what the DHPP vaccine covers, the recommended schedule, and why it is vital for your dog.\n\n---\n\n### 1. What does DHPP stand for?\n\nEach letter represents a specific disease the vaccine targets:\n\n*   **D – Distemper:** A severe viral disease that attacks the respiratory, gastrointestinal, and nervous systems. It is often fatal, and dogs that survive frequently suffer permanent neurological damage.\n*   **H – Hepatitis (Adenovirus Type 1):** This virus targets the liver, kidneys, spleen, and lungs. It can cause \"blue eye\" (corneal edema) and lead to liver failure. *Note: The vaccine also protects against Adenovirus Type 2, which is a contributor to kennel cough.*\n*   **P – Parainfluenza:** A highly contagious respiratory virus. While not usually fatal on its own, it weakens the immune system and is one of the primary causes of \"kennel cough.\"\n*   **P – Parvovirus:** A devastating and highly resilient virus that attacks the gastrointestinal tract and bone marrow. It causes severe vomiting and bloody diarrhea. Without treatment, the mortality rate is over 90%, particularly in puppies.\n\n---\n\n### 2. The Vaccination Schedule\n\nBecause puppies lose the immunity they get from their mother’s milk (maternal antibodies) at different rates, they require a series of boosters to ensure they are protected.\n\n*   **Puppy Series:**\n    *   **6–8 weeks:** First dose.\n    *   **10–12 weeks:** Second dose.\n    *   **14–16 weeks:** Third (and usually final puppy) dose. \n    *   *Note: Some vets recommend a 4th dose at 20 weeks for high-risk breeds or areas.*\n*   **Adult Booster:**\n    *   **1 Year after puppy series:** A \"bridge\" booster to solidify immunity.\n    *   **Every 3 Years:** Most modern veterinary protocols (AAHA guidelines) now recommend the DHPP booster every three years rather than annually, as the immunity for these specific viruses lasts a long time.\n\n---\n\n### 3. Why is it a \"Core\" Vaccine?\nThe American Animal Hospital Association (AAHA) classifies DHPP as **core**, meaning every dog, regardless of lifestyle or geographic location, should receive it. These viruses are hardy in the environment (Parvo can live in soil for years) and are easily transmitted through the air or by sniffing contaminated surfaces.\n\n---\n\n### 4. DHPP vs. DHLPP\nYou may hear your vet mention **DHLPP**. The \"L\" stands for **Leptospirosis**, a bacterial infection spread through the urine of wildlife (rats, raccoons, deer). \n*   **DHPP** is the standard core.\n*   **DHLPP** is recommended for dogs that spend time outdoors, near standing water, or in areas with high wildlife activity.\n\n---\n\n### 5. Potential Side Effects\nMost dogs handle the DHPP vaccine very well. However, like any medical procedure, there can be side effects:\n\n*   **Common/Mild (Normal):** Slight lethargy, mild fever, or a small, tender lump at the injection site for 24–48 hours.\n*   **Rare/Severe (Call a vet):** Hives, swelling of the face or muzzle, persistent vomiting, or difficulty breathing. These are signs of an allergic reaction (anaphylaxis).\n\n---\n\n### Expert Tip for Owners:\nIf you have a puppy that has not completed its full DHPP series (all three shots), **do not take them to dog parks, pet stores, or communal grassy areas.** Their immune system is not yet fully \"taught\" how to fight off Parvo or Distemper. Wait until 7–10 days after the *final* puppy shot before socializing in public spaces.\n\n**Always consult with your veterinarian to tailor the vaccination timing to your specific dog’s health and environment.**', '2026-03-27 06:57:30.827016', 17),
(8, 'what\'s the weather like today?', 'As a professional dog expert, I don’t have access to your specific GPS coordinates to tell you exactly what’s happening outside your window right now. However, I can tell you exactly what the weather means for your dog and what you should be looking out for!\n\nIf you tell me your city or the current temperature, I can give you a specific \"Paws Report.\" In the meantime, here is my expert guide on how to read the weather through your dog’s eyes:\n\n### 1. If it\'s Sunny and Hot (above 75°F / 24°C)\n*   **The 7-Second Rule:** Place the back of your hand on the pavement. If you can’t hold it there for 7 seconds, it’s too hot for your dog’s paw pads. Stick to the grass!\n*   **Hydration:** Always carry a portable water bowl. Dogs don’t sweat like us; they pant to cool down, which uses up a lot of moisture.\n*   **Watch for Brachycephalic breeds:** Pugs, Bulldogs, and Frenchies struggle significantly more in the heat. Limit their outdoor time strictly.\n\n### 2. If it\'s Cold and Frosty (below 45°F / 7°C)\n*   **Check the Coat:** If you have a short-haired breed (like a Greyhound or Pitbull), it\'s \"sweater weather.\" If you have a Husky or a Samoyed, they are finally in their element!\n*   **Beware of Salt:** Cities often use salt or chemical de-icers on sidewalks. These can burn a dog’s paws or be toxic if licked off later. Always wipe their paws with a warm cloth when you get inside.\n\n### 3. If it\'s Raining\n*   **The \"Wet Dog\" Scent:** Keep a dedicated microfiber towel by the door. Drying them quickly prevents that damp smell and keeps their skin from getting irritated.\n*   **Fear of Thunder:** If the rain includes storms, watch for signs of anxiety (pacing, whining, hiding). This is a good time for indoor \"nose work\" games to distract them.\n\n### 4. If it\'s Windy\n*   **Scents are Flying:** Your dog’s nose is likely going into overdrive! Wind carries scents from miles away, which can make dogs more distracted or \"sniffy\" than usual on their walk.\n\n**What’s the temperature where you are?** Tell me your local conditions, and I\'ll tell you if it\'s a \"long hike\" day or a \"stay inside with a puzzle toy\" day!', '2026-03-27 07:48:42.483910', 17),
(9, 'rabbies vaccine', '', '2026-04-08 10:51:36.933368', 17),
(10, 'rabbies vaccine', '', '2026-04-08 11:08:43.867955', 17),
(11, 'rabbies vaccine', '', '2026-04-08 11:15:06.365208', 17),
(12, 'rabbies vaccine', 'Sorry, I couldn\'t understand. Please try again.', '2026-04-08 11:25:23.470370', 17),
(13, 'hi', 'Dog expert is resting ???? Try again.', '2026-04-08 11:38:16.130744', 17),
(14, 'rabbies vaccine', 'Dog expert is resting ???? Try again.', '2026-04-08 11:38:26.998272', 17),
(15, 'rabbies vaccine', 'AI didn\'t return any result ????', '2026-04-08 11:44:08.205769', 17),
(16, 'dog health care tips', 'AI didn\'t return any result ????', '2026-04-08 11:44:22.386041', 17),
(17, 'What is the best food for a Labrador puppy?', 'AI didn\'t return any result ????', '2026-04-08 11:45:29.510826', 17),
(18, 'rabbies vaccine', 'AI didn\'t return any result ????', '2026-04-08 11:56:45.870844', 17),
(19, 'rabbies vaccine', 'AI didn\'t return any result ????', '2026-04-08 12:00:13.195525', 17),
(20, 'rabbies vaccine', 'AI didn\'t return any result ????', '2026-04-08 12:04:49.294304', 17),
(21, 'rabbies vaccine', 'AI didn\'t return any result ????', '2026-04-08 12:07:45.033952', 17),
(22, 'rabbies vaccine', 'AI didn\'t return any result ????', '2026-04-08 12:12:45.662599', 17),
(23, 'dog health care tips', 'AI didn\'t return any result ????', '2026-04-08 12:16:03.440763', 17),
(24, 'rabbies vaccine', 'API key not valid. Please pass a valid API key.', '2026-04-08 12:28:31.884296', 17),
(25, 'rabbies vaccine', 'models/gemini-1.5-flash-latest is not found for API version v1beta, or is not supported for generateContent. Call ListModels to see the list of available models and their supported methods.', '2026-04-08 12:41:20.953908', 17),
(26, 'rabbies vaccine', 'You exceeded your current quota, please check your plan and billing details. For more information on this error, head to: https://ai.google.dev/gemini-api/docs/rate-limits. To monitor your current usage, head to: https://ai.dev/rate-limit. \n* Quota exceeded for metric: generativelanguage.googleapis.com/generate_content_free_tier_input_token_count, limit: 0, model: gemini-2.0-flash\n* Quota exceeded for metric: generativelanguage.googleapis.com/generate_content_free_tier_requests, limit: 0, model: gemini-2.0-flash\n* Quota exceeded for metric: generativelanguage.googleapis.com/generate_content_free_tier_requests, limit: 0, model: gemini-2.0-flash\nPlease retry in 52.135557509s.', '2026-04-08 12:46:03.447129', 17),
(27, 'rabbies vaccine', 'You exceeded your current quota, please check your plan and billing details. For more information on this error, head to: https://ai.google.dev/gemini-api/docs/rate-limits. To monitor your current usage, head to: https://ai.dev/rate-limit. \n* Quota exceeded for metric: generativelanguage.googleapis.com/generate_content_free_tier_requests, limit: 0, model: gemini-2.0-flash\n* Quota exceeded for metric: generativelanguage.googleapis.com/generate_content_free_tier_requests, limit: 0, model: gemini-2.0-flash\n* Quota exceeded for metric: generativelanguage.googleapis.com/generate_content_free_tier_input_token_count, limit: 0, model: gemini-2.0-flash\nPlease retry in 46.862084435s.', '2026-04-08 13:26:08.707078', 17),
(28, 'rabbies vaccine', 'You exceeded your current quota, please check your plan and billing details. For more information on this error, head to: https://ai.google.dev/gemini-api/docs/rate-limits. To monitor your current usage, head to: https://ai.dev/rate-limit. \n* Quota exceeded for metric: generativelanguage.googleapis.com/generate_content_free_tier_input_token_count, limit: 0, model: gemini-2.0-flash\n* Quota exceeded for metric: generativelanguage.googleapis.com/generate_content_free_tier_requests, limit: 0, model: gemini-2.0-flash\n* Quota exceeded for metric: generativelanguage.googleapis.com/generate_content_free_tier_requests, limit: 0, model: gemini-2.0-flash\nPlease retry in 41.637202s.', '2026-04-08 13:34:13.932398', 17),
(29, 'rabbies vaccine', 'models/gemini-1.5-flash is not found for API version v1beta, or is not supported for generateContent. Call ListModels to see the list of available models and their supported methods.', '2026-04-08 13:51:21.818902', 17),
(30, 'Rabbies vaccine', 'Sorry, I couldn\'t get an answer right now. (models/gemini-1.5-flash is not found for API version v1, or is not supported for generateContent. Call ListModels to see the list of available models and their supported methods.)', '2026-04-08 16:17:47.801834', 17),
(31, 'Rabbies vaccine', 'Hello there! I\'m happy to help you with information about the Rabies vaccine for dogs! ????\n\nThe Rabies vaccine is one of the most crucial and often legally mandated vaccinations for our canine companions. Rabies is a severe, viral disease that affects the brain and spinal cord, and it\'s almost always fatal once symptoms appear. It can be transmitted to humans and other animals through the bite of an infected animal.\n\nVaccinating your dog against rabies is vital for their health and for public safety. Most regions require dogs to be vaccinated against rabies by a certain age, with booster shots given periodically (typically every one or three years, depending on the vaccine type and local regulations). This vaccine provides strong protection, preventing the virus from developing if your dog is exposed.\n\nAlways ensure your dog\'s rabies vaccination is up-to-date and that you have proof of vaccination, as it\'s often required for licensing and travel.', '2026-04-08 16:33:03.847315', 17),
(32, 'RABBIES', 'Oh, rabies is a very serious topic for our furry friends, and it\'s great you\'re asking about it! ????\n\nRabies is a viral disease that affects the brain and spinal cord of mammals, including dogs and humans. It\'s most commonly transmitted through the bite of an infected animal, where the virus in their saliva enters the bloodstream. Once symptoms appear, rabies is almost always fatal. This makes prevention incredibly important!\n\nFor dogs, vaccination is the cornerstone of', '2026-04-08 23:38:38.982453', 17);

-- --------------------------------------------------------

--
-- Table structure for table `django_admin_log`
--

CREATE TABLE `django_admin_log` (
  `id` int(11) NOT NULL,
  `action_time` datetime(6) NOT NULL,
  `object_id` longtext DEFAULT NULL,
  `object_repr` varchar(200) NOT NULL,
  `action_flag` smallint(5) UNSIGNED NOT NULL CHECK (`action_flag` >= 0),
  `change_message` longtext NOT NULL,
  `content_type_id` int(11) DEFAULT NULL,
  `user_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `django_content_type`
--

CREATE TABLE `django_content_type` (
  `id` int(11) NOT NULL,
  `app_label` varchar(100) NOT NULL,
  `model` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `django_content_type`
--

INSERT INTO `django_content_type` (`id`, `app_label`, `model`) VALUES
(1, 'admin', 'logentry'),
(2, 'auth', 'group'),
(3, 'auth', 'permission'),
(4, 'auth', 'user'),
(5, 'contenttypes', 'contenttype'),
(16, 'myadmin', 'boardingrequest'),
(19, 'myadmin', 'chathistory'),
(8, 'myadmin', 'feedback'),
(17, 'myadmin', 'order_item'),
(12, 'myadmin', 'order_table'),
(15, 'myadmin', 'passwordresettoken'),
(13, 'myadmin', 'pet'),
(14, 'myadmin', 'pethealth'),
(9, 'myadmin', 'product_form'),
(10, 'myadmin', 'shelter'),
(18, 'myadmin', 'shelterpayment'),
(11, 'myadmin', 'user'),
(6, 'myadmin', 'user_happypaws'),
(7, 'sessions', 'session');

-- --------------------------------------------------------

--
-- Table structure for table `django_migrations`
--

CREATE TABLE `django_migrations` (
  `id` bigint(20) NOT NULL,
  `app` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `applied` datetime(6) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `django_migrations`
--

INSERT INTO `django_migrations` (`id`, `app`, `name`, `applied`) VALUES
(1, 'contenttypes', '0001_initial', '2026-01-31 08:10:51.184878'),
(2, 'auth', '0001_initial', '2026-01-31 08:10:51.679163'),
(3, 'admin', '0001_initial', '2026-01-31 08:10:51.784964'),
(4, 'admin', '0002_logentry_remove_auto_add', '2026-01-31 08:10:51.810851'),
(5, 'admin', '0003_logentry_add_action_flag_choices', '2026-01-31 08:10:51.818850'),
(6, 'contenttypes', '0002_remove_content_type_name', '2026-01-31 08:10:51.880789'),
(7, 'auth', '0002_alter_permission_name_max_length', '2026-01-31 08:10:51.930792'),
(8, 'auth', '0003_alter_user_email_max_length', '2026-01-31 08:10:51.961366'),
(9, 'auth', '0004_alter_user_username_opts', '2026-01-31 08:10:51.975351'),
(10, 'auth', '0005_alter_user_last_login_null', '2026-01-31 08:10:52.022354'),
(11, 'auth', '0006_require_contenttypes_0002', '2026-01-31 08:10:52.027355'),
(12, 'auth', '0007_alter_validators_add_error_messages', '2026-01-31 08:10:52.064581'),
(13, 'auth', '0008_alter_user_username_max_length', '2026-01-31 08:10:52.100926'),
(14, 'auth', '0009_alter_user_last_name_max_length', '2026-01-31 08:10:52.135455'),
(15, 'auth', '0010_alter_group_name_max_length', '2026-01-31 08:10:52.202697'),
(16, 'auth', '0011_update_proxy_permissions', '2026-01-31 08:10:52.216937'),
(17, 'auth', '0012_alter_user_first_name_max_length', '2026-01-31 08:10:52.249987'),
(18, 'myadmin', '0001_initial', '2026-02-01 06:40:04.867064'),
(19, 'myadmin', '0002_alter_user_table', '2026-02-01 06:40:04.888077'),
(20, 'myadmin', '0003_rename_user_user_happypaws', '2026-02-01 06:40:04.897609'),
(21, 'myadmin', '0004_user_delete_user_happypaws', '2026-02-01 06:42:27.804525'),
(25, 'sessions', '0001_initial', '2026-02-01 06:44:20.428397'),
(26, 'myadmin', '0005_feedback', '2026-02-07 04:09:43.186275'),
(27, 'myadmin', '0006_shelter', '2026-02-07 04:09:43.195272'),
(28, 'myadmin', '0007_product_form', '2026-02-07 04:19:02.686126'),
(29, 'myadmin', '0008_alter_product_form_product_image', '2026-02-07 04:19:02.692388'),
(30, 'myadmin', '0009_order_table_alter_user_table', '2026-02-07 04:19:02.695391'),
(31, 'myadmin', '0010_pet_pethealth', '2026-02-07 04:19:02.697395'),
(32, 'myadmin', '0011_alter_shelter_options', '2026-02-07 04:19:02.699387'),
(33, 'myadmin', '0012_alter_shelter_options_remove_shelter_location_and_more', '2026-02-07 04:24:49.440359'),
(34, 'myadmin', '0013_passwordresettoken', '2026-03-02 03:50:33.742358'),
(35, 'myadmin', '0014_boardingrequest', '2026-03-19 08:27:56.259515'),
(36, 'myadmin', '0015_order_item_shelterpayment_chathistory', '2026-03-23 12:44:55.582412'),
(37, 'myadmin', '0015_order_item_shelterpayment', '2026-03-25 18:23:28.569819'),
(38, 'myadmin', '0016_shelter_user', '2026-03-26 15:35:20.548467');

-- --------------------------------------------------------

--
-- Table structure for table `django_session`
--

CREATE TABLE `django_session` (
  `session_key` varchar(40) NOT NULL,
  `session_data` longtext NOT NULL,
  `expire_date` datetime(6) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `feedback`
--

CREATE TABLE `feedback` (
  `feedback_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `ratings` int(5) NOT NULL,
  `comments` text NOT NULL,
  `timestamp` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `feedback`
--

INSERT INTO `feedback` (`feedback_id`, `user_id`, `ratings`, `comments`, `timestamp`) VALUES
(1, 1, 5, 'Great initiative by the admin. Happypaws is easy to use and very informative. The product section is also helpful and well managed.', '2026-01-28 07:13:14'),
(2, 4, 4, 'Very helpful app. Easy to find nearby dog shelters', '2026-02-02 02:03:37'),
(3, 3, 5, 'User-friendly app with all the important shelter details in one place.', '2026-02-02 02:03:37'),
(4, 1, 3, 'Love that I can support shelters and shop for pet products in one app.', '2026-02-02 02:05:14'),
(5, 4, 4, 'Smooth experience with good shelter info and products.', '2026-02-02 02:05:14');

-- --------------------------------------------------------

--
-- Table structure for table `myadmin_passwordresettoken`
--

CREATE TABLE `myadmin_passwordresettoken` (
  `id` bigint(20) NOT NULL,
  `token` uuid NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `user_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `myadmin_passwordresettoken`
--

INSERT INTO `myadmin_passwordresettoken` (`id`, `token`, `created_at`, `user_id`) VALUES
(1, '2681cf06-8607-4812-b7c5-18fca421202a', '2026-03-02 03:50:41.846977', 9),
(2, '92d82051-a771-4a60-9352-6eee8ec063b1', '2026-03-02 03:54:48.932263', 9);

-- --------------------------------------------------------

--
-- Table structure for table `order_item`
--

CREATE TABLE `order_item` (
  `order_item_id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL,
  `unit_price` decimal(10,2) NOT NULL,
  `subtotal` decimal(10,2) NOT NULL,
  `total_amount` decimal(10,2) NOT NULL,
  `timestamp` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `order_item`
--

INSERT INTO `order_item` (`order_item_id`, `order_id`, `product_id`, `quantity`, `unit_price`, `subtotal`, `total_amount`, `timestamp`) VALUES
(1, 1, 1, 3, 800.00, 2400.00, 2400.00, '2026-02-02 06:18:34'),
(2, 2, 3, 1, 799.00, 799.00, 799.00, '2026-02-02 06:18:34'),
(3, 3, 2, 2, 2800.00, 2800.00, 2800.00, '2026-02-02 06:19:20'),
(4, 4, 1, 1, 799.98, 799.98, 799.98, '2026-03-22 05:13:25'),
(5, 5, 1, 1, 799.98, 799.98, 799.98, '2026-03-26 18:33:37'),
(6, 5, 4, 1, 1800.00, 1800.00, 1800.00, '2026-03-26 18:33:37'),
(7, 6, 1, 1, 799.98, 799.98, 799.98, '2026-03-27 01:26:08'),
(8, 6, 3, 1, 499.00, 499.00, 499.00, '2026-03-27 01:26:08'),
(9, 6, 4, 1, 1800.00, 1800.00, 1800.00, '2026-03-27 01:26:08'),
(10, 7, 4, 4, 1800.00, 7200.00, 7200.00, '2026-04-12 17:20:03'),
(11, 8, 3, 3, 499.00, 1497.00, 1497.00, '2026-04-12 18:23:40'),
(12, 9, 4, 3, 1800.00, 5400.00, 5400.00, '2026-04-12 19:31:31');

-- --------------------------------------------------------

--
-- Table structure for table `order_table`
--

CREATE TABLE `order_table` (
  `order_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `TotalAmount` decimal(10,2) NOT NULL,
  `order_date` datetime NOT NULL,
  `payment_status` enum('pending','completed') NOT NULL,
  `payment_mode` enum('cash','online') NOT NULL,
  `payment_date` datetime NOT NULL,
  `timestamp` timestamp NOT NULL DEFAULT current_timestamp(),
  `payment_id` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `order_table`
--

INSERT INTO `order_table` (`order_id`, `user_id`, `product_id`, `TotalAmount`, `order_date`, `payment_status`, `payment_mode`, `payment_date`, `timestamp`, `payment_id`) VALUES
(1, 1, 1, 800.00, '2026-02-01 09:10:05', 'completed', 'online', '2026-02-01 09:10:05', '2026-02-01 08:10:40', NULL),
(2, 4, 3, 799.00, '2025-11-03 07:36:45', 'completed', 'online', '2025-11-03 07:36:45', '2026-02-02 02:08:29', NULL),
(3, 3, 2, 1400.00, '2025-12-10 07:36:45', 'completed', 'online', '2025-12-10 07:36:45', '2026-02-02 02:08:29', NULL),
(4, 1, 1, 799.98, '2026-03-22 10:43:24', 'completed', 'online', '2026-03-22 10:43:24', '2026-03-22 05:13:24', NULL),
(5, 17, 1, 2599.98, '2026-03-27 00:03:37', '', 'online', '2026-03-27 00:03:37', '2026-03-26 18:33:37', 'pay_SW2ro0xUvDOqSU'),
(6, 26, 1, 3098.98, '2026-03-27 06:56:08', '', 'online', '2026-03-27 06:56:08', '2026-03-27 01:26:08', 'pay_SW9tW7UOvGtfjS'),
(7, 17, 4, 7200.00, '2026-04-12 22:50:03', '', 'online', '2026-04-12 22:50:03', '2026-04-12 17:20:03', 'pay_Sckh5wSruAcw4i'),
(8, 17, 3, 1497.00, '2026-04-12 23:53:40', '', 'online', '2026-04-12 23:53:40', '2026-04-12 18:23:40', 'pay_SclmGNlAZwIulL'),
(9, 30, 4, 5400.00, '2026-04-13 01:01:31', '', 'online', '2026-04-13 01:01:31', '2026-04-12 19:31:31', 'pay_ScmvtyWSZCLwiN');

-- --------------------------------------------------------

--
-- Table structure for table `pet`
--

CREATE TABLE `pet` (
  `pet_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `pet_name` varchar(30) NOT NULL,
  `breed` varchar(20) NOT NULL,
  `age` int(3) NOT NULL,
  `weight` decimal(4,1) NOT NULL,
  `gender` enum('female','male') NOT NULL,
  `pet_image` varchar(255) NOT NULL,
  `timestamp` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `pet`
--

INSERT INTO `pet` (`pet_id`, `user_id`, `pet_name`, `breed`, `age`, `weight`, `gender`, `pet_image`, `timestamp`) VALUES
(1, 2, 'shiro', 'Labrador Retriever', 5, 12.0, 'male', 'pet/shiro.jpg', '2026-01-28 07:09:01'),
(2, 1, 'bruno', 'Rottweiler', 8, 20.0, 'male', 'pet/bruno.jpg', '2026-01-28 07:09:01'),
(3, 4, 'Tyson', 'Golden Retriever', 8, 15.0, 'male', 'pet/tyson.jpeg', '2026-02-02 02:51:10'),
(4, 3, 'Bella', 'Pomeranian', 6, 10.0, 'female', 'pet/bella.webp', '2026-02-02 02:51:10'),
(5, 2, 'pluto', 'beagle', 7, 18.0, 'male', 'pet/pluto.jpg', '2026-02-02 21:23:20'),
(6, 10, 'dcd', 'vfes', 5, 10.0, 'male', 'pets/34.jpg', '2026-03-01 21:48:59'),
(7, 10, 'pizza', 'jsnsn', 5, 15.0, 'male', 'pets/bella.webp', '2026-03-01 21:49:59'),
(11, 10, 'njan', 'njnj', 7, 10.0, 'male', 'pets/35.webp', '2026-03-01 23:08:15'),
(12, 10, 'jnjn', 'jj', 10, 12.0, 'male', 'pets/34_r3bRU7n.jpg', '2026-03-02 05:26:54'),
(13, 13, 'Rocky', 'Labrador', 3, 45.0, 'male', 'pets/34_DiwB9FP.jpg', '2026-03-02 06:48:47'),
(15, 14, 'shiro', 'labra', 1, 20.0, 'male', 'pets/35_vf9Br7c.webp', '2026-03-02 07:05:16'),
(16, 14, 'shiro', 'labra', 1, 20.0, 'male', 'pets/35_UC6rcjc.webp', '2026-03-02 07:08:45'),
(17, 15, 'Tom', 'husky', 8, 15.0, 'male', 'pets/35_WWyLCNT.webp', '2026-03-02 07:16:16'),
(18, 17, 'janjnj', 'nn', 5, 10.0, 'male', 'pets/35_4P28pK6.webp', '2026-03-15 07:14:33'),
(19, 17, 'shha', 'hbhb', 5, 10.0, 'male', 'pets/35_iSPk0dK.webp', '2026-03-15 09:22:16'),
(20, 26, 'Tom', 'labrador', 5, 10.0, 'male', 'pets/41.jpg', '2026-03-27 06:26:19'),
(21, 26, 'voodoo', 'husky', 8, 15.0, 'male', 'pets/37.jpg', '2026-03-27 06:29:47'),
(22, 27, 'shiro', 'labra', 1, 20.0, 'male', 'pets/34_Xd2wnTn.jpg', '2026-03-27 06:39:56'),
(23, 17, 'shiro', 'jh', 5, 5.0, 'male', 'pets/42.webp', '2026-04-09 02:39:53'),
(24, 17, 'shiro', 'labra', 5, 10.0, 'male', 'pets/dog-puppy-on-garden-royalty-free-image-1586966191_1.jpg', '2026-04-11 07:43:53'),
(25, 30, 'leo', 'German shepherd', 11, 20.0, 'male', 'pets/202105German-Shepherd-1358309706-scaled-1_1.jpg', '2026-04-13 00:20:59'),
(26, 30, 'rocky', 'Indian pariah', 10, 18.0, 'male', 'pets/street_dog_5.jpg', '2026-04-13 00:24:55'),
(27, 30, 'lily', 'golden retriever', 5, 10.0, 'female', 'pets/dog-puppy-on-garden-royalty-free-image-1586966191_1_JkVLOrL.jpg', '2026-04-13 01:00:36');

-- --------------------------------------------------------

--
-- Table structure for table `pet_health`
--

CREATE TABLE `pet_health` (
  `pet_health_id` int(11) NOT NULL,
  `pet_id` int(11) NOT NULL,
  `disease` varchar(30) DEFAULT NULL,
  `allergies` text DEFAULT NULL,
  `description` text DEFAULT NULL,
  `medicine` varchar(50) DEFAULT NULL,
  `last_vaccination` date DEFAULT NULL,
  `next_vaccination` date DEFAULT NULL,
  `vaccine_name` varchar(50) DEFAULT NULL,
  `Reminder_status` enum('pending','sent') DEFAULT NULL,
  `timestamp` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `pet_health`
--

INSERT INTO `pet_health` (`pet_health_id`, `pet_id`, `disease`, `allergies`, `description`, `medicine`, `last_vaccination`, `next_vaccination`, `vaccine_name`, `Reminder_status`, `timestamp`) VALUES
(1, 4, 'Skin Allergy', 'Dust', 'Bella shows mild itching and redness on the skin. Condition is stable with medication.', 'Apoquel 5.4mg', '2025-11-01', '2026-11-01', 'Anti-Rabies', 'pending', '2026-02-02 02:57:43'),
(2, 2, 'Tick Fever', NULL, 'High fever and lethargy observed', 'Doxycycline', '2025-12-16', '2026-03-16', 'DHPPi', 'pending', '2026-02-02 02:57:43'),
(3, 1, 'Ear Infection', 'Food allergy', 'Ear redness and discharge', 'Otomax Drops', '2026-02-06', '2026-10-06', 'Bordetella', 'pending', '2026-02-02 02:59:31'),
(4, 5, 'Worm Infection', 'None', 'Weight loss and dull coat', 'Drontal Plus', '2025-08-05', '2026-08-05', 'Deworming', 'pending', '2026-02-02 21:27:44'),
(8, 11, 'b  bhb', 'bhh', 'njnjn', 'hnhn', '2025-02-05', '2025-08-12', 'njnj', NULL, '2026-03-01 23:15:23'),
(9, 12, 'j,', 'mk', 'hbghbh', 'mm', '2025-05-06', '2026-08-02', 'mm,', NULL, '2026-03-02 05:28:06'),
(10, 13, 'kennel cough', 'stuffy nose', 'abc', 'abc', '2026-01-01', '2026-06-01', 'abc', NULL, '2026-03-02 06:51:37'),
(11, 15, 'Ear Infection', 'dust', 'ear infection', 'apoquel', '2026-01-12', '2027-01-11', 'dcpp', NULL, '2026-03-02 07:08:42'),
(12, 17, 'ear infection', 'dust', 'my dog has ear infection', 'himpyrin', '2025-08-12', '2026-08-12', 'rabies', NULL, '2026-03-02 07:17:33'),
(13, 19, 'hjsjnjs', 'jnjn', 'kmjkm', 'njnjnj', '2025-02-15', '2026-02-15', 'jnnjnj', NULL, '2026-03-15 09:22:45'),
(14, 20, 'skin infection', 'dust', 'Dog had vomiting and diarrhea caused by canine infection', 'cefpodoxime', '2025-02-12', '2025-02-12', 'parvorirus', NULL, '2026-03-27 06:29:00'),
(15, 21, 'gastrontretitis', 'chicken', 'he has fever', 'metronidazole', '2025-08-09', '2026-08-09', 'dhpp vaccine', NULL, '2026-03-27 06:33:30'),
(16, 22, 'Ticks', 'polien', 'muscle pain', 'doxycycline', '2025-08-13', '2026-08-14', 'DHPP vaccine', NULL, '2026-03-27 06:42:27'),
(17, 25, 'skin infection', 'dust', 'mild skin irritation on paws', 'itraxonazole', '2025-05-12', '2026-05-12', 'rabies', NULL, '2026-04-13 00:23:38'),
(18, 26, 'ear  infection', 'none', 'ear redness and wax buildup', 'ofloxcin drops', '2025-06-19', '2026-06-19', 'distemper', NULL, '2026-04-13 00:26:23');

-- --------------------------------------------------------

--
-- Table structure for table `product`
--

CREATE TABLE `product` (
  `product_id` int(11) NOT NULL,
  `product_name` varchar(70) NOT NULL,
  `category` varchar(30) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `description` text NOT NULL,
  `age_range` enum('puppy','adult') NOT NULL,
  `product_image` varchar(255) NOT NULL,
  `timestamp` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `product_form`
--

CREATE TABLE `product_form` (
  `product_id` int(11) NOT NULL,
  `product_name` varchar(255) NOT NULL,
  `category` varchar(100) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `description` longtext NOT NULL,
  `age_range` varchar(50) NOT NULL,
  `product_image` varchar(255) NOT NULL,
  `timestamp` datetime(6) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `product_form`
--

INSERT INTO `product_form` (`product_id`, `product_name`, `category`, `price`, `description`, `age_range`, `product_image`, `timestamp`) VALUES
(1, 'Pedigree Adult Dry Dog Food', 'Food', 799.98, 'Pedigree Adult Dry Dog Food, Chicken & Vegetables, 10 kg, Contains 37 Essential Nutrients, 100% Complete & Balanced Food for Adult Dogs', 'Adult', 'product_images/Pedigree_Adult_Dry_Dog_Food.jpg', '2026-02-01 07:39:01.437307'),
(2, ' Dog Vest', 'Accesories', 1400.00, 'Premium Reflective Dog Vest Harness| Soft Breathable| Padded Handle| Adjustable Straps & Dual Lock Buckle| No-Choke Design with Free Leash-22mm Chest 28-37inch All Giant Breeds 35-60Kg', 'Adult', 'product_images/dog_vest.jpg', '2026-02-02 01:55:35.347459'),
(3, 'Tails Dog Ball,', 'Toy', 499.00, 'Goofy Tails Dog Ball, Big Ball for Large Dogs, Dog Toys Large Breed, Non-Toxic Chew Toys for Dogs (Colour May Vary)', 'Adult', 'product_images/dog_toy.jpg', '2026-02-02 01:57:52.331884'),
(4, 'Puppy Dry Dog Food', 'Food', 1800.00, '\r\nDrools Puppy Dry Dog Food 10kg | Chicken & Egg Flavour | Promotes Optimum Growth | Omega 3 & 6 for Healthy Growth | Better Digestibility & Health | DHA for Smarter & Strong Puppy', 'puppy', 'product_images/dog_food.jpg', '2026-02-02 02:00:04.120707'),
(6, 'Dumbbell Plush Toy', 'Toy', 338.00, 'Goofy Tails Gym Series Dumbbell Plush Toy for Dogs | Squeaky Toy for Dogs and Puppies | Great for Playing Fetch and Retrieve (Red)', 'all', 'product_images/toy1.jpg', '2026-02-02 06:29:28.243376'),
(8, ' Dog Vest', 'Accesories', 1200.00, ' Dog Vest', 'all', 'product_images/dog_vest_vgNfsQB.jpg', '2026-02-08 05:03:47.332773');

-- --------------------------------------------------------

--
-- Table structure for table `shelter`
--

CREATE TABLE `shelter` (
  `shelter_id` int(11) NOT NULL,
  `shelter_name` varchar(50) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `contact` bigint(10) NOT NULL,
  `capacity` int(5) NOT NULL,
  `available_slot_count` int(5) NOT NULL,
  `timestamp` timestamp NOT NULL DEFAULT current_timestamp(),
  `address1` varchar(255) DEFAULT NULL,
  `address2` varchar(255) DEFAULT NULL,
  `area` varchar(100) DEFAULT NULL,
  `city` varchar(100) DEFAULT NULL,
  `landmark` varchar(255) DEFAULT NULL,
  `pincode` varchar(10) DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `shelter`
--

INSERT INTO `shelter` (`shelter_id`, `shelter_name`, `price`, `contact`, `capacity`, `available_slot_count`, `timestamp`, `address1`, `address2`, `area`, `city`, `landmark`, `pincode`, `user_id`) VALUES
(1, 'Furry Friends Home', 1200.00, 8756478596, 100, 15, '2026-01-31 09:24:59', 'Near Civil Hospital', 'Block C, Campus Road', 'Asarwa', 'Ahmedabad', 'Civil Hospital', '380016', NULL),
(2, 'Safe Tails Home', 900.00, 8578964235, 50, 30, '2026-02-02 05:59:58', 'Near ISRO Colony', 'Lane 4, Satellite Road', 'Satellite', 'Ahmedabad', 'ISRO Colony', '38001', NULL),
(3, 'Paws & Care', 1500.00, 9678564589, 80, 20, '2026-02-02 05:59:58', 'Near Lake Garden', 'Lake View Road', 'Kankaria', 'Ahmedabad', 'Kankaria Lake', '380002', NULL),
(4, 'FurCare Shelter', 1300.00, 9678541236, 150, 50, '2026-02-02 06:02:00', 'Near University Gate', 'University Main Road', 'Navrangpura', 'Ahmedabad', 'Gujarat University', '380009', NULL),
(5, 'Stray Love Shelter', 850.00, 8745692315, 60, 42, '2026-02-02 06:02:00', 'Opp. Hanuman Temple', 'Temple Street', 'Meghaninagar', 'Ahmedabad', 'Hanuman Temple', '380016', NULL),
(8, 'dog care', 500.00, 8964788888, 100, 99, '2026-03-26 10:49:11', 'hhhh', 'kkmk', 'kmkm', 'kmkm', 'mkmkm', '380008', 25),
(9, 'dog health', 50.00, 9665852228, 100, 99, '2026-03-27 01:31:13', 'iskon temple', 'satellite', 'satellite', 'ahmedabad', 'iskon temple', '380008', 28),
(10, 'care and cure pet home', 500.00, 9622864988, 30, 28, '2026-04-12 18:46:40', '14 sg highway', 'near prahlaad nagar gardern', 'prahladnagar', 'ahmedabad', 'prahladnagar nagar garden', '380051', 31),
(11, 'animal aid shelter', 650.00, 9986464646, 50, 50, '2026-04-12 18:49:00', '7 drive in road', 'near Himalaya mall', 'memnagar', 'ahmedabad', 'Himalaya mall', '380052', 32);

-- --------------------------------------------------------

--
-- Table structure for table `shelter_payment`
--

CREATE TABLE `shelter_payment` (
  `shelter_payment_id` int(11) NOT NULL,
  `request_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `shelter_id` int(11) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `payment_mode` enum('cash','online') NOT NULL,
  `payment_status` enum('pending','completed') NOT NULL,
  `payment_date` datetime NOT NULL,
  `timestamp` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `shelter_payment`
--

INSERT INTO `shelter_payment` (`shelter_payment_id`, `request_id`, `user_id`, `shelter_id`, `amount`, `payment_mode`, `payment_status`, `payment_date`, `timestamp`) VALUES
(1, 1, 1, 2, 13500.00, 'online', 'completed', '2026-01-01 11:38:19', '2026-02-02 06:12:18'),
(2, 2, 2, 5, 26350.00, 'online', 'completed', '2025-12-01 11:39:08', '2026-02-02 06:12:18'),
(3, 3, 3, 4, 3900.00, 'online', 'completed', '2026-01-18 11:39:08', '2026-02-02 06:12:18'),
(4, 4, 4, 3, 6000.00, 'online', 'completed', '2026-02-01 11:42:30', '2026-02-02 06:13:01'),
(5, 8, 17, 8, 1000.00, 'online', 'completed', '2026-03-26 19:50:25', '2026-03-26 14:20:25'),
(6, 11, 26, 9, 100.00, 'online', 'completed', '2026-03-27 07:08:09', '2026-03-27 01:38:09'),
(7, 7, 17, 2, 1800.00, 'online', 'completed', '2026-04-10 22:20:23', '2026-04-10 16:50:23'),
(8, 17, 30, 10, 2500.00, 'online', 'completed', '2026-04-13 00:53:22', '2026-04-12 19:23:22');

-- --------------------------------------------------------

--
-- Table structure for table `user_happypaws`
--

CREATE TABLE `user_happypaws` (
  `user_id` int(11) NOT NULL,
  `full_name` varchar(100) DEFAULT '',
  `email` varchar(50) NOT NULL,
  `contact` bigint(20) DEFAULT NULL,
  `address` varchar(100) DEFAULT '',
  `username` varchar(100) DEFAULT '',
  `password` varchar(255) NOT NULL,
  `role` enum('user','shelter','admin') NOT NULL DEFAULT 'user'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `user_happypaws`
--

INSERT INTO `user_happypaws` (`user_id`, `full_name`, `email`, `contact`, `address`, `username`, `password`, `role`) VALUES
(1, 'shruti patel', 'shruti57@gmail.com', 9856789651, 'House No. 45, Krishna Park Society,\r\nSatellite Road,\r\nAhmedabad – 380054,\r\nGujarat, India', 'shruti_123', 'patelshrut', 'user'),
(2, 'rohan shah', 'rohan45@gmail.com', 8567896589, 'Flat No. 504, Shivalik Heights, located near ISKCON Cross Road on S.G. Highway, Ahmedabad, Gujarat.', 'rohan_shah', 'rshah_4512', 'user'),
(3, 'Diya mehta', 'diya.125@gmail.com', 8754234678, 'Flat No. 302, Shree Residency\r\nNear Vastrapur Lake\r\nVastrapur, Ahmedabad – 380015\r\nGujarat, India', 'd@125', 'mehta@1256', 'user'),
(4, 'Viraj shah', 'virajshah@gmail.com', 7896452535, 'Plot No. 45, Shantinagar Society\r\nNear Maninagar Railway Station\r\nManinagar East, Ahmedabad – 380008', 'viraj@24', 'virajsha.1', 'user'),
(9, 'vraj', 'hkmodi2006@gmail.com', 4546456565, 'ejeej', 'vraj08', 'pbkdf2_sha256$1200000$c0YU9c1ZAgEQpNUssijfOs$LNAWyqFHWuSzFN5+T2zT3g3taScjU0MRLcEXWG35Nwg=', 'user'),
(10, 'sakshi', 'skmodi2005@gmail.com', 4645655989, 'kjjdijijd', 'sakshi10', 'pbkdf2_sha256$1200000$55a06temFZpkrtVQRw4Xsu$fTk5sMyQ2af3Tv18PUe865mSVvOl3MJC2KII8RcYKaU=', 'user'),
(11, 'kaushik', 'kr7271@gmail.com', 9898310289, 'sf 7 ashwamegh apartment, behind Durga school,maninagar', 'kaushik04', 'pbkdf2_sha256$1200000$04HTzUR3MyfhY0MnS4zJSw$+Xh1jGMQyn01iR4mbBKN9Wi9gBKYzCxQxpz8NugTpsU=', 'user'),
(12, 'Jahanvi', 'jahanvitewanitewani@gmail.com', 7878555155, 'Krishna apartment, naranura', 'jahanvi_123', 'pbkdf2_sha256$1200000$VrcBVqCiXtuJH2oXWPj8Jv$XxeMRZ1ldGmLrfbbDq4irE0Wcyh66qdh3SjFjyBAkVY=', 'user'),
(13, 'atharv kusre', 'kusre16@gmail.com', 9407703713, 'Bliss Homes3 PG,Ambavadi,Ahmedabad,Gujrat', 'Atharv_Kusre', 'pbkdf2_sha256$1200000$X074DFE2V8Q6nHBQlCuf9m$wC2e0kRQ3+09Ie31zwQVWhJJE7Z8gihLFoeCmGvxJdc=', 'user'),
(14, 'Janvi Tewani', 'janvi@gmail.com', 7878555155, 'naranpura, ahmedabad', 'janvi_123', 'pbkdf2_sha256$1200000$AOfWzXyVxTzrHy2ZwH5tZI$qmw4Skitpg0tXu+3Vy0m/USEKTxTyYsXQLsEfQbV6Xg=', 'user'),
(15, 'aryan yadav', 'aryan@gmail.com', 9875697468, 'shakti apartment near kankaria , maninagar', 'aryan08', 'pbkdf2_sha256$1200000$qIZaXzShzICEoFOhDzTTAS$XTYtzk4OD0q3nZPUAnmwnhsJehWTcsMCJXyujRkNJLE=', 'user'),
(16, 'kashish tewani', 'kashish@gmail.com', 8475121041, 'naranpura, ahmedabad', 'kashish_123', 'pbkdf2_sha256$1200000$aDctDOoPJ4qpNW67Qjkg1D$C307BK++6RCkbhiOjk9NUDmcmP/mQTel0u3qG1uffIM=', 'user'),
(17, 'Rahul', 'rahul@gmail.com', 9595926225, 'djnjdndndjnfnk', 'rahulpatel', 'pbkdf2_sha256$1200000$N7l8tAGhNkRrS7VFLmwi7m$g1dm0uhi5tr3sIoCsuZVYFwsSQy7dkE+ZL4H1z6GV64=', 'user'),
(25, 'paw', 'paw@gmail.com', 5458484844, 'jsbhs', 'paw', 'pbkdf2_sha256$720000$n8yvQ4buSehfdeKQEj2X4P$N7ne96VZzmsSGKRgkSG2E1GHd6H5t7P7ANzkm0Y2zts=', 'shelter'),
(26, 'priya', 'priya@gmail.com', 7896581256, 'sf 7,ashwameghapartment,behind Durga school', 'priya@123', 'pbkdf2_sha256$720000$6rQAljrhrqepjugdmD5ROb$c/GCpc8u+0BfVGaCbcYfx2S86GX/sMKx60QXO529mww=', 'user'),
(27, 'vidhi lalwani', 'vidhi@gmail.com', 8745173151, 'a/101, shantinagar society,naranpura, ahmedabad-380013', 'vidhi_16', 'pbkdf2_sha256$720000$iDiTIEu4x2Ce1uc9RFczuC$/4EhIwDh5lrf4QYykyP3wgMOHqukJ9twJjEuvbIQZk4=', 'user'),
(28, 'dog health', 'dog@gmail.com', 9898854554, 'near iskon temple', 'doghealth', 'pbkdf2_sha256$720000$W4hbQtp1gXYdRCDdWdHHhR$XTgeJygXOI1XOA208XipYaCH5EQumw7ejWclfJ9y0LM=', 'shelter'),
(30, 'vivaan', 'vivaan@gmail.com', 8932561664, 'Shakti aprtment near Mahadev mandir , maninagar', 'vivaan08', 'pbkdf2_sha256$720000$3vJhy0fOztlSZg3WKHnHFd$0HDdxkJdrpOqfVo42Wg5P5IsjD2DB/kvgGH+P8wQrTI=', 'user'),
(31, 'care and cute pet home', 'carecure@gmail.com', 9622864988, 'Prahladnagar', 'carecure', 'pbkdf2_sha256$720000$j6mD8ypjhTHW6zrOH5QpIp$dYcmRhKXXYMMTeMvn+cw8b72VpPd7Wb/aaJTflWRGn0=', 'shelter'),
(32, 'nidhi', 'nidhi@gmail.com', 9822153464, 'relief road, old city, ahmedabad', 'nidhishah', 'pbkdf2_sha256$720000$Nfy4kX2AGGORWzMjYjJ233$iAvv7YhgMFMoGiuXQJ+PM8TQ8QIVuPL7hrGpQl9WuPI=', 'shelter'),
(33, 'sakshimodi', 'sakshimodi103@gmail.com', 9724699998, 'Ashwamegh apartment,behind durga school, maninagar', 'sakshi05', 'pbkdf2_sha256$720000$Sx4NRriWZ7RohdLniNnbKk$DTZ7vl24a7C+jqS7IxGxy6E314zL2UoBsa+WIC7UsdI=', 'user');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `auth_group`
--
ALTER TABLE `auth_group`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Indexes for table `auth_group_permissions`
--
ALTER TABLE `auth_group_permissions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `auth_group_permissions_group_id_permission_id_0cd325b0_uniq` (`group_id`,`permission_id`),
  ADD KEY `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` (`permission_id`);

--
-- Indexes for table `auth_permission`
--
ALTER TABLE `auth_permission`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `auth_permission_content_type_id_codename_01ab375a_uniq` (`content_type_id`,`codename`);

--
-- Indexes for table `auth_user`
--
ALTER TABLE `auth_user`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- Indexes for table `auth_user_groups`
--
ALTER TABLE `auth_user_groups`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `auth_user_groups_user_id_group_id_94350c0c_uniq` (`user_id`,`group_id`),
  ADD KEY `auth_user_groups_group_id_97559544_fk_auth_group_id` (`group_id`);

--
-- Indexes for table `auth_user_user_permissions`
--
ALTER TABLE `auth_user_user_permissions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `auth_user_user_permissions_user_id_permission_id_14a6b632_uniq` (`user_id`,`permission_id`),
  ADD KEY `auth_user_user_permi_permission_id_1fbb5f2c_fk_auth_perm` (`permission_id`);

--
-- Indexes for table `boarding_request`
--
ALTER TABLE `boarding_request`
  ADD PRIMARY KEY (`request_id`),
  ADD KEY `u_id` (`user_id`),
  ADD KEY `petid` (`pet_id`),
  ADD KEY `shelter_id` (`shelter_id`);

--
-- Indexes for table `chat_history`
--
ALTER TABLE `chat_history`
  ADD PRIMARY KEY (`chat_id`),
  ADD KEY `chat_history_user_id_5da62d54_fk_user_happypaws_user_id` (`user_id`);

--
-- Indexes for table `django_admin_log`
--
ALTER TABLE `django_admin_log`
  ADD PRIMARY KEY (`id`),
  ADD KEY `django_admin_log_content_type_id_c4bce8eb_fk_django_co` (`content_type_id`),
  ADD KEY `django_admin_log_user_id_c564eba6_fk_auth_user_id` (`user_id`);

--
-- Indexes for table `django_content_type`
--
ALTER TABLE `django_content_type`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `django_content_type_app_label_model_76bd3d3b_uniq` (`app_label`,`model`);

--
-- Indexes for table `django_migrations`
--
ALTER TABLE `django_migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `django_session`
--
ALTER TABLE `django_session`
  ADD PRIMARY KEY (`session_key`),
  ADD KEY `django_session_expire_date_a5c62663` (`expire_date`);

--
-- Indexes for table `feedback`
--
ALTER TABLE `feedback`
  ADD PRIMARY KEY (`feedback_id`),
  ADD KEY `u_idd` (`user_id`);

--
-- Indexes for table `myadmin_passwordresettoken`
--
ALTER TABLE `myadmin_passwordresettoken`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `token` (`token`),
  ADD KEY `myadmin_passwordrese_user_id_4aaf0f00_fk_user_happ` (`user_id`);

--
-- Indexes for table `order_item`
--
ALTER TABLE `order_item`
  ADD PRIMARY KEY (`order_item_id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `productid` (`product_id`);

--
-- Indexes for table `order_table`
--
ALTER TABLE `order_table`
  ADD PRIMARY KEY (`order_id`),
  ADD KEY `userid` (`user_id`),
  ADD KEY `product_id` (`product_id`);

--
-- Indexes for table `pet`
--
ALTER TABLE `pet`
  ADD PRIMARY KEY (`pet_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `pet_health`
--
ALTER TABLE `pet_health`
  ADD PRIMARY KEY (`pet_health_id`),
  ADD KEY `pet_id` (`pet_id`);

--
-- Indexes for table `product`
--
ALTER TABLE `product`
  ADD PRIMARY KEY (`product_id`);

--
-- Indexes for table `product_form`
--
ALTER TABLE `product_form`
  ADD PRIMARY KEY (`product_id`);

--
-- Indexes for table `shelter`
--
ALTER TABLE `shelter`
  ADD PRIMARY KEY (`shelter_id`),
  ADD UNIQUE KEY `user_id` (`user_id`);

--
-- Indexes for table `shelter_payment`
--
ALTER TABLE `shelter_payment`
  ADD PRIMARY KEY (`shelter_payment_id`),
  ADD KEY `request_id` (`request_id`),
  ADD KEY `uid` (`user_id`),
  ADD KEY `shelterid` (`shelter_id`);

--
-- Indexes for table `user_happypaws`
--
ALTER TABLE `user_happypaws`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `auth_group`
--
ALTER TABLE `auth_group`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `auth_group_permissions`
--
ALTER TABLE `auth_group_permissions`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `auth_permission`
--
ALTER TABLE `auth_permission`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=77;

--
-- AUTO_INCREMENT for table `auth_user`
--
ALTER TABLE `auth_user`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `auth_user_groups`
--
ALTER TABLE `auth_user_groups`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `auth_user_user_permissions`
--
ALTER TABLE `auth_user_user_permissions`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `boarding_request`
--
ALTER TABLE `boarding_request`
  MODIFY `request_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `chat_history`
--
ALTER TABLE `chat_history`
  MODIFY `chat_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=33;

--
-- AUTO_INCREMENT for table `django_admin_log`
--
ALTER TABLE `django_admin_log`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `django_content_type`
--
ALTER TABLE `django_content_type`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `django_migrations`
--
ALTER TABLE `django_migrations`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=39;

--
-- AUTO_INCREMENT for table `feedback`
--
ALTER TABLE `feedback`
  MODIFY `feedback_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `myadmin_passwordresettoken`
--
ALTER TABLE `myadmin_passwordresettoken`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `order_item`
--
ALTER TABLE `order_item`
  MODIFY `order_item_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `order_table`
--
ALTER TABLE `order_table`
  MODIFY `order_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `pet`
--
ALTER TABLE `pet`
  MODIFY `pet_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `pet_health`
--
ALTER TABLE `pet_health`
  MODIFY `pet_health_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `product`
--
ALTER TABLE `product`
  MODIFY `product_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `product_form`
--
ALTER TABLE `product_form`
  MODIFY `product_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `shelter`
--
ALTER TABLE `shelter`
  MODIFY `shelter_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `shelter_payment`
--
ALTER TABLE `shelter_payment`
  MODIFY `shelter_payment_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `user_happypaws`
--
ALTER TABLE `user_happypaws`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=34;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `auth_group_permissions`
--
ALTER TABLE `auth_group_permissions`
  ADD CONSTRAINT `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  ADD CONSTRAINT `auth_group_permissions_group_id_b120cbf9_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`);

--
-- Constraints for table `auth_permission`
--
ALTER TABLE `auth_permission`
  ADD CONSTRAINT `auth_permission_content_type_id_2f476e4b_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`);

--
-- Constraints for table `auth_user_groups`
--
ALTER TABLE `auth_user_groups`
  ADD CONSTRAINT `auth_user_groups_group_id_97559544_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`),
  ADD CONSTRAINT `auth_user_groups_user_id_6a12ed8b_fk_auth_user_id` FOREIGN KEY (`user_id`) REFERENCES `auth_user` (`id`);

--
-- Constraints for table `auth_user_user_permissions`
--
ALTER TABLE `auth_user_user_permissions`
  ADD CONSTRAINT `auth_user_user_permi_permission_id_1fbb5f2c_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  ADD CONSTRAINT `auth_user_user_permissions_user_id_a95ead1b_fk_auth_user_id` FOREIGN KEY (`user_id`) REFERENCES `auth_user` (`id`);

--
-- Constraints for table `boarding_request`
--
ALTER TABLE `boarding_request`
  ADD CONSTRAINT `petid` FOREIGN KEY (`pet_id`) REFERENCES `pet` (`pet_id`),
  ADD CONSTRAINT `shelter_id` FOREIGN KEY (`shelter_id`) REFERENCES `shelter` (`shelter_id`),
  ADD CONSTRAINT `u_id` FOREIGN KEY (`user_id`) REFERENCES `user_happypaws` (`user_id`);

--
-- Constraints for table `chat_history`
--
ALTER TABLE `chat_history`
  ADD CONSTRAINT `chat_history_user_id_5da62d54_fk_user_happypaws_user_id` FOREIGN KEY (`user_id`) REFERENCES `user_happypaws` (`user_id`);

--
-- Constraints for table `django_admin_log`
--
ALTER TABLE `django_admin_log`
  ADD CONSTRAINT `django_admin_log_content_type_id_c4bce8eb_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`),
  ADD CONSTRAINT `django_admin_log_user_id_c564eba6_fk_auth_user_id` FOREIGN KEY (`user_id`) REFERENCES `auth_user` (`id`);

--
-- Constraints for table `feedback`
--
ALTER TABLE `feedback`
  ADD CONSTRAINT `u_idd` FOREIGN KEY (`user_id`) REFERENCES `user_happypaws` (`user_id`);

--
-- Constraints for table `myadmin_passwordresettoken`
--
ALTER TABLE `myadmin_passwordresettoken`
  ADD CONSTRAINT `myadmin_passwordrese_user_id_4aaf0f00_fk_user_happ` FOREIGN KEY (`user_id`) REFERENCES `user_happypaws` (`user_id`);

--
-- Constraints for table `order_item`
--
ALTER TABLE `order_item`
  ADD CONSTRAINT `order_id` FOREIGN KEY (`order_id`) REFERENCES `order_table` (`order_id`),
  ADD CONSTRAINT `productid` FOREIGN KEY (`product_id`) REFERENCES `product_form` (`product_id`);

--
-- Constraints for table `order_table`
--
ALTER TABLE `order_table`
  ADD CONSTRAINT `product_id` FOREIGN KEY (`product_id`) REFERENCES `product_form` (`product_id`),
  ADD CONSTRAINT `userid` FOREIGN KEY (`user_id`) REFERENCES `user_happypaws` (`user_id`);

--
-- Constraints for table `pet`
--
ALTER TABLE `pet`
  ADD CONSTRAINT `user_id` FOREIGN KEY (`user_id`) REFERENCES `user_happypaws` (`user_id`);

--
-- Constraints for table `pet_health`
--
ALTER TABLE `pet_health`
  ADD CONSTRAINT `pet_id` FOREIGN KEY (`pet_id`) REFERENCES `pet` (`pet_id`);

--
-- Constraints for table `shelter`
--
ALTER TABLE `shelter`
  ADD CONSTRAINT `shelter_user_id_d787f003_fk_user_happypaws_user_id` FOREIGN KEY (`user_id`) REFERENCES `user_happypaws` (`user_id`);

--
-- Constraints for table `shelter_payment`
--
ALTER TABLE `shelter_payment`
  ADD CONSTRAINT `request_id` FOREIGN KEY (`request_id`) REFERENCES `boarding_request` (`request_id`),
  ADD CONSTRAINT `shelterid` FOREIGN KEY (`shelter_id`) REFERENCES `shelter` (`shelter_id`),
  ADD CONSTRAINT `uid` FOREIGN KEY (`user_id`) REFERENCES `user_happypaws` (`user_id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
