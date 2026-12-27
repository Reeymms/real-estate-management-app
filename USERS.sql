USERS
 email           VARCHAR(255)      PK
 name            VARCHAR(255)
 
AGENTS
 user_email      VARCHAR(255)      PK, FK → USERS(email)
 job_title       VARCHAR(255)
 agency          VARCHAR(255)
 contact_info    TEXT
 
PROSPECTIVE_RENTERS
 user_email        VARCHAR(255)    PK, FK → USERS(email)
 rental_preference TEXT
 preferred_location VARCHAR(255)
 
ADDRESSES
 address_id      SERIAL            PK
 street          VARCHAR(255)
 zip_code        VARCHAR(20)
 
USER_ADDRESSES
 user_email      VARCHAR(255)      PK, FK → USERS(email)
 address_id      INTEGER           PK, FK → ADDRESSES(address_id)
 
CREDIT_CARDS
 card_number     VARCHAR(20)       PK
 cvv             VARCHAR(10)
 user_email      VARCHAR(255)      FK → PROSPECTIVE_RENTERS(user_email)
 billing_address_id INTEGER         FK → ADDRESSES(address_id)
 
PROPERTIES
 property_id     SERIAL            PK
 type            VARCHAR(50)       NOT NULL   -- discriminator: House|Apartment|CommercialBuilding
 location        VARCHAR(255)
 description     TEXT
 price           NUMERIC(10,2)
 square_footage  INTEGER
 city            VARCHAR(100)
 state           VARCHAR(100)
 
HOUSES
 property_id     INTEGER           PK, FK → PROPERTIES(property_id)
 number_of_rooms INTEGER
 
APARTMENTS
 property_id     INTEGER           PK, FK → PROPERTIES(property_id)
 building_type   VARCHAR(100)
 
COMMERCIAL_BUILDINGS
 property_id     INTEGER           PK, FK → PROPERTIES(property_id)
 business_type   VARCHAR(255)
 
BOOKINGS
 booking_id      SERIAL            PK
 renter_email    VARCHAR(255)      FK → PROSPECTIVE_RENTERS(user_email)
 property_id     INTEGER           FK → PROPERTIES(property_id)
 start_date      DATE
 end_date        DATE
 card_number     VARCHAR(20)       FK → CREDIT_CARDS(card_number)
 cost            NUMERIC(10,2)
 
SEARCHES
 search_id       SERIAL            PK
 user_email      VARCHAR(255)      FK → USERS(email)
 location        VARCHAR(255)
 search_date     DATE





BEGIN;
 
--
-- 1. Users and specializations
--
CREATE TABLE users (
 email       VARCHAR(255) PRIMARY KEY,
 name        VARCHAR(255) NOT NULL
);
 
CREATE TABLE agents (
 user_email   VARCHAR(255) PRIMARY KEY,
 job_title    VARCHAR(255),
 agency       VARCHAR(255),
 contact_info TEXT,
 FOREIGN KEY(user_email) REFERENCES users(email) ON DELETE CASCADE
);
 
CREATE TABLE prospective_renters (
 user_email         VARCHAR(255) PRIMARY KEY,
 rental_preference  TEXT,
 preferred_location VARCHAR(255),
 FOREIGN KEY(user_email) REFERENCES users(email) ON DELETE CASCADE
);
 
--
-- 2. Addresses and user–address relationship
--
CREATE TABLE addresses (
 address_id SERIAL PRIMARY KEY,
 street     VARCHAR(255) NOT NULL,
 zip_code   VARCHAR(20)  NOT NULL
);
 
CREATE TABLE user_addresses (
 user_email VARCHAR(255) NOT NULL,
 address_id INTEGER        NOT NULL,
 PRIMARY KEY(user_email, address_id),
 FOREIGN KEY(user_email) REFERENCES users(email) ON DELETE CASCADE,
 FOREIGN KEY(address_id) REFERENCES addresses(address_id) ON DELETE CASCADE
);
 
--
-- 3. Credit cards (owned by prospective renters)
--
CREATE TABLE credit_cards (
 card_number        VARCHAR(20) PRIMARY KEY,
 cvv                VARCHAR(10) NOT NULL,
 user_email         VARCHAR(255) NOT NULL,
 billing_address_id INTEGER      NOT NULL,
 FOREIGN KEY(user_email) REFERENCES prospective_renters(user_email) ON DELETE CASCADE,
 FOREIGN KEY(billing_address_id) REFERENCES addresses(address_id)
);
 
--
-- 4. Properties and subtypes
--
CREATE TABLE properties (
 property_id    SERIAL       PRIMARY KEY,
 type           VARCHAR(50)  NOT NULL
    CHECK(type IN ('House','Apartment','CommercialBuilding')),
 location       VARCHAR(255),
 description    TEXT,
 price          NUMERIC(10,2),
 square_footage INTEGER,
 city           VARCHAR(100),
 state          VARCHAR(100)
);
 
CREATE TABLE houses (
 property_id      INTEGER PRIMARY KEY,
 number_of_rooms  INTEGER,
 FOREIGN KEY(property_id) REFERENCES properties(property_id) ON DELETE CASCADE
);
 
CREATE TABLE apartments (
 property_id    INTEGER PRIMARY KEY,
 building_type  VARCHAR(100),
 FOREIGN KEY(property_id) REFERENCES properties(property_id) ON DELETE CASCADE
);
 
CREATE TABLE commercial_buildings (
 property_id   INTEGER PRIMARY KEY,
 business_type VARCHAR(255),
 FOREIGN KEY(property_id) REFERENCES properties(property_id) ON DELETE CASCADE
);
 
--
-- 5. Bookings
--
CREATE TABLE bookings (
 booking_id   SERIAL      PRIMARY KEY,
 renter_email VARCHAR(255) NOT NULL,
 property_id  INTEGER      NOT NULL,
 start_date   DATE         NOT NULL,
 end_date     DATE         NOT NULL,
 card_number  VARCHAR(20)  NOT NULL,
 cost         NUMERIC(10,2)NOT NULL,
 FOREIGN KEY(renter_email) REFERENCES prospective_renters(user_email) ON DELETE CASCADE,
 FOREIGN KEY(property_id)  REFERENCES properties(property_id)  ON DELETE CASCADE,
 FOREIGN KEY(card_number)  REFERENCES credit_cards(card_number),
 CHECK (end_date > start_date)
);
 
--
-- 6. (Optional) Search history
--
CREATE TABLE searches (
 search_id   SERIAL      PRIMARY KEY,
 user_email  VARCHAR(255) NOT NULL,
 location    VARCHAR(255),
 search_date DATE,
 FOREIGN KEY(user_email) REFERENCES users(email) ON DELETE CASCADE
);
 
--
-- 7. Indexes for faster lookups
--
CREATE INDEX idx_properties_location ON properties(location);
CREATE INDEX idx_properties_price    ON properties(price);
CREATE INDEX idx_properties_city     ON properties(city);
 
CREATE INDEX idx_bookings_renter      ON bookings(renter_email);
CREATE INDEX idx_bookings_property   ON bookings(property_id);
 
CREATE INDEX idx_creditcards_user     ON credit_cards(user_email);
 
COMMIT;