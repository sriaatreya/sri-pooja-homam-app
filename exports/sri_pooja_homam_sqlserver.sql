-- ====================================================================
-- Sri Pooja Homam — SQL Server 2022 / SSMS 22 compatible schema + data
-- Generated from MongoDB collections on the current live database.
-- Run as-is in SSMS: File -> Open -> this .sql file -> F5
-- ====================================================================

IF DB_ID(N'SriPoojaHomam') IS NULL
BEGIN
    CREATE DATABASE SriPoojaHomam;
END
GO

USE SriPoojaHomam;
GO

IF OBJECT_ID('dbo.push_tokens', 'U') IS NOT NULL DROP TABLE dbo.push_tokens;
IF OBJECT_ID('dbo.bookings',    'U') IS NOT NULL DROP TABLE dbo.bookings;
IF OBJECT_ID('dbo.videos',      'U') IS NOT NULL DROP TABLE dbo.videos;
IF OBJECT_ID('dbo.live_streams','U') IS NOT NULL DROP TABLE dbo.live_streams;
IF OBJECT_ID('dbo.poojas',      'U') IS NOT NULL DROP TABLE dbo.poojas;
IF OBJECT_ID('dbo.temples',     'U') IS NOT NULL DROP TABLE dbo.temples;
IF OBJECT_ID('dbo.users',       'U') IS NOT NULL DROP TABLE dbo.users;
GO

-- ==================== USERS ====================
CREATE TABLE dbo.users (
    id              NVARCHAR(36)   NOT NULL PRIMARY KEY,
    mobile          NVARCHAR(15)   NOT NULL UNIQUE,
    password_hash   NVARCHAR(200)  NOT NULL,
    role            NVARCHAR(20)   NOT NULL DEFAULT N'devotee',
    full_name       NVARCHAR(120)  NULL,
    email           NVARCHAR(120)  NULL,
    address         NVARCHAR(300)  NULL,
    city            NVARCHAR(60)   NULL,
    pincode         NVARCHAR(10)   NULL,
    is_active       BIT            NOT NULL DEFAULT 1,
    verified        BIT            NOT NULL DEFAULT 0,
    photo_url       NVARCHAR(MAX)  NULL,
    created_at      DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE INDEX IX_users_role ON dbo.users(role);

-- ==================== TEMPLES ====================
CREATE TABLE dbo.temples (
    id              NVARCHAR(36)   NOT NULL PRIMARY KEY,
    name            NVARCHAR(200)  NOT NULL,
    description     NVARCHAR(MAX)  NULL,
    location        NVARCHAR(200)  NULL,
    image_url       NVARCHAR(1000) NULL,
    deity           NVARCHAR(120)  NULL,
    gallery         NVARCHAR(MAX)  NULL,
    created_at      DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME()
);

-- ==================== POOJAS ====================
CREATE TABLE dbo.poojas (
    id              NVARCHAR(36)   NOT NULL PRIMARY KEY,
    temple_id       NVARCHAR(36)   NOT NULL,
    name            NVARCHAR(200)  NOT NULL,
    description     NVARCHAR(MAX)  NULL,
    price           DECIMAL(10,2)  NOT NULL DEFAULT 0,
    duration_minutes INT           NOT NULL DEFAULT 30,
    pooja_type      NVARCHAR(20)   NOT NULL DEFAULT N'pooja',
    image_url       NVARCHAR(1000) NULL,
    is_active       BIT            NOT NULL DEFAULT 1,
    created_at      DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_poojas_temple FOREIGN KEY (temple_id) REFERENCES dbo.temples(id) ON DELETE CASCADE
);
CREATE INDEX IX_poojas_temple ON dbo.poojas(temple_id);

-- ==================== BOOKINGS ====================
CREATE TABLE dbo.bookings (
    id                   NVARCHAR(36)   NOT NULL PRIMARY KEY,
    user_id              NVARCHAR(36)   NOT NULL,
    pooja_id             NVARCHAR(36)   NOT NULL,
    temple_id            NVARCHAR(36)   NULL,
    pooja_name           NVARCHAR(200)  NULL,
    pooja_type           NVARCHAR(20)   NULL,
    devotee_name         NVARCHAR(120)  NULL,
    gotra                NVARCHAR(120)  NULL,
    amount               DECIMAL(10,2)  NOT NULL DEFAULT 0,
    scheduled_at         DATETIME2      NULL,
    status               NVARCHAR(20)   NOT NULL DEFAULT N'pending',
    payment_status       NVARCHAR(20)   NOT NULL DEFAULT N'pending',
    razorpay_payment_id  NVARCHAR(100)  NULL,
    paid_at              DATETIME2      NULL,
    created_at           DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_bookings_user   FOREIGN KEY (user_id)   REFERENCES dbo.users(id),
    CONSTRAINT FK_bookings_pooja  FOREIGN KEY (pooja_id)  REFERENCES dbo.poojas(id),
    CONSTRAINT FK_bookings_temple FOREIGN KEY (temple_id) REFERENCES dbo.temples(id)
);
CREATE INDEX IX_bookings_user    ON dbo.bookings(user_id);
CREATE INDEX IX_bookings_pooja   ON dbo.bookings(pooja_id);
CREATE INDEX IX_bookings_status  ON dbo.bookings(status);
CREATE INDEX IX_bookings_payment ON dbo.bookings(payment_status);

-- ==================== LIVE_STREAMS ====================
CREATE TABLE dbo.live_streams (
    id              NVARCHAR(36)   NOT NULL PRIMARY KEY,
    temple_id       NVARCHAR(36)   NULL,
    pooja_id        NVARCHAR(36)   NULL,
    title           NVARCHAR(200)  NOT NULL,
    description     NVARCHAR(MAX)  NULL,
    stream_url      NVARCHAR(1000) NULL,
    channel_name    NVARCHAR(120)  NULL,
    provider        NVARCHAR(20)   NOT NULL DEFAULT N'hls',
    is_paid_only    BIT            NOT NULL DEFAULT 1,
    is_live         BIT            NOT NULL DEFAULT 1,
    created_at      DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_live_streams_temple FOREIGN KEY (temple_id) REFERENCES dbo.temples(id),
    CONSTRAINT FK_live_streams_pooja  FOREIGN KEY (pooja_id)  REFERENCES dbo.poojas(id)
);
CREATE INDEX IX_live_streams_is_live ON dbo.live_streams(is_live);

-- ==================== VIDEOS ====================
CREATE TABLE dbo.videos (
    id              NVARCHAR(36)   NOT NULL PRIMARY KEY,
    title           NVARCHAR(200)  NOT NULL,
    description     NVARCHAR(MAX)  NULL,
    url             NVARCHAR(1000) NULL,
    thumbnail       NVARCHAR(1000) NULL,
    caption         NVARCHAR(MAX)  NULL,
    watermark_logo  NVARCHAR(1000) NULL,
    temple_id       NVARCHAR(36)   NULL,
    created_at      DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_videos_temple FOREIGN KEY (temple_id) REFERENCES dbo.temples(id)
);

-- ==================== PUSH_TOKENS ====================
CREATE TABLE dbo.push_tokens (
    token           NVARCHAR(200)  NOT NULL PRIMARY KEY,
    user_id         NVARCHAR(36)   NOT NULL,
    platform        NVARCHAR(20)   NOT NULL DEFAULT N'expo',
    created_at      DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME(),
    updated_at      DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_push_tokens_user FOREIGN KEY (user_id) REFERENCES dbo.users(id) ON DELETE CASCADE
);
CREATE INDEX IX_push_tokens_user ON dbo.push_tokens(user_id);
GO


-- ==================== DATA ====================
SET XACT_ABORT ON;
BEGIN TRANSACTION;
GO


-- users (5 rows)
INSERT INTO dbo.users (id,mobile,password_hash,role,full_name,email,address,city,pincode,is_active,verified,photo_url,created_at) VALUES (N'5a78b588-2d0c-4910-9db1-c4acb61ba6ff',N'9999999999',N'$2b$12$jII25EbM8iYoqDjkKYi6AuV/mbtMUyApXgUhfhGOa7rYLw7b09lgm',N'super_admin',N'Super Admin',N'admin@sripoojahomam.com',N'HQ',N'Hyderabad',N'500001',1,1,NULL,N'2026-04-19T04:19:18.675680');
INSERT INTO dbo.users (id,mobile,password_hash,role,full_name,email,address,city,pincode,is_active,verified,photo_url,created_at) VALUES (N'b0a77515-2ee8-4dba-8757-afdcd6eb078c',N'9776573159',N'$2b$12$ZVineJSMjbI31RJgvMRvIu1uD.VSaaePEA24D5GvYMIvxv7Dqrh7K',N'devotee',N'Test Devotee',N'test1776573159@example.com',N'123 Test Street',N'Hyderabad',N'500001',1,1,NULL,N'2026-04-19T04:32:39.650117');
INSERT INTO dbo.users (id,mobile,password_hash,role,full_name,email,address,city,pincode,is_active,verified,photo_url,created_at) VALUES (N'ddbfc483-e900-4169-9b8d-031ab8c38ec5',N'9776573161',N'$2b$12$jkROw0dCTy5Xqed62ZBoHuTinczst58ZBuv6GDIaPCNKf6YAJWAgO',N'devotee',N'Unpaid Devotee',N'unpaid1776573161@example.com',N'Test',N'Test',N'500001',1,1,NULL,N'2026-04-19T04:32:42.252197');
INSERT INTO dbo.users (id,mobile,password_hash,role,full_name,email,address,city,pincode,is_active,verified,photo_url,created_at) VALUES (N'b2776cae-0521-4621-9067-374c68298341',N'9876576701',N'$2b$12$v3YFnlogbSO0KZr7qKF0WOUJmK3xBAw2omfBZy9nblXRXitnum6jS',N'devotee',N'Ravi Kumar',N'ravi.kumar.d983fb16@example.com',N'12 Temple Street',N'Chennai',N'600001',1,1,NULL,N'2026-04-19T05:31:42.095189');
INSERT INTO dbo.users (id,mobile,password_hash,role,full_name,email,address,city,pincode,is_active,verified,photo_url,created_at) VALUES (N'b0343bd6-277a-4e61-8485-1de3b908d2eb',N'9876576702',N'$2b$12$DaL1vzkAxl0MFKDdJomzZOPxISYUnG88AKQpzRGJHz.35KnYAI8Y6',N'devotee',N'Ravi Kumar',N'ravi.kumar.4efbd5c6@example.com',N'12 Temple Street',N'Chennai',N'600001',1,1,NULL,N'2026-04-19T05:31:42.405167');

-- temples (2 rows)
INSERT INTO dbo.temples (id,name,description,location,image_url,deity,gallery,created_at) VALUES (N'eac027b6-1e82-4351-a084-500f9fec6af5',N'Sri Venkateswara Temple',N'One of the most sacred and visited Hindu temples, dedicated to Lord Venkateswara, an incarnation of Vishnu.',N'Tirumala, Andhra Pradesh',NULL,N'Lord Venkateswara',NULL,N'2026-04-19T04:19:18.677330');
INSERT INTO dbo.temples (id,name,description,location,image_url,deity,gallery,created_at) VALUES (N'2ca3f78c-65b3-495d-92e1-50baf15dfce1',N'Sri Kanaka Durga Temple',N'Ancient temple of Goddess Kanaka Durga on Indrakeeladri Hill, overlooking the Krishna River.',N'Vijayawada, Andhra Pradesh',NULL,N'Goddess Durga',NULL,N'2026-04-19T04:19:18.677347');

-- poojas (7 rows)
INSERT INTO dbo.poojas (id,temple_id,name,description,price,duration_minutes,pooja_type,image_url,is_active,created_at) VALUES (N'd723f61b-ea4f-40dc-9da6-4fb43b4cfd55',N'eac027b6-1e82-4351-a084-500f9fec6af5',N'Abhishekam',N'Sacred bathing ritual of the deity with milk, honey, ghee and sacred water.',501.0,NULL,NULL,NULL,NULL,N'2026-04-19T04:19:18.677835');
INSERT INTO dbo.poojas (id,temple_id,name,description,price,duration_minutes,pooja_type,image_url,is_active,created_at) VALUES (N'83ecaa81-adb6-4f01-877d-4d03fb453c05',N'eac027b6-1e82-4351-a084-500f9fec6af5',N'Sudarshana Homam',N'Powerful fire ritual to invoke Lord Sudarshana for protection and removal of obstacles.',1501.0,NULL,NULL,NULL,NULL,N'2026-04-19T04:19:18.677844');
INSERT INTO dbo.poojas (id,temple_id,name,description,price,duration_minutes,pooja_type,image_url,is_active,created_at) VALUES (N'd7e150cf-6ed6-4fa0-9e23-d110bd95ae79',N'eac027b6-1e82-4351-a084-500f9fec6af5',N'Archana',N'108 name chanting with flowers and offerings in your name and gotra.',251.0,NULL,NULL,NULL,NULL,N'2026-04-19T04:19:18.677852');
INSERT INTO dbo.poojas (id,temple_id,name,description,price,duration_minutes,pooja_type,image_url,is_active,created_at) VALUES (N'e7417365-6ede-408d-af34-e95f898cf860',N'2ca3f78c-65b3-495d-92e1-50baf15dfce1',N'Abhishekam',N'Sacred bathing ritual of the deity with milk, honey, ghee and sacred water.',501.0,NULL,NULL,NULL,NULL,N'2026-04-19T04:19:18.677865');
INSERT INTO dbo.poojas (id,temple_id,name,description,price,duration_minutes,pooja_type,image_url,is_active,created_at) VALUES (N'c56023a8-d395-4a9b-a80e-62c36709f9f3',N'2ca3f78c-65b3-495d-92e1-50baf15dfce1',N'Sudarshana Homam',N'Powerful fire ritual to invoke Lord Sudarshana for protection and removal of obstacles.',1501.0,NULL,NULL,NULL,NULL,N'2026-04-19T04:19:18.677873');
INSERT INTO dbo.poojas (id,temple_id,name,description,price,duration_minutes,pooja_type,image_url,is_active,created_at) VALUES (N'4606b60d-9dfa-473b-ab85-73bafc21b0de',N'2ca3f78c-65b3-495d-92e1-50baf15dfce1',N'Archana',N'108 name chanting with flowers and offerings in your name and gotra.',251.0,NULL,NULL,NULL,NULL,N'2026-04-19T04:19:18.677879');
INSERT INTO dbo.poojas (id,temple_id,name,description,price,duration_minutes,pooja_type,image_url,is_active,created_at) VALUES (N'573c14e4-e66c-4706-b3fa-ad2744b1b873',N'eac027b6-1e82-4351-a084-500f9fec6af5',N'Test Pooja',N'Test pooja for automated testing',101.0,NULL,NULL,NULL,NULL,N'2026-04-19T04:32:40.822731');

-- bookings (4 rows)
INSERT INTO dbo.bookings (id,user_id,pooja_id,temple_id,pooja_name,pooja_type,devotee_name,gotra,amount,scheduled_at,status,payment_status,razorpay_payment_id,paid_at,created_at) VALUES (N'8b958ee5-ae78-4fe8-9a19-78f87ccdc8cd',N'b0a77515-2ee8-4dba-8757-afdcd6eb078c',N'd723f61b-ea4f-40dc-9da6-4fb43b4cfd55',N'eac027b6-1e82-4351-a084-500f9fec6af5',N'Abhishekam',N'pooja',N'Test Devotee',N'Test Gotra',501.0,N'2026-04-21T04:19:18.677828',N'confirmed',N'paid',N'pay_test123',N'2026-04-19T04:32:41.069862',N'2026-04-19T04:32:40.952488');
INSERT INTO dbo.bookings (id,user_id,pooja_id,temple_id,pooja_name,pooja_type,devotee_name,gotra,amount,scheduled_at,status,payment_status,razorpay_payment_id,paid_at,created_at) VALUES (N'f680673a-cbff-4152-aa67-302192135b8e',N'5a78b588-2d0c-4910-9db1-c4acb61ba6ff',N'e7417365-6ede-408d-af34-e95f898cf860',N'2ca3f78c-65b3-495d-92e1-50baf15dfce1',N'Abhishekam',N'pooja',N'Super Admin',N'',501.0,N'2026-04-21T04:19:18.677863',N'pending_payment',N'pending',NULL,NULL,N'2026-04-19T04:35:00.401952');
INSERT INTO dbo.bookings (id,user_id,pooja_id,temple_id,pooja_name,pooja_type,devotee_name,gotra,amount,scheduled_at,status,payment_status,razorpay_payment_id,paid_at,created_at) VALUES (N'3a721619-4aea-4c65-bcb7-345009f7c9a1',N'5a78b588-2d0c-4910-9db1-c4acb61ba6ff',N'e7417365-6ede-408d-af34-e95f898cf860',N'2ca3f78c-65b3-495d-92e1-50baf15dfce1',N'Abhishekam',N'pooja',N'Super Admin',N'',501.0,N'2026-04-21T04:19:18.677863',N'confirmed',N'paid',N'pay_mock_1776573335751',N'2026-04-19T04:35:35.794206',N'2026-04-19T04:35:32.767750');
INSERT INTO dbo.bookings (id,user_id,pooja_id,temple_id,pooja_name,pooja_type,devotee_name,gotra,amount,scheduled_at,status,payment_status,razorpay_payment_id,paid_at,created_at) VALUES (N'7d76abfb-f92e-4c12-9932-facf634391e1',N'b2776cae-0521-4621-9067-374c68298341',N'd723f61b-ea4f-40dc-9da6-4fb43b4cfd55',N'eac027b6-1e82-4351-a084-500f9fec6af5',N'Abhishekam',N'pooja',N'Ravi Kumar',N'Kashyapa',501.0,N'2026-04-21T04:19:18.677828',N'confirmed',N'paid',N'pay_956ee73e020e4b7a',N'2026-04-19T05:31:42.421761',N'2026-04-19T05:31:42.419579');

-- live_streams (3 rows)
INSERT INTO dbo.live_streams (id,temple_id,pooja_id,title,description,stream_url,channel_name,provider,is_paid_only,is_live,created_at) VALUES (N'9ed190ff-2ae0-4240-a51b-f551bf9a2389',N'eac027b6-1e82-4351-a084-500f9fec6af5',NULL,N'Live Suprabhatam Seva',NULL,N'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',NULL,NULL,1,1,N'2026-04-19T04:19:18.678678');
INSERT INTO dbo.live_streams (id,temple_id,pooja_id,title,description,stream_url,channel_name,provider,is_paid_only,is_live,created_at) VALUES (N'7ca24f09-125c-448d-870b-7fdd56349d46',N'eac027b6-1e82-4351-a084-500f9fec6af5',NULL,N'Test Live Stream',NULL,N'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',NULL,NULL,1,1,N'2026-04-19T04:32:41.886489');
INSERT INTO dbo.live_streams (id,temple_id,pooja_id,title,description,stream_url,channel_name,provider,is_paid_only,is_live,created_at) VALUES (N'ddbe0de4-63af-4825-8925-079dc8f035c2',N'2ca3f78c-65b3-495d-92e1-50baf15dfce1',NULL,N'Evening Aarti Darshan',NULL,N'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',NULL,NULL,1,1,N'2026-04-19T04:45:48.452797');

-- videos (2 rows)
INSERT INTO dbo.videos (id,title,description,url,thumbnail,caption,watermark_logo,temple_id,created_at) VALUES (N'924f6aed-60f1-465c-a2c6-154aa6f1fc19',N'Morning Suprabhatam',NULL,NULL,N'https://images.pexels.com/photos/36609017/pexels-photo-36609017.jpeg?auto=compress&cs=tinysrgb&dpr=2&h=650&w=940',N'Experience divine morning wake-up call chants at Tirumala',NULL,N'eac027b6-1e82-4351-a084-500f9fec6af5',N'2026-04-19T04:19:18.678321');
INSERT INTO dbo.videos (id,title,description,url,thumbnail,caption,watermark_logo,temple_id,created_at) VALUES (N'd3c69abc-c96e-4d6c-88b2-22f458e19f54',N'Kanaka Durga Aarti',NULL,NULL,N'https://images.pexels.com/photos/30679068/pexels-photo-30679068.jpeg?auto=compress&cs=tinysrgb&dpr=2&h=650&w=940',N'Witness the powerful evening aarti of Goddess Durga',NULL,N'2ca3f78c-65b3-495d-92e1-50baf15dfce1',N'2026-04-19T04:19:18.678334');

-- push_tokens (2 rows)
INSERT INTO dbo.push_tokens (token,user_id,platform,created_at,updated_at) VALUES (N'ExponentPushToken[test-41405be7d534]',N'b2776cae-0521-4621-9067-374c68298341',N'android',N'2026-04-19T05:31:42.105257',N'2026-04-19T05:31:42.105242');
INSERT INTO dbo.push_tokens (token,user_id,platform,created_at,updated_at) VALUES (N'ExponentPushToken[book-73cba4285c]',N'b2776cae-0521-4621-9067-374c68298341',N'ios',N'2026-04-19T05:31:42.415719',N'2026-04-19T05:31:42.415701');

GO
COMMIT TRANSACTION;
GO

PRINT N'✅ Sri Pooja Homam SQL Server migration complete.';
GO