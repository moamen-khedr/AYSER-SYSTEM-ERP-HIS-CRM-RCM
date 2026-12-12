-- ================================================================================================
-- AYSERDB CORE SCHEMA - CLEAN INITIAL DEPLOYMENT
-- Source: AYSERDB_Final_Merged.sql
-- Authoring format preserved from original source.
-- Target: SQL Server 2022 / Database: AyserDB
-- IMPORTANT: Run only against the newly-created EMPTY AyserDB database.
-- This script does not create/drop the database and does not drop existing tables.
-- ================================================================================================
USE [AyserDB];
GO
ALTER DATABASE [AyserDB] SET COMPATIBILITY_LEVEL = 160;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO
-- 📂 STARTUP MODULE
-- Author:		<Eng.Moamen Khedr>
-- Create date: <18/10/2026>
-- Description:	AYSERDB is the central database for the Ayser INTegrated Business Management System, 
-- designed to support an INTegrated ERP + HIS + CRM platform.
-- The database provides the core data architecture for managing
-- Database Name: AYSERDB
-- System: Ayser
-- Architecture: ERP + HIS + CRM + RCM
-- Database Role: Core / Master Database
-- ================================================================================================
-- 📄 Table: tblCountry, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCountry
(
    CnrID            INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CnrID ASC),
    CnrNameAr        NVARCHAR(100) NOT NULL UNIQUE,
    CnrNameEn        NVARCHAR(100) NOT NULL UNIQUE,
    CnrNatAr         NVARCHAR(100) NULL,
    CnrNatEn         NVARCHAR(100) NULL,
    CnrISOCode2      CHAR(2) NULL UNIQUE,
    CnrISOCode3      CHAR(3) NULL UNIQUE,
    CnrPhoneCode     NVARCHAR(10) NULL,
    CnrFlagImage     VARBINARY(MAX) NULL,
    CnrDis           BIT NOT NULL DEFAULT(0),
    CnrUsrIns        INT NULL,
    CnrTimIns        DATETIME NULL DEFAULT(GETDATE()),
    CnrUsrUpd        INT NULL ,
    CnrTimUpd        DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblCountry_ISO ON dbo.tblCountry(CnrISOCode2, CnrISOCode3);
-- ================================================================================================
-- 📄 Table: tblNationality, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblNationality(
    NatID             INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (NatID ASC),
    NatCodeAr         NVARCHAR(50)      NOT NULL UNIQUE,
    NatCodeEn         NVARCHAR(50)      NOT NULL UNIQUE,
    NatNameAr         NVARCHAR(100)     NOT NULL UNIQUE,
    NatNameEn         NVARCHAR(100)     NOT NULL UNIQUE,
    fkCnrID           INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCountry (CnrID) ON UPDATE CASCADE ON DELETE NO ACTION,
    NatDis            BIT NOT NULL DEFAULT(0),
    NatUsrIns         INT NULL,
    NatTimIns         DATETIME NULL DEFAULT(GETDATE()),
    NatUsrUpd         INT NULL ,
    NatTimUpd         DATETIME NULL DEFAULT(GETDATE()),
    NatisExempt       BIT  NOT NULL DEFAULT(0)
 );
CREATE NONCLUSTERED INDEX IX_tblNationality_ContID ON dbo.tblNationality (fkCnrID);
-- ================================================================================================
-- 📄 Table: tblGovernorate, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblGovernorate
(
    GvnID                 INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (GvnID ASC),
    GvnNameAr             NVARCHAR(100) NOT NULL UNIQUE,
    GvnNameEn             NVARCHAR(100) NULL UNIQUE,
    fkCnrID               INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCountry(CnrID),
    GvnDis                BIT NOT NULL DEFAULT(0),
    GvnUsrIns             INT NULL,
    GvnTimIns             DATETIME NULL DEFAULT(GETDATE()),
    GvnUsrUpd             INT NULL ,
    GvnTimUpd             DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblGovernorate_fkCnrID ON dbo.tblGovernorate(fkCnrID);
CREATE INDEX IX_tblGovernorate_NameAr ON dbo.tblGovernorate(GvnNameAr);
-- ================================================================================================
-- 📄 Table: tblCity, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCity
(
    CtyID          INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CtyID ASC),
    CtyNameAr      NVARCHAR(100) NOT NULL UNIQUE,
    CtyNameEn      NVARCHAR(100) NULL UNIQUE,
    CtyDis         BIT NOT NULL DEFAULT(0),
    CtyUsrIns      INT NULL,
    CtyTimIns      DATETIME NULL DEFAULT(GETDATE()),
    CtyUsrUpd      INT NULL ,
    CtyTimUpd      DATETIME NULL DEFAULT(GETDATE()),
    fkGvnID        INT NOT NULL FOREIGN KEY REFERENCES dbo.tblGovernorate(GvnID)
);
CREATE INDEX IX_tblCity_GvnID ON dbo.tblCity(fkGvnID);
CREATE INDEX IX_tblCity_NameAr ON dbo.tblCity(CtyNameAr);
-- ================================================================================================
-- 📄 Table: tblAccountingPeriod, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAccountingPeriod(
    AcpID                 INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED(AcpID ASC) ,
    fkParentAcpID         INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountingPeriod(AcpID),
    AcpCode               NVARCHAR(50) NOT NULL UNIQUE,
    AcpName               NVARCHAR(100) NOT NULL,
    AcpType               TINYINT NOT NULL CHECK(AcpType IN(1,2,3,4,5)),
    AcpNo                 INT NULL,
    AcpFiscalYear         INT NOT NULL ,
    AcpStartDate          DATE NOT NULL,
    AcpEndDate            DATE NOT NULL,
    AcpIsFiscalYear       BIT NOT NULL DEFAULT(0),
    AcpIsClosed           BIT NOT NULL DEFAULT(0),
    AcpDis                BIT NOT NULL DEFAULT(0),
    AcpUsrIns             INT NULL,
    AcpTimIns             DATETIME NULL DEFAULT(GETDATE()),
    AcpUsrUpd             INT NULL ,
    AcpTimUpd             DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblAccountingPeriod_ENDSTARTDATE CHECK (AcpEndDate>=AcpStartDate),
    CONSTRAINT CK_tblAccountingPeriod_ISFISCALYEAR CHECK((AcpType=1 AND AcpIsFiscalYear=1) OR (AcpType<>1 AND AcpIsFiscalYear=0))
);
CREATE INDEX IX_tblAccountingPeriod_Parent ON dbo.tblAccountingPeriod(fkParentAcpID);
CREATE INDEX IX_tblAccountingPeriod_FiscalYear ON dbo.tblAccountingPeriod(AcpFiscalYear);
CREATE INDEX IX_tblAccountingPeriod_Dates ON dbo.tblAccountingPeriod(AcpStartDate,AcpEndDate);
CREATE INDEX IX_tblAccountingPeriod_Type ON dbo.tblAccountingPeriod(AcpType,AcpIsClosed);
-- ================================================================================================
-- 📄 Table: tblModule, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblModule
(
    modID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (modID ASC),
    modCode NVARCHAR(50) NOT NULL UNIQUE,
    modNameAr NVARCHAR(150) NOT NULL,
    modNameEn NVARCHAR(150) NULL,
    modIsActive BIT NOT NULL DEFAULT(1),
    modDis BIT NOT NULL DEFAULT(0),
    modUsrIns INT NULL,
    modTimIns DATETIME NULL DEFAULT(GETDATE()),
    modUsrUpd INT NULL,
    modTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblModule_IsActive ON dbo.tblModule (modIsActive);
CREATE NONCLUSTERED INDEX IX_tblModule_NameAr ON dbo.tblModule (modNameAr);
CREATE NONCLUSTERED INDEX IX_tblModule_NameEn ON dbo.tblModule (modNameEn);
-- ================================================================================================
-- 📄 Table: tblCompanyType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCompanyType(
	ComTID           INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ComTID ASC),
	ComTCodeAr       NVARCHAR(5) NULL,
	ComTCodeEn       NVARCHAR(5) NULL,
	ComTNameAr       NVARCHAR(30) NULL,
	ComTNameEn       NVARCHAR(30) NULL,
    ComTDis          BIT NOT NULL DEFAULT(0),
    ComTUsrIns       INT NULL,
    ComTTimIns       DATETIME NULL DEFAULT(GETDATE()),
    ComTUsrUpd       INT NULL ,
    ComTTimUpd       DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX IX_CompanyTypeNameAr ON dbo.tblCompanyType(ComTNameEn);
CREATE UNIQUE INDEX IX_CompanyTypeNameEn ON dbo.tblCompanyType(ComTNameEn);
CREATE INDEX IX_CompanyType_Code ON dbo.tblCompanyType(ComTCodeAr, ComTCodeEn);
-- ================================================================================================
-- 📄 Table: tblAccountsTree, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAccountsTree(
    AcctID         INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (AcctID ASC),
    AcctType       NVARCHAR(20)  NOT NULL CHECK (AcctType IN (N'Account', N'Document', N'Costcenter')),     
    AcctCodeAR         NVARCHAR(50)  NULL,
    AcctCodeEN         NVARCHAR(50)  NULL,
    AcctNameAR         NVARCHAR(200) NULL,
    AcctNameEN         NVARCHAR(200) NULL,
    fkAcctParentID       INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),         
    AcctLevelID        INT NULL,         
    AcctIsLeaf         BIT NULL,         
    AcctLevel          INT NULL,
    AcctAccountNature   TINYINT NULL CHECK (AcctAccountNature IN (1, 2) OR AcctAccountNature IS NULL),         
    AcctAccountCate TINYINT NULL CHECK (AcctAccountCate IN (1, 2, 3, 4, 5) OR AcctAccountCate IS NULL),         
    AcctFullCode        NVARCHAR(200) NULL,        
    AcctIsActive       BIT NOT NULL DEFAULT(1),
    AcctIsSystem       BIT NOT NULL DEFAULT(0),
    AcctDis          BIT NOT NULL DEFAULT(0),
    AcctUsrIns       INT NULL,
    AcctTimIns       DATETIME NULL DEFAULT(GETDATE()),
    AcctUsrUpd       INT NULL ,
    AcctTimUpd       DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAccountsTree_ParentID ON dbo.tblAccountsTree(fkAcctParentID);
CREATE INDEX IX_tblAccountsTree_FullCode ON dbo.tblAccountsTree(AcctFullCode);
CREATE INDEX IX_tblAccountsTree_AccountCate ON dbo.tblAccountsTree(AcctAccountCate);
CREATE INDEX IX_tblAccountsTree_TreeType ON dbo.tblAccountsTree(AcctType);
-- ================================================================================================
-- 📄 TABLE: tblCustomerTypes, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCustomerTypes(
    CusTID          INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (CusTID ASC),
    CusTName        NVARCHAR(100) NOT NULL,
    CusTDescription NVARCHAR(255) NULL,
    CusTIsActive    BIT NOT NULL DEFAULT 1,
    CusTDis         BIT NOT NULL DEFAULT(0),
    CusTUsrIns      INT NULL,
    CusTTimIns      DATETIME NULL DEFAULT(GETDATE()),
    CusTUsrUpd      INT NULL ,
    CusTTimUpd      DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX IX_tblCustomerTypes_Name ON dbo.tblCustomerTypes(CusTName);
-- ================================================================================================
-- 📄 TABLE: tblPaymentMethods, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPaymentMethods(
    pmthID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (pmthID ASC),
    pmthName NVARCHAR(100) NOT NULL,
    pmthDescription NVARCHAR(255) NULL,
    pmthIsActive BIT NOT NULL DEFAULT 1,
    pmthDis BIT NOT NULL DEFAULT(0),
    pmthUsrIns INT NULL,
    pmthTimIns DATETIME NULL DEFAULT(GETDATE()),
    pmthUsrUpd INT NULL,
    pmthTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX IX_tblPaymentMethods_Name ON dbo.tblPaymentMethods(pmthName);
-- ================================================================================================
-- 📄 Table: tblCurrency, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCurrency 
(
    CurrID      INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (currID ASC),
    CurrCode    NVARCHAR(10) NOT NULL UNIQUE,
    CurrNameAr  NVARCHAR(100) NOT NULL,
    CurrNameEn  NVARCHAR(100) NOT NULL,
    CurrSign    NVARCHAR(10)  NULL,
    CurrDecimalPlaces   TINYINT NOT NULL DEFAULT(2) CHECK (CurrDecimalPlaces BETWEEN 0 AND 6),        
    CurrBuyRate         DECIMAL(18,6) NOT NULL DEFAULT(1) ,
    CurrSellRate        DECIMAL(18,6) NOT NULL DEFAULT(1) ,
    CurrIsDefault       BIT NOT NULL DEFAULT(0),
    CurrIsActive        BIT NOT NULL DEFAULT(1),
    CurrDis BIT NOT NULL DEFAULT(0),
    CurrUsrIns INT NULL,
    CurrTimIns DATETIME NULL DEFAULT(GETDATE()),
    CurrUsrUpd INT NULL,
    CurrTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblCurrency_RATE CHECK ((CurrBuyRate  >= 0) AND (CurrSellRate >= 0)) 
);
CREATE INDEX IX_tblCurrency_Code ON dbo.tblCurrency (CurrCode);
CREATE INDEX IX_tblCurrency_IsActive ON dbo.tblCurrency (CurrIsActive);
-- ================================================================================================
-- 📄 Table: tblCompany, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCompany(
	ComID         INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ComID ASC),
	ComCodeAr     NVARCHAR(5) NULL,
	ComCodeEn     NVARCHAR(5) NULL,
	ComNameAr     NVARCHAR(30) NULL,
	ComNameEn     NVARCHAR(30) NULL,
	ComPhone      NVARCHAR(16) NULL,
	ComMobile     NVARCHAR(16) NULL,
	ComFax        NVARCHAR(16) NULL,
	ComManager    NVARCHAR(150) NULL,
	Comstreet     NVARCHAR(150) NULL,
	Comhouse      NVARCHAR(50) NULL,
	ComhomeNo     NVARCHAR(5) NULL,
    ComAddNo      NVARCHAR(5) NULL,
	ComAddress    NVARCHAR(max) NULL,
	ComPostOffice NVARCHAR(50) NULL,
	ComPostCode   NVARCHAR(50) NULL,
	ComNotes      NVARCHAR(max) NULL,
    ComDis        BIT NOT NULL DEFAULT(0),
    ComUsrIns     INT NULL,
    ComTimIns     DATETIME NULL DEFAULT(GETDATE()),
    ComUsrUpd     INT NULL ,
    ComTimUpd     DATETIME NULL DEFAULT(GETDATE()),
    fkCtyID       INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCity(CtyID),
	fkGvnID       INT NOT NULL FOREIGN KEY REFERENCES dbo.tblGovernorate(GvnID),
	fkComTID      INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompanyType(ComTID),
	fkAcctID      INT NOT NULL FOREIGN KEY REFERENCES tblAccountsTree(AcctID)
);
CREATE INDEX IX_tblCompany_fkCmpTypeId ON dbo.tblCompany(fkComTID);
CREATE INDEX IX_tblCompany_fkAccId ON dbo.tblCompany(fkAcctID);
CREATE INDEX IX_tblCompany_fkCtyId ON dbo.tblCompany(fkCtyID);
CREATE INDEX IX_tblCompany_fkGovernId ON dbo.tblCompany(fkGvnID);
-- ================================================================================================
-- 📄 Table: tblBudget, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBudget
(
    BudID         INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (BudID ASC),
    fkComID       INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    fkAcpID       INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountingPeriod(AcpID),
    BudCode       NVARCHAR(50) NOT NULL UNIQUE,
    BudName       NVARCHAR(200) NOT NULL,
    BudDate       DATE NULL,
    BudIsApproved BIT NOT NULL DEFAULT(0),
    BudIsClosed   BIT NOT NULL DEFAULT(0),
    BudDis        BIT NOT NULL DEFAULT(0),
    BudUsrIns     INT NULL,
    BudTimIns     DATETIME NULL DEFAULT(GETDATE()),
    BudUsrUpd     INT NULL ,
    BudTimUpd     DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblBudget_CompanyID ON dbo.tblBudget(fkComID);
CREATE INDEX IX_tblBudget_YearID ON dbo.tblBudget(fkAcpID);
CREATE INDEX IX_tblBudget_CompanyYear ON dbo.tblBudget(fkComID, fkAcpID);
CREATE INDEX IX_tblBudget_IsClosed ON dbo.tblBudget(BudIsClosed);
-- ================================================================================================
-- 📄 Table: tblStores, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblStores
(
    StrId               INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (StrID ASC),
    StrCode             NVARCHAR(50)  NOT NULL,      
    StrNameAr           NVARCHAR(200) NOT NULL,     
    StrNameEn           NVARCHAR(200) NULL,          
    StrType             NVARCHAR(50)  NULL,          
    StrAddress          NVARCHAR(300) NULL,
    StrPhone            NVARCHAR(50)  NULL,
    StrManager          NVARCHAR(100) NULL,
    StrIsMain           BIT NOT NULL DEFAULT 0,      
    StrIsPOS            BIT NOT NULL DEFAULT 0,      
    StrIsClinic         BIT NOT NULL DEFAULT 0,      
    StrIsPharmacy       BIT NOT NULL DEFAULT 0,      
    StrIsActive         BIT NOT NULL DEFAULT 1,
    StrDis              BIT NOT NULL DEFAULT(0),
    StrUsrIns           INT NULL,
    StrTimIns           DATETIME NULL DEFAULT(GETDATE()),
    StrUsrUpd           INT NULL ,
    StrTimUpd           DATETIME NULL DEFAULT(GETDATE()),
    StrISDeleted        BIT NOT NULL DEFAULT 0,
    fkAcctID            INT NOT NULL FOREIGN KEY REFERENCES tblAccountsTree(AcctID),
    fkCtyID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCity(CtyID),
	fkGvnID             INT NOT NULL FOREIGN KEY REFERENCES tblGovernorate(GvnID),
	fkComID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    fkstrParentStoreId  INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId)
);
CREATE INDEX IX_tblStores_NameAr ON dbo.tblStores(StrNameAr);
CREATE UNIQUE INDEX UX_tblStores_StoreCode ON dbo.tblStores(StrCode) WHERE StrISDeleted = 0;
CREATE UNIQUE INDEX UX_tblStores_StoreName ON dbo.tblStores(StrNameAr) WHERE StrISDeleted = 0;
-- ================================================================================================
-- 📄 TABLE: tblStoreImg, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblStoreImg(
	imgId smallint IDENTITY(1,1) NOT FOR REPLICATION NOT NULL PRIMARY KEY CLUSTERED (imgId ASC),
    fkstrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),
	imgBrn varbinary(max) NULL
);
-- ================================================================================================
-- 📄 TABLE: tblCustomers, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCustomers(
    CusID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (CusID ASC),
    CusNo INT NOT NULL UNIQUE,
    CustName NVARCHAR(150) NOT NULL,
    CustPhone NVARCHAR(20) NULL,
    CusAddress NVARCHAR(200) NULL,
    CusEmail NVARCHAR(100) NULL,
    CusTaxNo NVARCHAR(50) NULL,
    CusStatus INT NULL DEFAULT(0),
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    fkCnrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCountry(CnrID),
    fkCtyID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCity(CtyID),
    fkCurrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    fkstrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),
    fkCusTID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCustomerTypes(CusTID),
    fkpmthID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPaymentMethods(pmthID),
    CusDis BIT NOT NULL DEFAULT(0),
    CusUsrIns INT NULL,
    CusTimIns DATETIME NULL DEFAULT(GETDATE()),
    CusUsrUpd INT NULL,
    CusTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblCustomers_Name ON dbo.tblCustomers(CustName);
CREATE INDEX IX_tblCustomers_Phone ON dbo.tblCustomers(CustPhone);
CREATE INDEX IX_tblCustomers_AccNo ON dbo.tblCustomers(fkAcctID);
CREATE INDEX IX_tblCustomers_Email ON dbo.tblCustomers(CusEmail);
CREATE INDEX IX_tblCustomers_TaxNo ON dbo.tblCustomers(CusTaxNo);
CREATE INDEX IX_tblCustomers_Status ON dbo.tblCustomers(CusStatus);
-- ================================================================================================
-- 📄 Table: tblLicense, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblLicense
(
    LcsID       INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (LcsID ASC),
    LcsKey      NVARCHAR(500) NOT NULL,
    LcsType     NVARCHAR(50)  NOT NULL,
    LcsProductName     NVARCHAR(100) NOT NULL,
    LcsVersion         NVARCHAR(50)  NULL,
    fkComID     INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    fkStrId       INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),
    LcsIssueDate       DATETIME NULL,
    LcsStartDate       DATETIME NOT NULL,
    LcsExpiryDate      DATETIME NOT NULL,
    LcsIsActive        BIT NOT NULL DEFAULT (1),
    LcsMaxUsers        INT NULL,
    LcsMaxBranches     INT NULL,
    LcsTrialDays       INT NULL,
    LcsActivatedDate   DATETIME NULL,
    LcsCreatedDate     DATETIME NOT NULL DEFAULT (GETDATE()),
	LcsAys nvarchar(50) NULL,
	LcsAys1 nvarchar(50) NULL,
	LcsAys2 nvarchar(50) NULL,
	LcsDBVersion nvarchar(50) NULL,
	Lcsmsg nvarchar(max) NULL,
	LcscallCenter nvarchar(max) NULL,
	LcsstopFirebaseOnly nvarchar(max) NULL,
	lastUpdateDate nvarchar(max) NULL,
    LcsDis             BIT NOT NULL DEFAULT(0),
    LcsUsrIns          INT NULL,
    LcsTimIns          DATETIME NULL DEFAULT(GETDATE()),
    LcsUsrUpd          INT NULL ,
    LcsTimUpd          DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 Table: tblBusinessActivity, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBusinessActivity
(
    actID       INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (actID ASC),
    actCode     NVARCHAR(50) NOT NULL UNIQUE,
    actNameAr   NVARCHAR(150) NOT NULL UNIQUE,
    actNameEn   NVARCHAR(150) NULL,
    actCategory NVARCHAR(50) NULL,
    actIsActive BIT NOT NULL DEFAULT(1),
    actDis      BIT NOT NULL DEFAULT(0),
    actUsrIns   INT NULL,
    actTimIns   DATETIME NULL DEFAULT(GETDATE()),
    actUsrUpd   INT NULL ,
    actTimUpd   DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblBusinessActivity_IsActive ON dbo.tblBusinessActivity (actIsActive);
CREATE NONCLUSTERED INDEX IX_tblBusinessActivity_Category ON dbo.tblBusinessActivity (actCategory);
CREATE NONCLUSTERED INDEX IX_tblBusinessActivity_Dis ON dbo.tblBusinessActivity (actDis);
-- ================================================================================================
-- 📄 Table: tblStoreActivity, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblStoreActivity
(
    staID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (staID ASC),
    fkStrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkActID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblBusinessActivity(actID),
    staIsPrimary BIT NOT NULL DEFAULT(0),
    staIsActive BIT NOT NULL DEFAULT(1),
    staDis                   BIT NOT NULL DEFAULT(0),
    staUsrIns                INT NULL,
    staTimIns                DATETIME NULL DEFAULT(GETDATE()),
    staUsrUpd                INT NULL ,
    staTimUpd                DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT UQ_tblStoreActivity UNIQUE(fkStrID,fkActID)
);
CREATE NONCLUSTERED INDEX IX_tblStoreActivity_StoreID ON dbo.tblStoreActivity (fkStrID); 
CREATE NONCLUSTERED INDEX IX_tblStoreActivity_ActivityID ON dbo.tblStoreActivity (fkActID);
CREATE NONCLUSTERED INDEX IX_tblStoreActivity_IsActive ON dbo.tblStoreActivity (staIsActive);
CREATE NONCLUSTERED INDEX IX_tblStoreActivity_IsPrimary ON dbo.tblStoreActivity (staIsPrimary);
CREATE NONCLUSTERED INDEX IX_tblStoreActivity_Dis ON dbo.tblStoreActivity (staDis);
-- ================================================================================================
-- 📄 TABLE: tblMeasureUnits, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblMeasureUnits(
    MunID          INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (MunID ASC),
    MunName        NVARCHAR(100) NOT NULL,
    MunDescription NVARCHAR(255) NULL,
    MunDis         BIT NOT NULL DEFAULT(0),
    MunUsrIns      INT NULL,
    MunTimIns      DATETIME NULL DEFAULT(GETDATE()),
    MunUsrUpd      INT NULL ,
    MunTimUpd      DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX IX_tblMeasureUnits_Name ON dbo.tblMeasureUnits(MunName);
-- ================================================================================================
-- 📄 TABLE: tblBarcodeTemplates, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBarcodeTemplates(
    BctID        INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (BctID ASC),
    BctName      NVARCHAR(MAX) NOT NULL,
    BctTemplate  VARBINARY(MAX) NOT NULL,
    BctIsDefault BIT NOT NULL,
    BctDis       BIT NOT NULL DEFAULT(0),
    BctUsrIns    INT NULL,
    BctTimIns    DATETIME NULL DEFAULT(GETDATE()),
    BctUsrUpd    INT NULL ,
    BctTimUpd    DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_BarcodeTemplates_IsDefault ON dbo.tblBarcodeTemplates (BctIsDefault);
-- ================================================================================================
-- 📄 TABLE: tblPriceSystemType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPriceSystemType(
    PSTID           INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (PSTID ASC),
    PSTName         NVARCHAR(200) NOT NULL,
    PSTDescription  NVARCHAR(255) NULL,
    PSTIsActive     BIT NOT NULL DEFAULT 1,
    PSTypeDis       BIT NOT NULL DEFAULT(0),
    PSTUsrIns       INT NULL,
    PSTTimIns       DATETIME NULL DEFAULT(GETDATE()),
    PSTUsrUpd       INT NULL ,
    PSTTimUpd       DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX IX_tblPriceSystemType_Name ON dbo.tblPriceSystemType(PSTName);
CREATE INDEX IX_tblPriceSystemType_IsActive ON dbo.tblPriceSystemType(PSTIsActive);
-- ================================================================================================
-- 📄 TABLE: tblExchangeType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblExchangeType(
    ExTID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ExTID ASC),
    ExTCodeAr NVARCHAR(50) NULL,
    ExTCodeEn NVARCHAR(50) NULL,
    ExTNameAr NVARCHAR(50) NULL,
    ExTNameEn NVARCHAR(50) NULL,
    ExTDis    BIT NOT NULL DEFAULT(0),
    ExTUsrIns INT NULL,
    ExTTimIns DATETIME NULL DEFAULT(GETDATE()),
    ExTUsrUpd INT NULL ,
    ExTTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblExchangeType_CodeAr ON dbo.tblExchangeType (ExTCodeAr);
CREATE NONCLUSTERED INDEX IX_tblExchangeType_CodeEn ON dbo.tblExchangeType (ExTCodeEn);
CREATE NONCLUSTERED INDEX IX_tblExchangeType_NameAr ON dbo.tblExchangeType (ExTNameAr);
CREATE NONCLUSTERED INDEX IX_tblExchangeType_NameEn ON dbo.tblExchangeType (ExTNameEn);
CREATE NONCLUSTERED INDEX IX_tblExchangeType_Dis ON dbo.tblExchangeType (ExTDis);
-- ================================================================================================
-- 📄 Table: tblDefaultAccountMap, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDefaultAccountMap(
    MapID    INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (MapID ASC),
    fkAcctID   INT        NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),    
    fkStrID INT   NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),    
    MapStatus   INT    NOT NULL DEFAULT(0),    
    MapDis BIT NOT NULL DEFAULT(0),
    MapUsrIns INT NULL,
    MapTimIns DATETIME NULL DEFAULT(GETDATE()),
    MapUsrUpd INT NULL,
    MapTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX UX_tblDefaultAccountMap_Branch_Tree ON dbo.tblDefaultAccountMap(fkStrID,fkAcctID);
CREATE INDEX IX_tblDefaultAccountMap_Branch ON dbo.tblDefaultAccountMap(fkStrID);
-- ================================================================================================
-- 📄 Table: tblAccountActs, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAccountActs(
    ActID   INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ActID ASC),
    fkAcctID  INT           NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),     
    ActName NVARCHAR(50)  NOT NULL,
    ActDis BIT NOT NULL DEFAULT(0),
    ActUsrIns INT NULL,
    ActTimIns DATETIME NULL DEFAULT(GETDATE()),
    ActUsrUpd INT NULL,
    ActTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX UX_tblAccountActs_Tree_ActName ON dbo.tblAccountActs(fkAcctID,ActName);
CREATE INDEX IX_tblAccountActs_fkAcctID ON dbo.tblAccountActs(fkAcctID);
-- ================================================================================================
-- 📄 Table: tblBankMasterList, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

 CREATE TABLE dbo.tblBankMasterList(
    bmlID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (bmlID ASC),
    bmlNameAr NVARCHAR(200) NOT NULL,
    bmlNameEn NVARCHAR(200) NULL,
    fkCnrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCountry(CnrID),   
    fkCtyID INT NULL FOREIGN KEY REFERENCES dbo.tblCity(CtyID),               
    bmlSwiftCode NVARCHAR(50) NULL,
    bmlIsActive BIT NOT NULL DEFAULT(1),
    bmlDis BIT NOT NULL DEFAULT(0),
    bmlUsrIns INT NULL,
    bmlTimIns DATETIME NULL DEFAULT(GETDATE()),
    bmlUsrUpd INT NULL,
    bmlTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblBankMasterList_fkCnrID ON dbo.tblBankMasterList(fkCnrID);
CREATE INDEX IX_tblBankMasterList_fkCtyID ON dbo.tblBankMasterList(fkCtyID);
CREATE INDEX IX_tblBankMasterList_BankNameAr ON dbo.tblBankMasterList(bmlNameAr);
-- ================================================================================================
-- 📄 Table: tblBankFile, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBankFile(
    bnfID        INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (bnfID ASC),
    bnfNameAr    NVARCHAR(200) NOT NULL,
    bnfNameEn    NVARCHAR(200) NULL,
    bnfAccountNumber NVARCHAR(50)  NULL,
    bnfIBAN          NVARCHAR(50)  NULL,
    bnfBranchNameAr  NVARCHAR(200) NULL,
    bnfBranchNameEn  NVARCHAR(200) NULL,
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),     
    fkCurrID    INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),    
    bnfCelling   DECIMAL(18,2) NULL,
    fkCnrID INT NULL FOREIGN KEY REFERENCES dbo.tblCountry(CnrID),
    fkCtyID    INT NULL FOREIGN KEY REFERENCES dbo.tblCity(CtyID),
    fkGvnID    INT NULL FOREIGN KEY REFERENCES dbo.tblGovernorate(GvnID),
    bnfTel       NVARCHAR(16)  NULL,
    bnfMobile    NVARCHAR(16)  NULL,
    bnfNotes     NVARCHAR(MAX) NULL,
    bnfInitialBalance DECIMAL(18,2) NOT NULL DEFAULT(0),
    fkbmlID INT NULL FOREIGN KEY REFERENCES dbo.tblBankMasterList(bmlID),    
    bnfIsActive      BIT NOT NULL DEFAULT(1),
    bnfDis BIT NOT NULL DEFAULT(0),
    bnfUsrIns INT NULL,
    bnfTimIns DATETIME NULL DEFAULT(GETDATE()),
    bnfUsrUpd INT NULL,
    bnfTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblBankFile_BankNameAr ON dbo.tblBankFile(bnfBranchNameAr);
CREATE INDEX IX_tblBankFile_BankNameEn ON dbo.tblBankFile(bnfBranchNameEn);
CREATE INDEX IX_tblBankFile_AccountNumber ON dbo.tblBankFile(bnfAccountNumber);
CREATE INDEX IX_tblBankFile_IBAN ON dbo.tblBankFile(bnfIBAN);
CREATE INDEX IX_tblBankFile_CurrID ON dbo.tblBankFile(fkCurrID);
CREATE INDEX IX_tblBankFile_AccountfkAcctID ON dbo.tblBankFile(fkAcctID);
CREATE INDEX IX_tblBankFile_GovernorateID ON dbo.tblBankFile(fkGvnID);
CREATE INDEX IX_tblBankFile_fkCtyID ON dbo.tblBankFile(fkCtyID);
-- ================================================================================================
-- 📄 Table: tblBoxType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBoxType (
    btyID     INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (btyID ASC),
    btyNameAr NVARCHAR(100) NOT NULL UNIQUE,
    btyNameEn NVARCHAR(100) NULL,
    btyIsActive      BIT NOT NULL DEFAULT 1,
    btyDis BIT NOT NULL DEFAULT(0),
    btyUsrIns INT NULL,
    btyTimIns DATETIME NULL DEFAULT(GETDATE()),
    btyUsrUpd INT NULL,
    btyTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblBoxType_IsActive ON dbo.tblBoxType (btyIsActive);
-- ================================================================================================
-- 📄 Table: tblAccountBox, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAccountBox (
    BoxID         INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (BoxID ASC),
    BoxNameAr     NVARCHAR(200) NOT NULL,
    BoxNameEn     NVARCHAR(200) NULL,
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),      
    fkbtyID     INT NULL FOREIGN KEY REFERENCES dbo.tblBoxType(btyID),         
    fkCurrID   INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),         
    BoxCelling    DECIMAL(18,2) NULL CHECK (BoxCelling IS NULL OR BoxCelling >= 0),
    BoxCurrentBalance DECIMAL(18,2) NOT NULL,
    fkStrID       INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),          
    BoxIsActive      BIT NOT NULL DEFAULT 1,
    BoxDis BIT NOT NULL DEFAULT(0),
    BoxUsrIns INT NULL,
    BoxTimIns DATETIME NULL DEFAULT(GETDATE()),
    BoxUsrUpd INT NULL,
    BoxTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAccountBox_StoreID ON dbo.tblAccountBox (fkStrID);
CREATE INDEX IX_tblAccountBox_AccountfkAcctID ON dbo.tblAccountBox (fkAcctID);
CREATE INDEX IX_tblAccountBox_BoxTypeID ON dbo.tblAccountBox (fkbtyID);
-- ================================================================================================
-- 📄 Table: tblTreasuryType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblTreasuryType (
    ttyID     INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ttyID ASC),
    ttyNameAr NVARCHAR(100) NOT NULL UNIQUE,
    ttyNameEn NVARCHAR(100) NULL,
    ttyIsActive           BIT NOT NULL DEFAULT 1,
    ttyDis BIT NOT NULL DEFAULT(0),
    ttyUsrIns INT NULL,
    ttyTimIns DATETIME NULL DEFAULT(GETDATE()),
    ttyUsrUpd INT NULL,
    ttyTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblTreasuryType_IsActive ON dbo.tblTreasuryType (ttyIsActive);
-- ================================================================================================
-- 📄 Table: tblTreasury, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblTreasury (
    TrsID      INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (TrsID ASC),
    TrsNameAr  NVARCHAR(200) NOT NULL,
    TrsNameEn  NVARCHAR(200) NULL,
    fkttyID  INT NULL FOREIGN KEY REFERENCES dbo.tblTreasuryType(ttyID),        
    fkAcctID   INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),     
    fkCurrID INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),        
    fkStrID         INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),      
    TrsIsActive        BIT NOT NULL DEFAULT 1,
    TrsDis BIT NOT NULL DEFAULT(0),
    TrsUsrIns INT NULL,
    TrsTimIns DATETIME NULL DEFAULT(GETDATE()),
    TrsUsrUpd INT NULL,
    TrsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblTreasury_StoreID ON dbo.tblTreasury (fkStrID);
CREATE INDEX IX_tblTreasury_AccountfkAcctID ON dbo.tblTreasury (fkAcctID);
CREATE INDEX IX_tblTreasury_TreasuryTypeID ON dbo.tblTreasury (fkttyID);
-- ================================================================================================
-- 📄 Table: tblAccountCostcenter, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAccountCostcenter(
    accID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (accID ASC),
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),         
    fkccatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),       
    accPercentage DECIMAL(5,2) NULL,      
    accIsDefault BIT NULL,                 
    accDis BIT NOT NULL DEFAULT(0),
    accUsrIns INT NULL,
    accTimIns DATETIME NULL DEFAULT(GETDATE()),
    accUsrUpd INT NULL,
    accTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAccountCostcenter_AccountTreeID ON dbo.tblAccountCostcenter (fkAcctID);
CREATE NONCLUSTERED INDEX IX_tblAccountCostcenter_CostcenterAccountID ON dbo.tblAccountCostcenter (fkccatID);
CREATE NONCLUSTERED INDEX IX_tblAccountCostcenter_IsDefault ON dbo.tblAccountCostcenter (accIsDefault);
CREATE NONCLUSTERED INDEX IX_tblAccountCostcenter_Account_Costcenter ON dbo.tblAccountCostcenter (fkAcctID, accIsDefault);
CREATE NONCLUSTERED INDEX IX_tblAccountCostcenter_Account_Default ON dbo.tblAccountCostcenter (fkccatID, accIsDefault);
CREATE NONCLUSTERED INDEX IX_tblAccountCostcenter_Costcenter_Default ON dbo.tblAccountCostcenter (fkccatID, accIsDefault);
-- ================================================================================================
-- 📄 Table: tblDOCType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDOCType(
    DOCTID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (DOCTID ASC),
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),                 
    DOCTCodeAr NVARCHAR(50) NULL,
    DOCTCodeEn NVARCHAR(50) NULL,
    DOCTNameAr NVARCHAR(100) NULL,
    DOCTNameEn NVARCHAR(100) NULL,
    DOCTDis BIT NOT NULL DEFAULT(0),
    DOCTUsrIns INT NULL,
    DOCTTimIns DATETIME NULL DEFAULT(GETDATE()),
    DOCTUsrUpd INT NULL,
    DOCTTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblDOCType_fkAcctID ON dbo.tblDOCType (fkAcctID);
CREATE NONCLUSTERED INDEX IX_tblDOCType_CodeAr ON dbo.tblDOCType (DOCTCodeAr);
CREATE NONCLUSTERED INDEX IX_tblDOCType_CodeEn ON dbo.tblDOCType (DOCTCodeEn);
CREATE NONCLUSTERED INDEX IX_tblDOCType_NameAr ON dbo.tblDOCType (DOCTNameAr);
CREATE NONCLUSTERED INDEX IX_tblDOCType_NameEn ON dbo.tblDOCType (DOCTNameEn);
CREATE NONCLUSTERED INDEX IX_tblDOCType_Dis ON dbo.tblDOCType (DOCTDis);
-- ================================================================================================
-- 📄 Table: tblDoc, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDoc(
    DocID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (DocID ASC),
    fkDOCTID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDOCType(DOCTID),             
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),                
    DocCodeAr NVARCHAR(50) NULL,
    DocCodeEn NVARCHAR(50) NULL,
    DocNameAr NVARCHAR(200) NULL,
    DocNameEn NVARCHAR(200) NULL,
    DocDate DATETIME NULL,
    DocAmount DECIMAL(18,2) NULL,
    DocNotes NVARCHAR(MAX) NULL,
    DocDis BIT NOT NULL DEFAULT(0),
    DocUsrIns INT NULL,
    DocTimIns DATETIME NULL DEFAULT(GETDATE()),
    DocUsrUpd INT NULL,
    DocTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblDoc_DOCTID ON dbo.tblDoc (fkDOCTID);
CREATE NONCLUSTERED INDEX IX_tblDoc_fkAcctID ON dbo.tblDoc (fkAcctID);
CREATE NONCLUSTERED INDEX IX_tblDoc_DocCodeAr ON dbo.tblDoc (DocCodeAr);
CREATE NONCLUSTERED INDEX IX_tblDoc_DocCodeEn ON dbo.tblDoc (DocCodeEn);
CREATE NONCLUSTERED INDEX IX_tblDoc_DocNameAr ON dbo.tblDoc (DocNameAr);
CREATE NONCLUSTERED INDEX IX_tblDoc_DocNameEn ON dbo.tblDoc (DocNameEn);
CREATE NONCLUSTERED INDEX IX_tblDoc_DocDate ON dbo.tblDoc (DocDate);
CREATE NONCLUSTERED INDEX IX_tblDoc_DOCType_Date ON dbo.tblDoc (fkDOCTID, DocDate);
CREATE NONCLUSTERED INDEX IX_tblDoc_Tree_Date ON dbo.tblDoc (fkAcctID, DocDate);
-- ================================================================================================
-- 📄 Table: tblDocTypeAccount, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDocTypeAccount(
    DTAID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (DTAID ASC),
    fkDOCTID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDOCType(DOCTID),              
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),                
    DTAIsDefault BIT NULL,                  
    DTADis BIT NOT NULL DEFAULT(0),
    DTAUsrIns INT NULL,
    DTATimIns DATETIME NULL DEFAULT(GETDATE()),
    DTAUsrUpd INT NULL,
    DTATimUpd DATETIME NULL DEFAULT(GETDATE()),
    DocTypeRole NVARCHAR(50) NULL
);
CREATE INDEX IX_tblDocTypeAccount_Role ON dbo.tblDocTypeAccount(fkDOCTID, DocTypeRole);
-- ================================================================================================
-- 📄 Table: tblCostcenterCategory, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCostcenterCategory(
    cccID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (cccID ASC),
    cccType NVARCHAR(20) NOT NULL,   
    cccCodeAr NVARCHAR(50) NULL,
    cccCodeEn NVARCHAR(50) NULL,
    cccNameAr NVARCHAR(50) NULL,
    cccNameEn NVARCHAR(50) NULL,
    cccDis BIT NOT NULL DEFAULT(0),
    cccUsrIns INT NULL,
    cccTimIns DATETIME NULL DEFAULT(GETDATE()),
    cccUsrUpd INT NULL,
    cccTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblCostcenterCategory_CategoryType ON dbo.tblCostcenterCategory (cccType);
CREATE NONCLUSTERED INDEX IX_tblCostcenterCategory_CategoryCodeAr ON dbo.tblCostcenterCategory (cccCodeAr);
CREATE NONCLUSTERED INDEX IX_tblCostcenterCategory_CategoryCodeEn ON dbo.tblCostcenterCategory (cccCodeEn);
CREATE NONCLUSTERED INDEX IX_tblCostcenterCategory_CategoryNameAr ON dbo.tblCostcenterCategory (cccNameAr);
CREATE NONCLUSTERED INDEX IX_tblCostcenterCategory_CategoryNameEn ON dbo.tblCostcenterCategory (cccNameEn);
CREATE NONCLUSTERED INDEX IX_tblCostcenterCategory_Dis ON dbo.tblCostcenterCategory (cccDis);
CREATE NONCLUSTERED INDEX IX_tblCostcenterCategory_Type_NameAr ON dbo.tblCostcenterCategory (cccType, cccNameAr);
-- ================================================================================================
-- 📄 Table: tblCostcenter, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCostcenter(
    ccnID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ccnID ASC),
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),             
    fkcccID INT NULL FOREIGN KEY REFERENCES dbo.tblCostcenterCategory(cccID),               
    ccnNo NVARCHAR(50) NULL,
    ccnNameAr NVARCHAR(100) NULL,
    ccnNameEn NVARCHAR(100) NULL,
    ccnDetails NVARCHAR(MAX) NULL,
    ccnDis BIT NOT NULL DEFAULT(0),
    ccnUsrIns INT NULL,
    ccnTimIns DATETIME NULL DEFAULT(GETDATE()),
    ccnUsrUpd INT NULL,
    ccnTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblCostcenter_fkAcctID ON dbo.tblCostcenter (fkAcctID);
CREATE NONCLUSTERED INDEX IX_tblCostcenter_CategoryID ON dbo.tblCostcenter (fkcccID);
CREATE NONCLUSTERED INDEX IX_tblCostcenter_CostcenterNo ON dbo.tblCostcenter (ccnNo);
CREATE NONCLUSTERED INDEX IX_tblCostcenter_NameAr ON dbo.tblCostcenter (ccnNameAr);
CREATE NONCLUSTERED INDEX IX_tblCostcenter_NameEn ON dbo.tblCostcenter (ccnNameEn);
CREATE NONCLUSTERED INDEX IX_tblCostcenter_Dis ON dbo.tblCostcenter (ccnDis);
CREATE NONCLUSTERED INDEX IX_tblCostcenter_Tree_Category ON dbo.tblCostcenter (fkAcctID, fkcccID);
CREATE NONCLUSTERED INDEX IX_tblCostcenter_Tree_NameAr ON dbo.tblCostcenter (fkAcctID, ccnNameAr);
-- ================================================================================================
-- 📄 Table: tblJournalEntryMain, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblJournalEntryMain(
    EntID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (EntID ASC),
    EntNo NVARCHAR(50) NOT NULL,
    EntDate DATETIME NOT NULL,
    EntDesc NVARCHAR(200) NULL,
    fkDocID INT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    fkCurrID INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    EntTotalDebit DECIMAL(18,2) NULL,
    EntTotalCredit DECIMAL(18,2) NULL,
    EntStatus INT NULL DEFAULT(0),                      
    EntNotes NVARCHAR(MAX) NULL,
    EntDis BIT NOT NULL DEFAULT(0),
    EntUsrIns INT NULL,
    EntTimIns DATETIME NULL DEFAULT(GETDATE()),
    EntUsrUpd INT NULL,
    EntTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblJournalEntryMain_EntryNo ON tblJournalEntryMain(EntNo);
CREATE INDEX IX_tblJournalEntryMain_EntryDate ON tblJournalEntryMain(EntDate);
CREATE INDEX IX_tblJournalEntryMain_DocID ON tblJournalEntryMain(fkDocID);
-- ================================================================================================
-- 📄 Table: tblJournalEntrySub , Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblJournalEntrySub(
    JesID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (JesID ASC),
    fkEntID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),
    fkccnID INT NULL FOREIGN KEY REFERENCES dbo.tblCostcenter(ccnID),                    
    fkCurrID INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    JesDebit DECIMAL(18,2) NULL,
    JesCredit DECIMAL(18,2) NULL,
    JesNotes NVARCHAR(500) NULL,
    JesAmountForeign DECIMAL(18,2) NULL,
    JesDis BIT NOT NULL DEFAULT(0),
    JesUsrIns INT NULL,
    JesTimIns DATETIME NULL DEFAULT(GETDATE()),
    JesUsrUpd INT NULL,
    JesTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblJournalEntrySub_EntryID ON tblJournalEntrySub(fkEntID);
CREATE INDEX IX_tblJournalEntrySub_AccountfkAcctID ON tblJournalEntrySub(fkAcctID);
CREATE INDEX IX_tblJournalEntrySub_CenterID ON tblJournalEntrySub(fkccnID);
-- ================================================================================================
-- 📄 Table: tblDebtorType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDebtorType(
    dbttID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (dbttID ASC),
    dbttNameAr NVARCHAR(100) NOT NULL,
    dbttNameEn NVARCHAR(100) NULL,
    dbttDis BIT NOT NULL DEFAULT(0),
    dbttUsrIns INT NULL,
    dbttTimIns DATETIME NULL DEFAULT(GETDATE()),
    dbttUsrUpd INT NULL,
    dbttTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblDebtorType_NameAr ON tblDebtorType(dbttNameAr);
CREATE INDEX IX_tblDebtorType_NameEn ON tblDebtorType(dbttNameEn);
-- ================================================================================================
-- 📄 Table: tblDebtor, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDebtor(
    dbtID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (dbtID ASC),
    dbtNameAr NVARCHAR(200) NOT NULL,
    dbtNameEn NVARCHAR(200) NULL,
    fkdbttID INT NULL FOREIGN KEY REFERENCES dbo.tblDebtorType(dbttID),              
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),          
    fkbnfID INT NULL FOREIGN KEY REFERENCES dbo.tblBankFile(bnfID),                     
    dbtBalance DECIMAL(18,2) NULL,
    fkDOCTID INT NULL FOREIGN KEY REFERENCES dbo.tblDOCType(DOCTID),             
    dbtDis BIT NOT NULL DEFAULT(0),
    dbtUsrIns INT NULL,
    dbtRuleTimIns DATETIME NULL DEFAULT(GETDATE()),
    dbtUsrUpd INT NULL,
    dbtTimUpd DATETIME NULL DEFAULT(GETDATE()) 
);
CREATE INDEX IX_tblDebtor_NameAr ON tblDebtor(dbtNameAr);
CREATE INDEX IX_tblDebtor_NameEn ON tblDebtor(dbtNameEn);
CREATE INDEX IX_tblDebtor_TypeID ON tblDebtor(fkdbttID);
CREATE INDEX IX_tblDebtor_AccountfkAcctID ON tblDebtor(fkAcctID);
-- ================================================================================================
-- 📄 Table: tblDebtorLedger, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDebtorLedger(
    dblID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (dblID ASC),
    fkdbtID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDebtor(dbtID),
    fkEntID INT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),
    fkJesID INT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntrySub(JesID),
    fkDocID INT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    dblTransDate DATETIME NOT NULL,
    dblDebit DECIMAL(18,2) NULL,
    dblCredit DECIMAL(18,2) NULL,
    dblBalanceAfter DECIMAL(18,2) NULL,
    dblDis BIT NOT NULL DEFAULT(0),
    dblUsrIns INT NULL,
    dblTimIns DATETIME NULL DEFAULT(GETDATE()),
    dblUsrUpd INT NULL,
    dblTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblDebtorLedger_DebtorID ON tblDebtorLedger(fkdbtID);
CREATE INDEX IX_tblDebtorLedger_EntryID ON tblDebtorLedger(fkEntID);
CREATE INDEX IX_tblDebtorLedger_DocID ON tblDebtorLedger(fkDocID);
CREATE INDEX IX_tblDebtorLedger_TransDate ON tblDebtorLedger(dblTransDate);
-- ================================================================================================
-- 📄 Table: tblDebtorBalance, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDebtorBalance(
    dbblID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (dbblID ASC),
    fkdbtID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDebtor(dbtID),
    dbblOpeningBalance DECIMAL(18,2) NULL,
    dbblCurrentBalance DECIMAL(18,2) NULL,
    dbblBalanceDate DATETIME NOT NULL,
    dbblDis BIT NOT NULL DEFAULT(0),
    dbblUsrIns INT NULL,
    dbblTimIns DATETIME NULL DEFAULT(GETDATE()),
    dbblUsrUpd INT NULL,
    dbblTimUpd DATETIME NULL DEFAULT(GETDATE()) 
);
CREATE INDEX IX_tblDebtorBalance_DebtorID ON tblDebtorBalance(fkdbtID);
-- ================================================================================================
-- 📄 Table: tblCreditorType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCreditorType(
    CrTyID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CrTyID ASC),
    CrTyNameAr NVARCHAR(200) NOT NULL,
    CrTyNameEn NVARCHAR(200) NULL,
    CrTyDescription NVARCHAR(500) NULL,
    CrTyDis BIT NOT NULL DEFAULT(0),
    CrTyUsrIns INT NULL,
    CrTyTimIns DATETIME NULL DEFAULT(GETDATE()),
    CrTyUsrUpd INT NULL,
    CrTyTimUpd DATETIME NULL DEFAULT(GETDATE())
    );
CREATE INDEX IX_tblCreditorType_TypeNameAr ON tblCreditorType(CrTyNameAr);
-- ================================================================================================
-- 📄 Table: tblCreditor, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCreditor(
    CredID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CredID ASC),
    fkCrTyID INT NULL,
    CredNameAr NVARCHAR(200) NOT NULL,
    CredNameEn NVARCHAR(200) NULL,
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    fkbnfID INT NULL FOREIGN KEY REFERENCES dbo.tblBankFile(bnfID),
    CredBalance DECIMAL(18,2) NULL DEFAULT(0),
    fkDOCTID INT NULL FOREIGN KEY REFERENCES dbo.tblDOCType(DOCTID),
    CredAccountNatural NVARCHAR(50) NULL CHECK (CredAccountNatural IN ('Creditor','Debtor','Both','None')),
    CredTextBox NVARCHAR(200) NULL,
    CredDis BIT NOT NULL DEFAULT(0),
    CredUsrIns INT NULL,
    CredTimIns DATETIME NULL DEFAULT(GETDATE()),
    CredUsrUpd INT NULL,
    CredTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblCreditor_NameAr ON tblCreditor(CredNameAr);
CREATE INDEX IX_tblCreditor_NameEn ON tblCreditor(CredNameEn);
CREATE INDEX IX_tblCreditor_AccountfkAcctID ON tblCreditor(fkAcctID);
CREATE INDEX IX_tblCreditor_DOCTID ON tblCreditor(fkDOCTID);
-- ================================================================================================
-- 📄 Table: tblCreditorBalance, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCreditorBalance(
    cdblID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (cdblID ASC),
    fkCredID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCreditor(CredID),
    cdblOpeningBalance DECIMAL(18,2) NULL DEFAULT(0),
    cdblCurrentBalance DECIMAL(18,2) NULL DEFAULT(0),
    cdblDate DATETIME NOT NULL DEFAULT(GETDATE()),
    cdblDis BIT NOT NULL DEFAULT(0),
    cdblUsrIns INT NULL,
    cdblTimIns DATETIME NULL DEFAULT(GETDATE()),
    cdblUsrUpd INT NULL,
    cdblTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblCreditorBalance_CreditorID ON tblCreditorBalance(fkCredID);
-- ================================================================================================
-- 📄 Table: tblCreditorLedger, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCreditorLedger(
    cdlID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (cdlID ASC),
    fkCredID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCreditor(CredID),
    fkEntID INT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),
    fkDocID INT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    fkJesID INT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntrySub(JesID),
    cdlTransDate DATETIME NOT NULL,
    cdlDebit DECIMAL(18,2) NULL,
    cdlCredit DECIMAL(18,2) NULL,
    cdlBalanceAfter DECIMAL(18,2) NULL,
    cdlDis BIT NOT NULL DEFAULT(0),
    cdlUsrIns INT NULL,
    cdlTimIns DATETIME NULL DEFAULT(GETDATE()),
    cdlUsrUpd INT NULL,
    cdlTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblCreditorLedger_CreditorID ON tblCreditorLedger(fkCredID);
CREATE INDEX IX_tblCreditorLedger_EntryID ON tblCreditorLedger(fkEntID);
CREATE INDEX IX_tblCreditorLedger_DocID ON tblCreditorLedger(fkDocID);
-- ================================================================================================
-- 📄 TABLE: tblRepresentative, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRepresentative(
    RepID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (RepID ASC),
    RepNo INT NOT NULL,
    RepName NVARCHAR(100) NOT NULL,
    RepPhone NVARCHAR(20) NULL,
    RepAddress NVARCHAR(200) NULL,
    RepEmail NVARCHAR(100) NULL,
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    fkCurrID INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    fkstrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),
    RepStatus INT NULL DEFAULT(0) CHECK (RepStatus IN (0,1)),
    RepDis BIT NOT NULL DEFAULT(0),
    RepUsrIns INT NULL,
    RepTimIns DATETIME NULL DEFAULT(GETDATE()),
    RepUsrUpd INT NULL,
    RepTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX IX_tblRepresentative_RepNo ON dbo.tblRepresentative(RepNo);
CREATE INDEX IX_tblRepresentative_Name ON dbo.tblRepresentative(RepName);
CREATE NONCLUSTERED INDEX IX_tblRepresentative_AccountTree ON dbo.tblRepresentative (fkAcctID);
CREATE NONCLUSTERED INDEX IX_tblRepresentative_Branch ON dbo.tblRepresentative (fkstrID);
CREATE NONCLUSTERED INDEX IX_tblRepresentative_Status ON dbo.tblRepresentative (RepStatus);
-- ================================================================================================
-- 📄 TABLE: tblRestaurantTableType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRestaurantTableType
(
    rttID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rttID ASC),
    rttCode NVARCHAR(50) NOT NULL UNIQUE,
    rttNameAr NVARCHAR(100) NOT NULL,
    rttNameEn NVARCHAR(100) NULL,
    rttMinSeats INT NOT NULL DEFAULT(1) ,
    rttMaxSeats INT NOT NULL DEFAULT(2) ,
    rttIsActive BIT NOT NULL DEFAULT(1),
    rttDis BIT NOT NULL DEFAULT(0),
    rttUsrIns INT NULL,
    rttTimIns DATETIME NULL DEFAULT(GETDATE()),
    rttUsrUpd INT NULL,
    rttTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblRestaurantTableType_SEATS CHECK(rttMinSeats>0 AND rttMaxSeats>=rttMinSeats)
);
-- ================================================================================================
-- 📄 TABLE: tblRestaurantTable, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRestaurantTable
(
    rstID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rstID ASC),
    fkstrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),
    fkrttID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblRestaurantTableType(rttID),
    rstCode NVARCHAR(50) NOT NULL UNIQUE,
    rstName NVARCHAR(100) NULL,
    rstSeats INT NOT NULL,
    rstStatus TINYINT NOT NULL DEFAULT(0),
    rstIsActive BIT NOT NULL DEFAULT(1),
    rstDis BIT NOT NULL DEFAULT(0),
    rstUsrIns INT NULL,
    rstTimIns DATETIME NULL DEFAULT(GETDATE()),
    rstUsrUpd INT NULL,
    rstTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblTablereserve, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblTablereserve(
	rstBkid int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rstBkid ASC),
	fkrstID int NOT NULL FOREIGN KEY REFERENCES dbo.tblRestaurantTable(rstID),
	rstBkdate datetime NULL,
	rstBkclientname nvarchar(100) NULL,
	rstBkclientmobile nvarchar(50) NULL,
	rstBknotes nvarchar(max) NULL,
    rstBkDis BIT NOT NULL DEFAULT(0),
    rstBkUsrIns INT NULL,
    rstBkTimIns DATETIME NULL DEFAULT(GETDATE()),
    rstBkUsrUpd INT NULL,
    rstBkTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: TablesWithFeilds, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.TablesWithFeilds(
	FldID int IDENTITY(1,1) NOT NULL  PRIMARY KEY CLUSTERED (FldID ASC),
	Fldcolumnname nvarchar(150) NULL,
	Flddatatype nvarchar(150) NULL,
	Fldcharactermaximumlength nvarchar(150) NULL,
	Fldtablename nvarchar(150) NULL,
	Fldordinalposition nvarchar(150) NULL,
	Fldisnullable BIT NOT NULL DEFAULT(0),
    FldDis BIT NOT NULL DEFAULT(0),
    FldUsrIns INT NULL,
    FldTimIns DATETIME NULL DEFAULT(GETDATE()),
    FldUsrUpd INT NULL,
    FldTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: TablesWithminusFeilds, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.TablesWithminusFeilds(
	tabFldID int IDENTITY(1,1) NOT NULL  PRIMARY KEY CLUSTERED (tabFldID ASC),
	tabFldcolumnname nvarchar(150) NULL,
	tabFlddatatype nvarchar(150) NULL,
	tabFldcharactermaximumlength nvarchar(150) NULL,
	tabFldtablename nvarchar(150) NULL,
	tabFldordinalposition nvarchar(150) NULL,
	tabFldisnullable BIT NOT NULL DEFAULT(0),
    tabFldDis BIT NOT NULL DEFAULT(0),
    tabFldUsrIns INT NULL,
    tabFldTimIns DATETIME NULL DEFAULT(GETDATE()),
    tabFldUsrUpd INT NULL,
    tabFldTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblDeliveryCompany, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDeliveryCompany(
    dlcmID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (dlcmID ASC),
    dlcmName NVARCHAR(150) NOT NULL,
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    fkstrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),
    dlcmPhone NVARCHAR(20) NULL,
    dlcmEmail NVARCHAR(100) NULL,
    dlcmAddress NVARCHAR(200) NULL,
    dlcmContractType NVARCHAR(50) NULL,
    dlcmContractValue DECIMAL(18,2) NULL,
    dlcmCommissionRate DECIMAL(9,4) NULL,
    dlcmFixedFee DECIMAL(18,4) NULL,
    dlcmIsExternal BIT NOT NULL DEFAULT(1),
    dlcmIsActive BIT NOT NULL DEFAULT(1),
    dlcmStatus BIT NOT NULL DEFAULT(0),
    dlcmNotes NVARCHAR(255) NULL,
    dlcmDis BIT NOT NULL DEFAULT(0),
    dlcmUsrIns INT NULL,
    dlcmTimIns DATETIME NULL DEFAULT(GETDATE()),
    dlcmUsrUpd INT NULL,
    dlcmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX IX_tblDeliveryCompany_Name ON dbo.tblDeliveryCompany(dlcmName);
-- ================================================================================================
-- 📄 TABLE: tblDeliveryCompanyAccounts, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDeliveryCompanyAccounts(
    dcacID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (dcacID ASC),
    fkdlcmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDeliveryCompany(dlcmID),
    dcacOpeningBalance DECIMAL(18,2) NOT NULL DEFAULT 0,
    dcacCurrentBalance DECIMAL(18,2) NOT NULL DEFAULT 0,
    dcacNotes NVARCHAR(255) NULL,
    dcacDis BIT NOT NULL DEFAULT(0),
    dcacUsrIns INT NULL,
    dcacTimIns DATETIME NULL DEFAULT(GETDATE()),
    dcacUsrUpd INT NULL,
    dcacTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblDeliveryCompanyAccounts_CompanyID ON dbo.tblDeliveryCompanyAccounts(fkdlcmID);
-- ================================================================================================
-- 📄 Table: tblJob, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblJob(
    jobID           INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (jobID ASC),
    jobNameAr       NVARCHAR(200) NOT NULL UNIQUE,
    jobNameEn       NVARCHAR(200) NULL,
    jobGrade        NVARCHAR(50) NULL,
    jobIsClinical   BIT NOT NULL DEFAULT(0),
    jobDis          BIT NOT NULL DEFAULT(0),
    jobUsrIns       INT NULL,
    jobTimIns       DATETIME NULL DEFAULT(GETDATE()),
    jobUsrUpd       INT NULL,
    jobTimUpd       DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblJob_NameEn ON dbo.tblJob(jobNameEn);
-- ================================================================================================
-- 📄 Table: tblGrade, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblGrade(
    grdID        INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (grdID ASC),
    grdCode      NVARCHAR(50) NOT NULL UNIQUE,
    grdNameAr    NVARCHAR(150) NOT NULL,
    grdNameEn    NVARCHAR(150) NULL,
    grdMinSalary DECIMAL(18,2) NULL,
    grdMaxSalary DECIMAL(18,2) NULL ,
    grdIsActive  BIT NOT NULL DEFAULT(1),
    grdDis       BIT NOT NULL DEFAULT(0),
    grdUsrIns    INT NULL,
    grdTimIns    DATETIME NULL DEFAULT(GETDATE()),
    grdUsrUpd    INT NULL,
    grdTimUpd    DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblGrade_SALARY CHECK(grdMinSalary IS NULL OR grdMaxSalary IS NULL OR grdMaxSalary>=grdMinSalary)
);
CREATE NONCLUSTERED INDEX IX_tblGrade_IsActive ON dbo.tblGrade (grdIsActive);
CREATE NONCLUSTERED INDEX IX_tblGrade_NameAr ON dbo.tblGrade (grdNameAr);
CREATE NONCLUSTERED INDEX IX_tblGrade_NameEn ON dbo.tblGrade (grdNameEn);
CREATE NONCLUSTERED INDEX IX_tblGrade_SalaryRange ON dbo.tblGrade (grdMinSalary, grdMaxSalary);
CREATE NONCLUSTERED INDEX IX_tblGrade_Dis ON dbo.tblGrade (grdDis);
-- ================================================================================================
-- 📄 Table: tblDepartment, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDepartment(
    dptID                INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (dptID ASC),
    dptCode              NVARCHAR(50) NULL UNIQUE,
    dptNameAr            NVARCHAR(200) NOT NULL,
    dptNameEn            NVARCHAR(200) NULL,
    fkParentID           INT NULL FOREIGN KEY REFERENCES dbo.tblDepartment(dptID),
    dptManager           NVARCHAR(50) NULL,
    fkComID              INT NULL  FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    dptCreatedAt        DATETIME2(0) NOT NULL CONSTRAINT DF_tblHISDepartment_CreatedAt DEFAULT (SYSDATETIME()),
    dptUpdatedAt        DATETIME2(0) NULL,
    dptIsDefault         BIT NOT NULL DEFAULT(0),
    dptIsActive          BIT NOT NULL DEFAULT(1),
    dptType             NVARCHAR(30) NOT NULL CHECK( dptType IN ('OPD','IPD','ER','ICU','NICU','CCU','OR','LAB','RAD','PHARMACY','DENTAL','DERMATOLOGY','DAYCARE','OTHER')),
    dptDis               BIT NOT NULL DEFAULT(0),
    dptUsrIns            INT NULL,
    dptTimIns            DATETIME NULL DEFAULT(GETDATE()),
    dptUsrUpd            INT NULL,
    dptTimUpd            DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblDepartment_NameAr ON dbo.tblDepartment(dptNameAr);
-- ================================================================================================
-- 📄 Table: tblPosition, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPosition(
    posID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (posID ASC),
    posCode NVARCHAR(50) NOT NULL UNIQUE,
    posNameAr NVARCHAR(200) NOT NULL,
    posNameEn NVARCHAR(200) NULL,
    fkJobID INT NULL FOREIGN KEY REFERENCES dbo.tblJob(JobID),
    fkgrdID INT NULL FOREIGN KEY REFERENCES dbo.tblGrade(grdID),
    fkdptID INT NULL FOREIGN KEY REFERENCES dbo.tblDepartment(dptID),
    fkStrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkParentID INT NULL FOREIGN KEY REFERENCES dbo.tblPosition(posID),
    posIsDefault BIT NOT NULL DEFAULT(0),
    posIsActive BIT NOT NULL DEFAULT(1),
    posDis BIT NOT NULL DEFAULT(0),
    posUsrIns INT NULL,
    posTimIns DATETIME NULL DEFAULT(GETDATE()),
    posUsrUpd INT NULL,
    posTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblPosition_Department ON dbo.tblPosition(fkdptID);
-- ================================================================================================
-- 📄 Table: tblEmployee, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployee(
    empID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (empID ASC),
    empNo INT NOT NULL UNIQUE,
    empCode NVARCHAR(20) NULL,
    empNameAr NVARCHAR(200) NOT NULL,
    empNameEn NVARCHAR(200) NULL,
    fkNatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblNationality(NatID),
    empPassport NVARCHAR(30) NULL,
    empGender NVARCHAR(1) NULL,
    empBirthDate DATE NULL,
    empReligion NVARCHAR(20) NULL,
    empTitle NVARCHAR(50) NULL,
    fkJobID INT NULL FOREIGN KEY REFERENCES dbo.tblJob(JobID),
    fkposID INT NULL FOREIGN KEY REFERENCES dbo.tblPosition(posID),
    fkdptID INT NULL FOREIGN KEY REFERENCES dbo.tblDepartment(dptID),
    fkStrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),
    fkSuperiorID INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    empHireDate DATE NULL,
    empType INT NULL,
    empStatus BIT NOT NULL DEFAULT(0),
    empEnablePayroll BIT NOT NULL DEFAULT(1),
    empEmail NVARCHAR(200) NULL,
    empMobile NVARCHAR(50) NULL,
    empOfficeTel NVARCHAR(30) NULL,
    empAddress NVARCHAR(300) NULL,
    fkCtyID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCity(CtyID),
    empPhoto NVARCHAR(300) NULL,
    empFingerprintCode NVARCHAR(20) NULL,
    empFingerprintCodeDigit BIGINT NULL,
    empDevicePassword NVARCHAR(128) NULL,
    empDevicePrivilege INT NULL,
    empCardNo NVARCHAR(50) NULL,
    empAccessGroupCode NVARCHAR(20) NULL,
    empAccessTimeZoneCode NVARCHAR(30) NULL,
    empVerifyMode INT NULL,
    empLastLogin DATETIME2(7) NULL,
    empLoginIP NVARCHAR(50) NULL,
    empDis BIT NOT NULL DEFAULT(0),
    empUsrIns INT NULL,
    empTimIns DATETIME NULL DEFAULT(GETDATE()),
    empUsrUpd INT NULL,
    empTimUpd DATETIME NULL DEFAULT(GETDATE()),
    fkempManagerID INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID) 
);
CREATE INDEX IX_tblEmployee_NameAr ON dbo.tblEmployee(empNameAr);
CREATE INDEX IX_tblEmployee_Department ON dbo.tblEmployee(fkdptID);
CREATE INDEX IX_tblEmployee_Store ON dbo.tblEmployee(fkStrID);
CREATE INDEX IX_tblEmployee_Status ON dbo.tblEmployee(empStatus);
CREATE UNIQUE INDEX UX_tblEmployee_FingerprintCode ON dbo.tblEmployee(empFingerprintCode) WHERE empFingerprintCode IS NOT NULL;
-- ================================================================================================
-- 📄 TABLE: tblDeliveryDriver, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
CREATE TABLE dbo.tblDeliveryDriver(
    DrvID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (DrvID ASC),
    DrvType TINYINT NOT NULL DEFAULT(1),
    DrvIsEmployee BIT NOT NULL DEFAULT(1),
    fkempID INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(EmpID),
    fkStrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    DrvCode NVARCHAR(50) NOT NULL UNIQUE,
    DrvNameAr  NVARCHAR(50) NULL,
    DrvNameEn  NVARCHAR(50) NULL,
    DrvMobile  NVARCHAR(20) NULL,
    DrvVehicleNo NVARCHAR(20) NULL,
    DrvVehicleType NVARCHAR(50) NULL,
    DrvIsActive BIT NOT NULL DEFAULT(1),
    DrvDis BIT NOT NULL DEFAULT(0),
    DrvUsrIns INT NULL,
    DrvTimIns DATETIME NULL DEFAULT(GETDATE()),
    DrvUsrUpd INT NULL,
    DrvTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblDeliveryDriver_EmployeeID ON dbo.tblDeliveryDriver (fkempID);
CREATE NONCLUSTERED INDEX IX_tblDeliveryDriver_Type ON dbo.tblDeliveryDriver (DrvType);
CREATE NONCLUSTERED INDEX IX_tblDeliveryDriver_NameAr ON dbo.tblDeliveryDriver (DrvNameAr);
CREATE NONCLUSTERED INDEX IX_tblDeliveryDriver_NameEn ON dbo.tblDeliveryDriver (DrvNameEn);
CREATE NONCLUSTERED INDEX IX_tblDeliveryDriver_Mobile ON dbo.tblDeliveryDriver (DrvMobile);
CREATE NONCLUSTERED INDEX IX_tblDeliveryDriver_VehicleNo ON dbo.tblDeliveryDriver (DrvVehicleNo);
CREATE NONCLUSTERED INDEX IX_tblDeliveryDriver_IsActive ON dbo.tblDeliveryDriver (DrvIsActive);
-- ================================================================================================
-- 📄 TABLE: tblDeliveryZone, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDeliveryZone
(
    dlzID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (dlzID ASC),
    fkStrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    dlzCode NVARCHAR(50) NOT NULL UNIQUE,
    dlzNameAr NVARCHAR(150) NOT NULL,
    dlzNameEn NVARCHAR(150) NULL,
    dlzFee DECIMAL(18,4) NOT NULL DEFAULT(0),
    dlzEstimatedMinutes INT NULL,
    dlzMinimumOrder DECIMAL(18,4) NULL,
    dlzIsActive BIT NOT NULL DEFAULT(1),
    dlzDis BIT NOT NULL DEFAULT(0),
    dlzUsrIns INT NULL,
    dlzTimIns DATETIME NULL DEFAULT(GETDATE()),
    dlzUsrUpd INT NULL,
    dlzTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblDelivery, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDelivery(
    DelvID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (DelvID ASC),
    DelvType NVARCHAR(50) NOT NULL,
    fkempID INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(EmpID),
    DelvAppName NVARCHAR(100) NULL,
    fkdlcmID INT NULL FOREIGN KEY REFERENCES dbo.tblDeliveryCompany(dlcmID),
    DelvContractType NVARCHAR(50) NULL,
    DelvContractValue DECIMAL(18,2) NULL,
    DelvPhone NVARCHAR(20) NULL,
    DelvNotes NVARCHAR(255) NULL,
    DelvStatus BIT NOT NULL DEFAULT(0) CHECK (DelvStatus IN (0,1)),
    DelvDis BIT NOT NULL DEFAULT(0),
    DelvUsrIns INT NULL,
    DelvTimIns DATETIME NULL DEFAULT(GETDATE()),
    DelvUsrUpd INT NULL,
    DelvTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblDelivery_Type ON dbo.tblDelivery(DelvType);
CREATE INDEX IX_tblDelivery_CompanyID ON dbo.tblDelivery(fkdlcmID);
-- ================================================================================================
-- 📄 TABLE: tblPOSTerminal, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPOSTerminal
(
    poTID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (poTID ASC),
    poTCode NVARCHAR(50) NOT NULL UNIQUE,
    poTName NVARCHAR(100) NOT NULL,
    fkStrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkAcctID INT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(acctID),
    poTIsActive BIT NOT NULL DEFAULT(1),
    poTDis BIT NOT NULL DEFAULT(0),
    poTUsrIns INT NULL,
    poTTimIns DATETIME NULL DEFAULT(GETDATE()),
    poTUsrUpd INT NULL,
    poTTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 Table: tblShift, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblShift(
    shfID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (shfID ASC),
    fkEmpID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkpoTID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPOSTerminal(poTID),
    shfOpenDate DATETIME NOT NULL DEFAULT(GETDATE()),
    shfCloseDate DATETIME NULL,
    shfOpeningCash DECIMAL(18,4) NOT NULL DEFAULT(0),
    shfExpectedCash DECIMAL(18,4) NULL,
    shfActualCash DECIMAL(18,4) NULL,
    shfDifference DECIMAL(18,4) NULL,
    shfStatus TINYINT NOT NULL DEFAULT(0),
    fkStrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    shfDate DATE NOT NULL,
    shfTimeStart DATETIME NOT NULL,
    shfTimeEnd DATETIME NOT NULL ,
    shfGraceMinutes INT NOT NULL DEFAULT(15),
    shfBreakMinutes INT NOT NULL DEFAULT(0),
    shfIsOvertimeAllowed BIT NOT NULL DEFAULT(0),
    shfApproved BIT NOT NULL DEFAULT(0),
    shfSourceCode NVARCHAR(50) NULL,
    shfDis BIT NOT NULL DEFAULT(0),
    shfUsrIns INT NULL,
    shfTimIns DATETIME NULL DEFAULT(GETDATE()),
    shfUsrUpd INT NULL,
    shfTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblShift_ENDSHIFT CHECK(shfTimeEnd>=shfTimeStart) 
);
CREATE INDEX IX_tblShift_EmployeeDate ON dbo.tblShift(fkEmpID,shfDate);
CREATE INDEX IX_tblShift_StoreDate ON dbo.tblShift(fkStrID,shfDate);
-- ================================================================================================
-- 📄 TABLE: tblSalesBillMain, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalesBillMain(
    BllID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED(BllID ASC),
    BllNo NVARCHAR(50) NOT NULL UNIQUE,
    BllDate DATETIME NOT NULL,
    fkDocID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    fkCusID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkStrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),       
    fkRepID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblRepresentative(RepID),
    fkCurrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    fkEntID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),
    fkshfID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblShift(ShfID),
    fkrstID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblRestaurantTable(rstID),
    fkpoTID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPOSTerminal(poTID),
    fkdbtID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDebtor(dbtID),
    fkDrvID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDeliveryDriver(DrvID),
    BllType INT NOT NULL CHECK (BllType IN (1,2)),
    BllInvoiceDate DATETIME NOT NULL,
    BllTotalAmount DECIMAL(18,2) NULL,
    BllVatAmount DECIMAL(18,2) NOT NULL DEFAULT(0),
    BllDiscountAmount DECIMAL(18,6) NOT NULL DEFAULT(0),
    BllNetAmount AS (BllTotalAmount+BllVatAmount-BllDiscountAmount),
    BllTotalDebit DECIMAL(18,2) NULL,
    BllTotalCredit DECIMAL(18,2) NULL,
    BllNotes NVARCHAR(MAX) NULL,
    BllDeliveryFee DECIMAL(18,4) NOT NULL DEFAULT(0),
    BllStatus INT NULL DEFAULT(0) CHECK (BllStatus IN (0,1,2)),
    BllDis BIT NOT NULL DEFAULT(0),
    BllUsrIns INT NULL,
    BllTimIns DATETIME NULL DEFAULT(GETDATE()),
    BllUsrUpd INT NULL,
    BllTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX IX_tblSalesBillMain_BillNo ON dbo.tblSalesBillMain(BllNo);
CREATE INDEX IX_tblSalesBillMain_Date ON dbo.tblSalesBillMain(BllDate);
CREATE INDEX IX_tblSalesBillMain_CustomerID ON dbo.tblSalesBillMain(fkCusID);
CREATE INDEX IX_tblSalesBillMain_RepID ON dbo.tblSalesBillMain(fkRepID);
CREATE INDEX IX_tblSalesBillMain_Status ON dbo.tblSalesBillMain(BllStatus);
-- ================================================================================================
-- 📂 Settings MODULE
-- Author:		<Eng.Moamen Khedr>
-- Create date: <18/10/2026>
-- Description:	AYSERDB is the central database for the Ayser INTegrated Business Management System, 
-- designed to support an INTegrated ERP + HIS + CRM platform.
-- The database provides the core data architecture for managing
-- Database Name: AYSERDB
-- System: Ayser
-- Architecture: ERP + HIS + CRM + RCM
-- Database Role: Core / Master Database
-- ================================================================================================
-- 📄 Table: tblSystemSettings, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSystemSettings(
    SstID                 INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (SstID ASC),
    SstKey                NVARCHAR(100) NOT NULL UNIQUE,
    SstValue              NVARCHAR(500) NULL,
    SstDescription        NVARCHAR(500) NULL,
    SstDis                BIT NOT NULL DEFAULT(0),
    SstUsrIns             INT NULL,
    SstTimIns             DATETIME NULL DEFAULT(GETDATE()),
    SstUsrUpd             INT NULL ,
    SstTimUpd             DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblSystemSettings_Key ON tblSystemSettings(SstKey);
-- ================================================================================================
-- 📄 Table: tblServerInfo, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblServerInfo(
	SrvrInfID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (SrvrInfID ASC),
	SrvrInfMac1 nvarchar(max) NULL,
	SrvrInfprocessor nvarchar(max) NULL,
	SrvrInfMotherBoard nvarchar(max) NULL,
	SrvrInfSerialNO nvarchar(max) NULL,
	SrvrInfapproved int NULL,
	fkComID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),    
    fkStrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    SrvrInfTriger nvarchar(max) NULL,
    SrvrDis BIT NOT NULL DEFAULT(0),
    SrvrUsrIns INT NULL,
    SrvrTimIns DATETIME NULL DEFAULT(GETDATE()),
    SrvrUsrUpd INT NULL ,
    SrvrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 Table: tblSystemSettingDefinition, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSystemSettingDefinition
(
    ssdID                   INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ssdID ASC),
    ssdSstKey               NVARCHAR(100) NOT NULL UNIQUE,
    ssdDataType             NVARCHAR(30) NOT NULL CHECK ( ssdDataType IN ('STRING','INT','DECIMAL','BIT','DATE','DATETIME','JSON')),
    ssdDefaultValue         NVARCHAR(500) NULL,
    fkmodID                 INT NULL FOREIGN KEY REFERENCES dbo.tblModule(modID),
    ssdAllowSystemValue     BIT NOT NULL DEFAULT(1),
    ssdAllowCompanyValue    BIT NOT NULL DEFAULT(0),
    ssdAllowBranchValue     BIT NOT NULL DEFAULT(0),
    ssdAllowStoreValue      BIT NOT NULL DEFAULT(0),
    ssdAllowUserValue       BIT NOT NULL DEFAULT(0),
    ssdIsRequired           BIT NOT NULL DEFAULT(0),
    ssdIsSecret             BIT NOT NULL DEFAULT(0),
    ssdIsEditable           BIT NOT NULL DEFAULT(1),
    ssdIsActive             BIT NOT NULL DEFAULT(1),
    ssdDescriptionAr        NVARCHAR(500) NULL,
    ssdDescriptionEn        NVARCHAR(500) NULL,
    ssdDis                  BIT NOT NULL DEFAULT(0),
    ssdUsrIns               INT NULL,
    ssdTimIns               DATETIME NULL DEFAULT(GETDATE()),
    ssdUsrUpd               INT NULL ,
    ssdTimUpd               DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblSystemSstDefinition_ModuleID ON dbo.tblSystemSettingDefinition(fkmodID);
CREATE INDEX IX_tblSystemSstDefinition_IsActive ON dbo.tblSystemSettingDefinition(ssdIsActive);
-- ================================================================================================
-- 📄 Table: tblSystemSettingValue, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSystemSettingValue
(
    ssvID                   BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ssvID ASC),
    fkSstID                INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSystemSettingDefinition(ssdID),
    ssvScopeType            TINYINT NOT NULL CHECK (ssvScopeType IN (1,2,3,4,5)),
    ssvScopeID              INT NULL,
    ssvValue                NVARCHAR(MAX) NULL,
    ssvDis                  BIT NOT NULL DEFAULT(0),
    ssvUsrIns               INT NULL,
    ssvTimIns               DATETIME NULL DEFAULT(GETDATE()),
    ssvUsrUpd               INT NULL ,
    ssvTimUpd               DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX UX_tblSystemSettingValue_Scope ON dbo.tblSystemSettingValue(fkSstID,ssvScopeType,ssvScopeID);
CREATE INDEX IX_tblSystemSettingValue_SstID ON dbo.tblSystemSettingValue(fkSstID);
CREATE INDEX IX_tblSystemSettingValue_Scope ON dbo.tblSystemSettingValue(ssvScopeType, ssvScopeID);
-- ================================================================================================
-- 📄 Table: tblSystemControl, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSystemControl
(
    sycID                    INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (sycID ASC),
    sycSystemActive          BIT NOT NULL DEFAULT(1),
    sycMaINTenanceMode       BIT NOT NULL DEFAULT(0),
    sycAllowNewUsers         BIT NOT NULL DEFAULT(1),
    sycAllowNewCompanies     BIT NOT NULL DEFAULT(1),
    sycAllowDataExport       BIT NOT NULL DEFAULT(1),
    sycAllowConfiguration    BIT NOT NULL DEFAULT(1),
    sycAllowRemoteSupport    BIT NOT NULL DEFAULT(0),
    sycSystemMessageAr       NVARCHAR(1000) NULL,
    sycSystemMessageEn       NVARCHAR(1000) NULL,
    sycDis                   BIT NOT NULL DEFAULT(0),
    sycUsrIns                INT NULL,
    sycTimIns                DATETIME NULL DEFAULT(GETDATE()),
    sycUsrUpd                INT NULL ,
    sycTimUpd                DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblSystemControl_SystemActive ON dbo.tblSystemControl (sycSystemActive);
CREATE NONCLUSTERED INDEX IX_tblSystemControl_MaINTenanceMode ON dbo.tblSystemControl (sycMaINTenanceMode);
CREATE NONCLUSTERED INDEX IX_tblSystemControl_AllowNewUsers ON dbo.tblSystemControl (sycAllowNewUsers);
CREATE NONCLUSTERED INDEX IX_tblSystemControl_AllowNewCompanies ON dbo.tblSystemControl (sycAllowNewCompanies);
-- ================================================================================================
-- 📄 Table: tblContorlSettings, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContorlSettings(
	ctrlsetid int NOT NULL PRIMARY KEY CLUSTERED (ctrlsetid ASC),
	ctrlsetlastdate nvarchar(max) NULL,
	ctrlsetsysend nvarchar(max) NULL,
	ctrlsetsmsend nvarchar(max) NULL,
	ctrlsetissmsopen nvarchar(max) NULL,
	ctrlsetsmsnum nvarchar(max) NULL,
	ctrlsetissales nvarchar(max) NULL,
	ctrlsetispurch nvarchar(max) NULL,
	ctrlsetisstores nvarchar(max) NULL,
	ctrlsetisacc nvarchar(max) NULL,
	ctrlsetissand nvarchar(max) NULL,
	ctrlsetissales1 nvarchar(max) NULL,
	ctrlsetissales2 nvarchar(max) NULL,
	ctrlsetissales3 nvarchar(max) NULL,
	ctrlsetissalesrest nvarchar(max) NULL,
	ctrlsetissalesrestvip nvarchar(max) NULL,
	ctrlsetissalestfseel nvarchar(max) NULL,
	ctrlsetusedsms nvarchar(max) NULL,
	ctrlsetclientsms nvarchar(max) NULL,
	ctrlsetsmsnum2 nvarchar(max) NULL,
	ctrlsetusedsms2 nvarchar(max) NULL,
	ctrlsetismanfc nvarchar(max) NULL,
	ctrlsetisclientreq nvarchar(max) NULL,
	ctrlsetisallowquan nvarchar(max) NULL,
	ctrlsetchksysdate nvarchar(max) NULL,
	ctrlsetchkItemQuan nvarchar(max) NULL
);
-- ================================================================================================
-- 📄 Table: tblPostingSettings, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPostingSettings(
    PstID                    INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (PstID ASC),
    PstModuleName            NVARCHAR(100) NOT NULL,     -- Bank / Cash / Debtor / Doc / Inventory
    PstIsAutoPosting         BIT NOT NULL DEFAULT(0),
    PstIsAutoLedger          BIT NOT NULL DEFAULT(1),
    PstIsCostCenterRequired  BIT NOT NULL DEFAULT(0),
    PstDis                   BIT NOT NULL DEFAULT(0),
    PstUsrIns                INT NULL,
    PstTimIns                DATETIME NULL DEFAULT(GETDATE()),
    PstUsrUpd                INT NULL ,
    PstTimUpd                DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblPostingSettings_Module ON tblPostingSettings(PstModuleName);
-- ================================================================================================
-- 📄 Table: tblNumberingSettings, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblNumberingSettings(
    NstID                    INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (NstID ASC),
    NstModuleName            NVARCHAR(100) NOT NULL,     -- Doc / Journal / Debtor / Creditor
    NstPrefix                NVARCHAR(20) NULL,
    NstStartNumber           INT NOT NULL DEFAULT(1) CHECK (NstStartNumber >= 0),
    NstCurrentNumber         INT NOT NULL DEFAULT(1) CHECK (NstCurrentNumber >= 0),
    NstLength                INT NOT NULL DEFAULT(6) CHECK (NstLength BETWEEN 1 AND 20),       
    NstIsAuto                BIT NOT NULL DEFAULT(1),
    NstDis                   BIT NOT NULL DEFAULT(0),
    NstUsrIns                INT NULL,
    NstTimIns                DATETIME NULL DEFAULT(GETDATE()),
    NstUsrUpd                INT NULL ,
    NstTimUpd                DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblNumberingSettings_Module ON tblNumberingSettings(NstModuleName);
CREATE UNIQUE INDEX UX_tblNumberingSettings_Module ON dbo.tblNumberingSettings(NstModuleName);
-- ================================================================================================
-- 📄 Table: tblIntegrationSettings, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblIntegrationSettings(
    IstID           INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (IstID ASC),
    IstSourceModule NVARCHAR(100) NOT NULL,   -- Doc / Debtor / Bank / Inventory
    IstTargetModule NVARCHAR(100) NOT NULL,   -- Journal / Ledger
    IstIsEnabled    BIT NOT NULL DEFAULT(1),
    IstDis          BIT NOT NULL DEFAULT(0),
    IstUsrIns       INT NULL,
    IstTimIns       DATETIME NULL DEFAULT(GETDATE()),
    IstUsrUpd       INT NULL ,
    IstTimUpd       DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblIntegrationSettings_Source ON tblIntegrationSettings(IstSourceModule);
CREATE INDEX IX_tblIntegrationSettings_Target ON tblIntegrationSettings(IstTargetModule);
CREATE UNIQUE INDEX UX_tblIntegrationSettings_SourceTarget ON dbo.tblIntegrationSettings ( IstSourceModule,IstTargetModule );
-- ================================================================================================
-- 📄 Table: tblMobileApplication, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblMobileApplication(
	mobid int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (mobid ASC),
	mobname nvarchar(100) NULL,
	mobfees float NULL,
	mobnotes nvarchar(max) NULL,
	mobisdeleted bit NULL,
    mobDis          BIT NOT NULL DEFAULT(0),
    mobUsrIns       INT NULL,
    mobTimIns       DATETIME NULL DEFAULT(GETDATE()),
    mobUsrUpd       INT NULL ,
    mobTimUpd       DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 Table: tblPrintersetting, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPrintersetting(
	PrntsetID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (PrntsetID ASC),
	PrntsetIsWithHearder int NULL,
	PrntsetHeader nvarchar(max) NULL,
	PrntsetWritingDirection nvarchar(50) NULL,
	PrntsetFontType nvarchar(50) NULL,
	PrntsetFontSize nvarchar(50) NULL,
	PrntsetFontColor nvarchar(50) NULL,
	PrntsetParagraphDirection nvarchar(50) NULL,
	PrntsetFooter nvarchar(max) NULL,
	PrntsetTopOutLine float NULL,
	PrntsetBottomOutLine float NULL,
	PrntsetIsAllPages int NULL,
	Prntsetlanguages int NULL,
	PrntsetLogo image NULL,
    PrntsetDis BIT NOT NULL DEFAULT(0),
    PrntsetUsrIns INT NULL,
    PrntsetTimIns  DATETIME NULL DEFAULT(GETDATE()),
    PrntsetUsrUpd INT NULL ,
    PrntsetTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 Table: tblGeneralSettings, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblGeneralSettings(
	GenSetId int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (GenSetId ASC),
	GenSetPOS int NULL,
	GenSetExpiry int NULL,
	GenSetOrderWithPrices int NULL,
	GenSetAddedValueCheck int NULL,
	GenSetAddedValue float NULL,
	GenSetPrinterSettings int NULL,
	GenSetTablesNumber int NULL,
	GenSetPrinterName nvarchar(50) NULL,
	GenSetPercentage float NULL,
	GenSetisAutoSerial int NULL,
	GenSetVendorAutoSerial int NULL
);
-- ================================================================================================
-- 📄 Table: tblSMSSettings, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSMSSettings(
	SMSid int NOT NULL PRIMARY KEY CLUSTERED (SMSid ASC),
	SMSactvie bit NULL,
	SMSisdefaultacc bit NULL,
	SMSusername nvarchar(50) NULL,
	SMSpwd nvarchar(50) NULL,
	SMSsaletype int NULL,
	SMSsaletime datetime NULL,
	SMSsalemobile nvarchar(50) NULL,
	SMSpurchtype int NULL,
	SMSpurchtime datetime NULL,
	SMSpurchmobile nvarchar(50) NULL,
	SMSloginactv bit NULL,
	SMSloginmobile nvarchar(50) NULL,
	SMSactvtfseel bit NULL
);
-- ================================================================================================
-- 📂 TAX POLICIES MODULE
-- Author:		<Eng.Moamen Khedr>
-- Create date: <18/10/2026>
-- Description:	AYSERDB is the central database for the Ayser INTegrated Business Management System, designed to support an INTegrated ERP + HIS + CRM platform.
-- The database provides the core data architecture for managing:
-- Tax and VAT Management
-- Description:	AYSERDB is INTended to be the master/core database architecture of the Ayser platform. 
-- The database structure will be developed in a modular manner, maINTaining clear relationships between master data, 
-- transactional data, accounting data, healthcare data, and system/security data.
-- The initial database design will prioritize data INTegrity, scalability, maINTainability, security, auditability, 
-- and modular expansion, while preserving the logical clarity of the existing SQL Server architecture during the transition
-- and redesign toward Oracle Database.
-- Database Name: AYSERDB
-- System: Ayser
-- Architecture: ERP + HIS + CRM + RCM
-- Database Role: Core / Master Database
-- ================================================================================================
-- 📄 Table: tblTaxType, Script Date: 16/09/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblTaxType
(
 TxTID TINYINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (TxTID ASC),
 TxTCode VARCHAR(30) NOT NULL UNIQUE,
 TxTNameAr NVARCHAR(100) NOT NULL,
 TxTNameEN NVARCHAR(100) NOT NULL,
 TxTClass TINYINT NOT NULL CHECK(TXTClass IN(1,2,3)),
 TxTIsActive BIT NOT NULL DEFAULT(1),
 TxTDis BIT NOT NULL DEFAULT(0),
 TxTUsrIns INT NULL,
 TxTTimIns DATETIME NULL DEFAULT(GETDATE()),
 TxTUsrUpd INT NULL,
 TxTTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblTaxType_Class ON dbo.tblTaxType(TXTClass);
CREATE INDEX IX_tblTaxType_Active ON dbo.tblTaxType(TXTIsActive,TXTCode);
-- ================================================================================================
-- 📄 Table: tblTaxPolicy, Script Date: 16/09/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblTaxPolicy
(
 TxPID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (TxPID ASC),
 TxPCode VARCHAR(40) NOT NULL UNIQUE,
 TxPNameAr NVARCHAR(150) NOT NULL,
 TxPNameEN NVARCHAR(150) NOT NULL,
 fkTxTID TINYINT NOT NULL FOREIGN KEY REFERENCES dbo.tblTaxType(TxTID),
 TxPDefaultRate DECIMAL(9,4) NULL CHECK(TxPDefaultRate IS NULL OR(TxPDefaultRate BETWEEN 0 AND 100)),
 TxPIsDefault BIT NOT NULL DEFAULT(0),
 TxPCalculation TINYINT NOT NULL DEFAULT(1) CHECK(TxPCalculation IN(1,2,3,4)),
 TxPIsActive BIT NOT NULL DEFAULT(1),
 TxPDis BIT NOT NULL DEFAULT(0),
 TxPUsrIns INT NULL,
 TxPTimIns DATETIME NULL DEFAULT(GETDATE()),
 TxPUsrUpd INT NULL,
 TxPTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX UX_tblTaxPolicy_OneDefaultPerType ON dbo.tblTaxPolicy(fkTxTID) WHERE TxPIsDefault=1 AND TxPIsActive=1;
CREATE INDEX IX_tblTaxPolicy_TaxType ON dbo.tblTaxPolicy(fkTxTID,TxPIsActive);
CREATE INDEX IX_tblTaxPolicy_NameAr ON dbo.tblTaxPolicy(TxPNameAr);
CREATE INDEX IX_tblTaxPolicy_NameEN ON dbo.tblTaxPolicy(TxPNameEN);
-- ================================================================================================
-- 📄 Table: tblTaxTreatment, Script Date: 16/09/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblTaxTreatment
(
 TxTrID TINYINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (TxTrID ASC),
 TxTrCode VARCHAR(30) NOT NULL UNIQUE,
 TxTrNameAr NVARCHAR(100) NOT NULL,
 TxTrNameEN NVARCHAR(100) NOT NULL,
 TxTrRate DECIMAL(9,4) NULL CHECK(TxTrRate IS NULL OR(TxTrRate BETWEEN 0 AND 100)),
 TxTrIsActive BIT NOT NULL DEFAULT(1),
 TxTrDis BIT NOT NULL DEFAULT(0),
 TxTrUsrIns INT NULL,
 TxTrTimIns DATETIME NULL DEFAULT(GETDATE()),
 TxTrUsrUpd INT NULL,
 TxTrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblTaxTreatment_Active ON dbo.tblTaxTreatment(TxTrIsActive,TxTrCode);
-- ================================================================================================
-- 📄 Table: tblTaxRule, Script Date: 16/09/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblTaxRule
(
 TxRID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (TxRID ASC),
 TxRCode VARCHAR(50) NOT NULL UNIQUE,
 TxRNameAr NVARCHAR(200) NOT NULL,
 TxRNameEN NVARCHAR(200) NOT NULL,
 fkTxPID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblTaxPolicy(TxPID), 
 fkTxTrID TINYINT NOT NULL FOREIGN KEY REFERENCES dbo.tblTaxTreatment(TxTrID),
 TxRScope TINYINT NOT NULL CHECK(TxRScope IN(1,2,3,4,5,6)),       
 TxRBasis TINYINT NOT NULL CHECK(TxRBasis IN(1,2,3,4,5,6)),       
 fkComTID INT NULL FOREIGN KEY REFERENCES dbo.tblCompanyType(ComTID),
 fkNatID INT NULL FOREIGN KEY REFERENCES dbo.tblNationality(NatID),
 TxRRate DECIMAL(9,4) NULL CHECK(TxRRate IS NULL OR(TxRRate BETWEEN 0 AND 100)),
 TxRPriority INT NOT NULL DEFAULT(100) CHECK(TxRPriority>=0),
 TxRIsOverride BIT NOT NULL DEFAULT(0),
 TxRIsActive BIT NOT NULL DEFAULT(1),
 TxRStartDate DATE NULL,
 TxREndDate DATE NULL ,
 TxRNotes NVARCHAR(500) NULL,
 TxRDis BIT NOT NULL DEFAULT(0),
 TxRUsrIns INT NULL,
 TxRTimIns DATETIME NULL DEFAULT(GETDATE()),
 TxRUsrUpd INT NULL,
 TxRTimUpd DATETIME NULL DEFAULT(GETDATE()),
 CONSTRAINT CK_tblTaxRule_NationalityScope CHECK(TxRScope<>3 OR fkNatID IS NOT NULL),
 CONSTRAINT CK_tblTaxRule_ActivityScope CHECK(TxRScope<>2 OR fkComTID IS NOT NULL),
 CONSTRAINT CK_tblTaxRule_DATE CHECK(TxREndDate IS NULL OR TxRStartDate IS NULL OR TxREndDate>=TxRStartDate)
);
CREATE INDEX IX_tblTaxRule_Policy ON dbo.tblTaxRule(fkTxPID,TxRIsActive,TxRPriority);
CREATE INDEX IX_tblTaxRule_Treatment ON dbo.tblTaxRule(fkTxTrID);
CREATE INDEX IX_tblTaxRule_Activity ON dbo.tblTaxRule(fkComTID,fkTxPID,TxRIsActive,TxRPriority);
CREATE INDEX IX_tblTaxRule_Nationality ON dbo.tblTaxRule(fkNatID,fkTxPID,TxRIsActive,TxRPriority);
CREATE INDEX IX_tblTaxRule_Dates ON dbo.tblTaxRule(TxRStartDate,TxREndDate);
-- ================================================================================================
-- 📄 Table: tblTaxDeclaration, Script Date: 16/09/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblTaxDeclaration(
	TxDcID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (TxDcID ASC),
	TxDcCode varchar(50) NOT NULL,
	TxDcFromDate datetime NOT NULL,
	TxDcToDate datetime NOT NULL,
	TxDcNotes nvarchar(max) NULL,
	TxDcSales float NOT NULL,
	TxDcSalesReturn float NOT NULL,
	TxDcSalesTax float NOT NULL,
	TxDcSalesTotal float NOT NULL,
	TxDcSalesReturnTotal float NOT NULL,
	TxDcSalesTaxTotal float NOT NULL,
	TxDcPurchase float NOT NULL,
	TxDcPurchaseReturn float NOT NULL,
	TxDcPurchaseTax float NOT NULL,
	TxDcPurchaseTotal float NOT NULL,
	TxDcPurchaseReturnTotal float NOT NULL,
	TxDcPurchaseTaxTotal float NOT NULL,
	TxDcCurrentTax float NOT NULL,
    TxDcDis BIT NOT NULL DEFAULT(0),
    TxDcUsrIns INT NULL,
    TxDcTimIns DATETIME NULL DEFAULT(GETDATE()),
    TxDcUsrUpd INT NULL,
    TxDcTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblZatcaConfiguration, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblZatcaConfiguration(
    ZtcConfID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ZtcConfID ASC),
    fkComID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    fkstrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),
    ZtcConfEnvironment TINYINT NOT NULL DEFAULT(1) CHECK (ZtcConfEnvironment IN (1,2)),
    ZtcConIsActive BIT NOT NULL DEFAULT(1),
    ZtcConVATNumber NVARCHAR(15) NULL,
    ZtcConOrganizationName NVARCHAR(200) NULL,
    ZtcConInvoiceCounter BIGINT NOT NULL DEFAULT(0) CHECK (ZtcConInvoiceCounter >= 0),
    ZtcConLastInvoiceHash NVARCHAR(200) NULL,
    ZtcConAPIBaseURL NVARCHAR(500) NULL,
    ZtcConDis BIT NOT NULL DEFAULT(0),
    ZtcConUsrIns INT NULL,
    ZtcConTimIns DATETIME NULL DEFAULT(GETDATE()),
    ZtcConUsrUpd INT NULL,
    ZtcConTimUpd DATETIME NULL DEFAULT(GETDATE())        
);
CREATE INDEX IX_tblZatcaConfiguration_CompanyID ON dbo.tblZatcaConfiguration(fkComID);
CREATE INDEX IX_tblZatcaConfiguration_StoreID ON dbo.tblZatcaConfiguration(fkstrID);
CREATE INDEX IX_tblZatcaConfiguration_IsActive ON dbo.tblZatcaConfiguration(ZtcConIsActive);
CREATE UNIQUE INDEX UX_tblZatcaConfiguration_Company_Store ON dbo.tblZatcaConfiguration(fkComID, fkstrID) WHERE ZtcConIsActive = 1;
-- ================================================================================================
-- 📄 TABLE: tblZatcaEGS, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblZatcaEGS(
    EGSID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (EGSID ASC),
    fkZtcConfID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblZatcaConfiguration(ZtcConfID),
    EGSSerialNumber NVARCHAR(200) NOT NULL UNIQUE,
    EGSName NVARCHAR(200) NULL,
    EGSCSR NVARCHAR(MAX) NULL,
    EGSCSRRequestID NVARCHAR(100) NULL,
    EGSComplianceCSID NVARCHAR(MAX) NULL,
    EGSComplianceSecret NVARCHAR(MAX) NULL,
    EGSProductionCSID NVARCHAR(MAX) NULL,
    EGSProductionSecret NVARCHAR(MAX) NULL,
    EGSCertificate NVARCHAR(MAX) NULL,
    EGSPublicKey NVARCHAR(MAX) NULL,
    EGSPrivateKey NVARCHAR(MAX) NULL,
    EGSCertificateIssuer NVARCHAR(500) NULL,
    EGSCertificateSerialNumber NVARCHAR(200) NULL,
    EGSCertificateValidFrom DATETIME NULL,
    EGSCertificateValidTo DATETIME NULL,
    EGSIsActive BIT NOT NULL DEFAULT(1),
    EGSDis BIT NOT NULL DEFAULT(0),
    EGSUsrIns INT NULL,
    EGSTimIns DATETIME NULL DEFAULT(GETDATE()),
    EGSUsrUpd INT NULL,
    EGSTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblZatcaEGS_ConfigID ON dbo.tblZatcaEGS(EGSID);
CREATE INDEX IX_tblZatcaEGS_IsActive ON dbo.tblZatcaEGS(EGSIsActive);
CREATE INDEX IX_tblZatcaEGS_ValidTo ON dbo.tblZatcaEGS(EGSCertificateValidTo);
-- ================================================================================================
-- 📄 TABLE: tblZatcaAddress, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblZatcaAddress(
    ZtcAddID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ZtcAddID ASC),
    fkCtyID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCity(CtyID),
	fkGvnID INT NOT NULL FOREIGN KEY REFERENCES tblGovernorate(GvnID),
	fkComID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),    
    fkStrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkCusID INT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkCnrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCountry(CnrID),
    ZtcAddShortAddress NVARCHAR(20) NULL,
    ZtcAddBuildingNumber NVARCHAR(10) NULL,
    ZtcAddStreetName NVARCHAR(200) NULL,
    ZtcAddAdditionalNumber NVARCHAR(10) NULL,
    ZtcAddDistrict NVARCHAR(200) NULL,
    ZtcAddPostalCode NVARCHAR(10) NULL,
    ZtcAddIsDefault BIT NOT NULL DEFAULT(0),
    ZtcAddIsActive BIT NOT NULL DEFAULT(1),
    ZtcAddDis BIT NOT NULL DEFAULT(0),
    ZtcAddUsrIns INT NULL,
    ZtcAddTimIns DATETIME NULL DEFAULT(GETDATE()),
    ZtcAddUsrUpd INT NULL,
    ZtcAddTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblZatcaAddress_Owner
        CHECK (
            (fkCusID IS NOT NULL AND fkComID IS NULL AND fkStrID IS NULL)
            OR
            (fkCusID IS NULL AND fkComID IS NOT NULL AND fkStrID IS NULL)
            OR
            (fkCusID IS NULL AND fkComID IS NULL AND fkStrID IS NOT NULL)
        )
);
CREATE INDEX IX_tblZatcaAddress_CustomerID ON dbo.tblZatcaAddress(fkCusID);
CREATE INDEX IX_tblZatcaAddress_CompanyID ON dbo.tblZatcaAddress(fkComID);
CREATE INDEX IX_tblZatcaAddress_StoreID ON dbo.tblZatcaAddress(fkStrID);
CREATE INDEX IX_tblZatcaAddress_CountryID ON dbo.tblZatcaAddress(fkStrID);
CREATE INDEX IX_tblZatcaAddress_GovernorateID ON dbo.tblZatcaAddress(fkGvnID);
CREATE INDEX IX_tblZatcaAddress_CityID ON dbo.tblZatcaAddress(fkCtyID);
CREATE INDEX IX_tblZatcaAddress_ShortAddress ON dbo.tblZatcaAddress(ZtcAddShortAddress);
CREATE INDEX IX_tblZatcaAddress_PostalCode ON dbo.tblZatcaAddress(ZtcAddPostalCode);
-- ================================================================================================
-- 📄 TABLE: tblZatcaInvoice, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblZatcaInvoice(
    ZtcInvID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ZtcInvID ASC),
    fkBllID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesBillMain(BllID),
    fkZtcConfID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblZatcaConfiguration(ZtcConfID),
    fkEGSID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblZatcaEGS(EGSID),
    ZtcInvUUID UNIQUEIDENTIFIER NOT NULL UNIQUE,
    ZtcInvTypeCode SMALLINT NOT NULL CHECK (ZtcInvTypeCode IN (380,381,383)),
    ZtcInvSubtype TINYINT NOT NULL CHECK (ZtcInvSubtype IN (1,2)),
    ZtcInvCounter BIGINT NOT NULL CHECK (ZtcInvCounter > 0),
    ZtcInvPreviousHash NVARCHAR(MAX) NULL,
    ZtcInvInvoiceHash NVARCHAR(MAX) NULL,
    ZtcInvCryptographicStamp NVARCHAR(MAX) NULL,
    ZtcInvSignature NVARCHAR(MAX) NULL,
    ZtcInvXML NVARCHAR(MAX) NULL,
    ZtcInvClearedInvoiceXML NVARCHAR(MAX) NULL,
    ZtcInvQRCode NVARCHAR(MAX) NULL,
    ZtcInvSubmissionType TINYINT NULL CHECK (ZtcInvSubmissionType IN (1,2) OR ZtcInvSubmissionType IS NULL),
    ZtcInvProcessingStatus TINYINT NOT NULL DEFAULT(0) CHECK (ZtcInvProcessingStatus IN (0,1,2,3,4,5)),
    ZtcInvStatusCode INT NULL,
    ZtcInvStatus NVARCHAR(100) NULL,
    ZtcInvClearanceStatus NVARCHAR(100) NULL,
    ZtcInveportingStatus NVARCHAR(100) NULL,
    ZtcaInvID NVARCHAR(200) NULL,
    ZtcInvSubmittedDate DATETIME NULL,
    ZtcInvClearedDate DATETIME NULL,
    ZtcInvReportedDate DATETIME NULL,
    ZtcInvLastErrorCode NVARCHAR(100) NULL,
    ZtcInvLastErrorMessage NVARCHAR(MAX) NULL,
    ZtcInvDis BIT NOT NULL DEFAULT(0),
    ZtcInvUsrIns INT NULL,
    ZtcInvTimIns DATETIME NULL DEFAULT(GETDATE()),
    ZtcInvUsrUpd INT NULL,
    ZtcInvTimUpd DATETIME NULL DEFAULT(GETDATE())   
);
CREATE INDEX IX_tblZatcaInvoice_SalesBillID ON dbo.tblZatcaInvoice(fkBllID);
CREATE INDEX IX_tblZatcaInvoice_ConfigID ON dbo.tblZatcaInvoice(fkZtcConfID);
CREATE INDEX IX_tblZatcaInvoice_EGSID ON dbo.tblZatcaInvoice(fkEGSID);
CREATE INDEX IX_tblZatcaInvoice_Status ON dbo.tblZatcaInvoice(ZtcInvProcessingStatus);
CREATE INDEX IX_tblZatcaInvoice_InvoiceType ON dbo.tblZatcaInvoice(ZtcInvTypeCode);
CREATE INDEX IX_tblZatcaInvoice_SubmittedDate ON dbo.tblZatcaInvoice(ZtcInvSubmittedDate);
-- ================================================================================================
-- 📄 TABLE: tblZatcaInvoiceLog, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblZatcaInvoiceLog(
    ZtcLogID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ZtcLogID ASC),
    fkZtcInvID BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblZatcaInvoice(ZtcInvID),
    fkEGSID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblZatcaEGS(EGSID),
    ZtcLogAttemptNo INT NOT NULL DEFAULT(1) CHECK (ZtcLogAttemptNo > 0),
    ZtcLogOperationType TINYINT NOT NULL  CHECK (ZtcLogOperationType IN (1,2,3,4,5)),
    ZtcLogRequestDate DATETIME NOT NULL DEFAULT(GETDATE()),
    ZtcLogResponseDate DATETIME NULL,
    ZtcLogHTTPStatusCode INT NULL,
    ZtcLogRequestURL NVARCHAR(500) NULL,
    ZtcLogRequestData NVARCHAR(MAX) NULL,
    ZtcLogResponseData NVARCHAR(MAX) NULL,
    ZtcLogResponseStatus NVARCHAR(100) NULL,
    ZtcLogErrorCode NVARCHAR(100) NULL,
    ZtcLogErrorMessage NVARCHAR(MAX) NULL,
    ZtcLogIsSuccess BIT NOT NULL DEFAULT(0),
    ZtcLogDis BIT NOT NULL DEFAULT(0),
    ZtcLogUsrIns INT NULL,
    ZtcLogTimIns DATETIME NULL DEFAULT(GETDATE()),
    ZtcLogUsrUpd INT NULL,
    ZtcLogTimUpd DATETIME NULL DEFAULT(GETDATE()) 
);
CREATE INDEX IX_tblZatcaInvoiceLog_InvoiceID ON dbo.tblZatcaInvoiceLog(fkZtcInvID);
CREATE INDEX IX_tblZatcaInvoiceLog_Operation ON dbo.tblZatcaInvoiceLog(ZtcLogOperationType);
CREATE INDEX IX_tblZatcaInvoiceLog_RequestDate ON dbo.tblZatcaInvoiceLog(ZtcLogRequestDate);
CREATE INDEX IX_tblZatcaInvoiceLog_IsSuccess ON dbo.tblZatcaInvoiceLog(ZtcLogIsSuccess);
CREATE INDEX IX_tblZatcaInvoiceLog_HTTPStatus ON dbo.tblZatcaInvoiceLog(ZtcLogHTTPStatusCode);
CREATE INDEX IX_tblZatcaInvoiceLog_Invoice  ON dbo.tblZatcaInvoiceLog(fkZtcInvID, ZtcLogRequestDate);
CREATE INDEX IX_tblZatcaInvoiceLog_EGS ON dbo.tblZatcaInvoiceLog(fkEGSID, ZtcLogRequestDate);
CREATE INDEX IX_tblZatcaInvoiceLog_Procedure ON dbo.tblZatcaInvoiceLog(ZtcLogOperationType, ZtcLogRequestDate);
CREATE INDEX IX_tblZatcaInvoiceLog_Status ON dbo.tblZatcaInvoiceLog(ZtcLogIsSuccess, ZtcLogHTTPStatusCode);
-- ================================================================================================
-- 📄 TABLE: tblZatcaTaxMapping, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblZatcaTaxMapping
(
    TaxMapID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (TaxMapID ASC),
    fkTxPID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblTaxPolicy(TxPID), 
    fkTxTrID TINYINT NOT NULL FOREIGN KEY REFERENCES dbo.tblTaxTreatment(TxTrID),
    TaxMapCategoryCode CHAR(1) NOT NULL CHECK (TaxMapCategoryCode IN ('S','Z','E','O')),
    TaxMapVATRate DECIMAL(9,4) NOT NULL CHECK (TaxMapVATRate BETWEEN 0 AND 100),
    TaxMapExemptionReasonCode NVARCHAR(50) NULL,
    TaxMapExemptionReason NVARCHAR(500) NULL,
    TaxMapEffectiveFrom DATE NULL,
    TaxMapEffectiveTo DATE NULL,
    TaxMapIsActive BIT NOT NULL DEFAULT(1),
    TaxMapDis BIT NOT NULL DEFAULT(0),
    TaxMapUsrIns INT NULL,
    TaxMapTimIns DATETIME NULL DEFAULT(GETDATE()),
    TaxMapUsrUpd INT NULL,
    TaxMapTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblZatcaTaxMapping_Dates CHECK (TaxMapEffectiveTo IS NULL OR TaxMapEffectiveFrom IS NULL OR TaxMapEffectiveTo >= TaxMapEffectiveFrom),
    CONSTRAINT CK_tblZatcaTaxMapping_Exemption
        CHECK (
            TaxMapCategoryCode NOT IN ('Z','E','O')
            OR TaxMapExemptionReasonCode IS NOT NULL
        )
);
CREATE INDEX IX_tblZatcaTaxMapping_Policy ON dbo.tblZatcaTaxMapping(fkTxPID, TaxMapIsActive);
CREATE INDEX IX_tblZatcaTaxMapping_Treatment ON dbo.tblZatcaTaxMapping(fkTxTrID, TaxMapIsActive);
CREATE INDEX IX_tblZatcaTaxMapping_Category ON dbo.tblZatcaTaxMapping(TaxMapCategoryCode, TaxMapIsActive);
CREATE UNIQUE INDEX UX_tblZatcaTaxMapping_Active ON dbo.tblZatcaTaxMapping(fkTxPID, fkTxTrID, TaxMapCategoryCode, TaxMapVATRate) WHERE TaxMapIsActive = 1;
-- ================================================================================================
-- 📄 TABLE: tblZatcaPaymentMethod, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblZatcaPaymentMethod
(
    ZtcPyMthdID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ZtcPyMthdID ASC),
    fkpmthID INT NULL FOREIGN KEY REFERENCES dbo.tblPaymentMethods(pmthID),
    fkCurrID INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    ZtcPyMthdCode NVARCHAR(10) NOT NULL,
    ZtcPyMthdInstructionNote NVARCHAR(500) NULL,
    ZtcPyMthdIsActive BIT NOT NULL DEFAULT(1),
    ZtcPyMthdDis BIT NOT NULL DEFAULT(0),
    ZtcPyMthdUsrIns INT NULL,
    ZtcPyMthdTimIns DATETIME NULL DEFAULT(GETDATE()),
    ZtcPyMthdUsrUpd INT NULL,
    ZtcPyMthdTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX UX_tblZatcaPaymentMethod_PaymentMethod ON dbo.tblZatcaPaymentMethod(fkpmthID) WHERE ZtcPyMthdIsActive = 1;
CREATE INDEX IX_tblZatcaPaymentMethod_Code ON dbo.tblZatcaPaymentMethod(ZtcPyMthdCode, ZtcPyMthdIsActive);
-- ================================================================================================
-- 📄 TABLE: tblZatcaInvoiceAddress, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblZatcaInvoiceAddress
(
    ZtcAddID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ZtcAddID ASC),
    fkZtcInvID BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblZatcaInvoice(ZtcInvID),
    ZtcAddAddressRole TINYINT NOT NULL UNIQUE CHECK (ZtcAddAddressRole IN (1,2)), 
    fkCtyID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCity(CtyID),
	fkGvnID INT NOT NULL FOREIGN KEY REFERENCES tblGovernorate(GvnID),
	fkComID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),    
    fkStrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkCusID INT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkCnrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCountry(CnrID),
    ZtcAddShortAddress NVARCHAR(20) NULL,
    ZtcAddBuildingNumber NVARCHAR(10) NULL CHECK (ZtcAddBuildingNumber IS NULL OR ZtcAddBuildingNumber NOT LIKE '%^0-9%'),
    ZtcAddStreetName NVARCHAR(200) NULL,
    ZtcAddAdditionalNumber NVARCHAR(10) NULL,
    ZtcAddDistrict NVARCHAR(200) NULL,
    ZtcAddPostalCode NVARCHAR(10) NULL,
    ZtcAddCountryISOCode2               CHAR(2) NULL,
    ZtcAddCityNameSnapshot              NVARCHAR(100) NULL,
    ZtcAddGovernorateNameSnapshot       NVARCHAR(100) NULL,
    ZtcAddDis BIT NOT NULL DEFAULT(0),
    ZtcAddUsrIns INT NULL,
    ZtcAddTimIns DATETIME NULL DEFAULT(GETDATE()),
    ZtcAddUsrUpd INT NULL,
    ZtcAddTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblZatcaInvoiceAddress_Owner
        CHECK (
            (ZtcAddAddressRole = 1 AND fkCusID IS NULL AND ((fkComID IS NOT NULL AND fkStrID IS NULL) OR (fkComID IS NULL AND fkStrID IS NOT NULL)))
            OR
            (ZtcAddAddressRole = 2 AND fkCusID IS NOT NULL AND fkComID IS NULL AND fkStrID IS NULL)
        ),
    CONSTRAINT CK_tblZatcaInvoiceAddress_SellerRequired
        CHECK (
            ZtcAddAddressRole = 2
            OR (
                ZtcAddCountryISOCode2 IS NOT NULL
                AND fkCtyID IS NOT NULL
                AND fkGvnID IS NOT NULL
                AND ZtcAddStreetName IS NOT NULL
                AND ZtcAddBuildingNumber IS NOT NULL
                AND LEN(ZtcAddBuildingNumber) = 4
                AND ZtcAddPostalCode IS NOT NULL
                AND ZtcAddDistrict IS NOT NULL
            )
        )
);
CREATE INDEX IX_tblZatcaInvoiceAddress_Customer ON dbo.tblZatcaInvoiceAddress(fkCusID);
CREATE INDEX IX_tblZatcaInvoiceAddress_Company ON dbo.tblZatcaInvoiceAddress(fkComID);
CREATE INDEX IX_tblZatcaInvoiceAddress_Store ON dbo.tblZatcaInvoiceAddress(fkStrID);
CREATE INDEX IX_tblZatcaInvoiceAddress_City ON dbo.tblZatcaInvoiceAddress(fkCtyID);
CREATE INDEX IX_tblZatcaInvoiceAddress_Country ON dbo.tblZatcaInvoiceAddress(fkCnrID);
-- ================================================================================================
-- 📄 TABLE: tblZatcaInvoicePayment, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblZatcaInvoicePayment
(
    ZtcPyID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ZtcPyID ASC),
    fkZtcInvID BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblZatcaInvoice(ZtcInvID),
    fkpmthID INT NULL FOREIGN KEY REFERENCES dbo.tblPaymentMethods(pmthID),
    fkCurrID INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    fkZtcPyMthdID INT NULL FOREIGN KEY REFERENCES dbo.tblZatcaPaymentMethod(ZtcPyMthdID),
    ZtcPyMeansCode NVARCHAR(10) NOT NULL,
    ZtcPyAmount DECIMAL(18,2) NULL CHECK (ZtcPyAmount IS NULL OR ZtcPyAmount >= 0),
    ZtcPyDueDate  DATE NULL,
    ZtcPyInstructionID NVARCHAR(100) NULL,
    ZtcPyInstructionNote NVARCHAR(500) NULL,
    ZtcPyDis BIT NOT NULL DEFAULT(0),
    ZtcPyUsrIns INT NULL,
    ZtcPyTimIns DATETIME NULL DEFAULT(GETDATE()),
    ZtcPyUsrUpd INT NULL,
    ZtcPyTimUpd DATETIME NULL DEFAULT(GETDATE())
);

CREATE INDEX IX_tblZatcaInvoicePayment_Invoice ON dbo.tblZatcaInvoicePayment(fkZtcInvID);
CREATE INDEX IX_tblZatcaInvoicePayment_Method ON dbo.tblZatcaInvoicePayment(fkpmthID);
CREATE INDEX IX_tblZatcaInvoicePayment_Code ON dbo.tblZatcaInvoicePayment(ZtcPyMeansCode);
-- ================================================================================================
-- 📄 TABLE: tblZatcaInvoiceReference, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblZatcaInvoiceReference
(
    ZtcRefID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ZtcRefID ASC),
    fkZtcInvID BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblZatcaInvoice(ZtcInvID),
    ZtcRefType TINYINT NOT NULL CHECK (ZtcRefType IN (1,2,3,4,5)),
    fkDocID INT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    fkBllID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesBillMain(BllID),
    ZtcRefUUID UNIQUEIDENTIFIER NULL UNIQUE,
    ZtcRefInvoiceNumber  NVARCHAR(100) NOT NULL,
    ZtcRefDate DATE NULL,
    ZtcRefNote NVARCHAR(500) NULL,
    ZtcRefDis BIT NOT NULL DEFAULT(0),
    ZtcRefUsrIns INT NULL,
    ZtcRefTimIns DATETIME NULL DEFAULT(GETDATE()),
    ZtcRefUsrUpd INT NULL,
    ZtcRefTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblZatcaInvoiceReference_Invoice ON dbo.tblZatcaInvoiceReference(fkZtcInvID);
CREATE INDEX IX_tblZatcaInvoiceReference_UUID ON dbo.tblZatcaInvoiceReference(ZtcRefUUID);
CREATE INDEX IX_tblZatcaInvoiceReference_Number ON dbo.tblZatcaInvoiceReference(ZtcRefInvoiceNumber);
-- ================================================================================================
-- 📂 HR MODULE TABELS
-- Author:		<Eng.Moamen Khedr>
-- Create date: <18/10/2026>
-- Description:	AYSERDB is the central database for the Ayser INTegrated Business Management System, designed to support an INTegrated ERP + HIS + CRM platform.
-- The database provides the core data architecture for managing:
-- Human Resources & Employee Management
-- Attendance & Leave Management
-- Description:	AYSERDB is INTended to be the master/core database architecture of the Ayser platform. 
-- The database structure will be developed in a modular manner, maINTaining clear relationships between master data, 
-- transactional data, accounting data, healthcare data, and system/security data.
-- The initial database design will prioritize data INTegrity, scalability, maINTainability, security, auditability, 
-- and modular expansion, while preserving the logical clarity of the existing SQL Server architecture during the transition
-- and redesign toward Oracle Database.
-- Database Name: AYSERDB
-- System: Ayser
-- Architecture: ERP + HIS + CRM
-- Database Role: Core / Master Database
-- ================================================================================================
-- 📄 Table: tblContractType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContractType(
    cntID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (cntID ASC),
    cntCode NVARCHAR(50) NOT NULL,
    cntNameAr NVARCHAR(150) NOT NULL,
    cntNameEn NVARCHAR(150) NULL,
    cntIsActive BIT NOT NULL DEFAULT(1),
    cntDis BIT NOT NULL DEFAULT(0),
    cntUsrIns INT NULL,
    cntTimIns DATETIME NULL DEFAULT(GETDATE()),
    cntUsrUpd INT NULL,
    cntTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX UX_tblContractType_Code ON dbo.tblContractType(cntCode) WHERE cntCode IS NOT NULL;
-- ================================================================================================
-- 📄 Table: tblAccessTimeZone, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAccessTimeZone(
    atzid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (atzid ASC),
    atzcreateTime DATETIME2(7) NULL,
    atzcreateUser NVARCHAR(150) NULL,
    atzchangeTime DATETIME2(7) NULL,
    atzchangeUser NVARCHAR(150) NULL,
    atzstatus INT NOT NULL DEFAULT(0),
    atztimezoneNo INT NOT NULL,
    atztimezoneName NVARCHAR(100) NOT NULL,
    atzsunStart time(7) NOT NULL,
    atzsunEnd time(7) NOT NULL,
    atzsunOn INT NULL,
    atzmonStart time(7) NOT NULL,
    atzmonEnd time(7) NOT NULL,
    atzmonOn INT NULL,
    atztueStart time(7) NOT NULL,
    atztueEnd time(7) NOT NULL,
    atztueOn INT NULL,
    atzwedStart time(7) NOT NULL,
    atzwedEnd time(7) NOT NULL,
    atzwedOn INT NULL,
    atzthuStart time(7) NOT NULL,
    atzthuEnd time(7) NOT NULL,
    atzthuOn INT NULL,
    atzfriStart time(7) NOT NULL,
    atzfriEnd time(7) NOT NULL,
    atzfriOn INT NULL,
    atzsatStart time(7) NOT NULL,
    atzsatEnd time(7) NOT NULL,
    atzsatOn INT NULL,
    atzremark NVARCHAR(999) NULL,
    atzupdateTime DATETIME2(7) NULL,
    fkareaId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    atzDis BIT NOT NULL DEFAULT(0),
    atzUsrIns INT NULL,
    atzTimIns DATETIME NULL DEFAULT(GETDATE()),
    atzUsrUpd INT NULL,
    atzTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAccessTimeZone_Store ON dbo.tblAccessTimeZone(fkareaId);
CREATE INDEX IX_tblAccessTimeZone_timezoneNo ON dbo.tblAccessTimeZone(atztimezoneNo);
CREATE INDEX IX_tblAccessTimeZone_timezoneName ON dbo.tblAccessTimeZone(atztimezoneName);
-- ================================================================================================
-- 📄 Table: tblAttendancePayCode, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendancePayCode(
    apcid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (apcid ASC),
    apccreateTime DATETIME2(7) NULL,
    apccreateUser NVARCHAR(150) NULL,
    apcchangeTime DATETIME2(7) NULL,
    apcchangeUser NVARCHAR(150) NULL,
    apcstatus INT NOT NULL DEFAULT(0),
    apccode NVARCHAR(20) NOT NULL,
    apcname NVARCHAR(50) NOT NULL,
    apccodeType INT NOT NULL,
    apctag INT NULL,
    apcfixedCode INT NULL,
    apcisWork bit NOT NULL,
    apcfixedHours numeric(8, 2) NOT NULL,
    apcisPaid bit NOT NULL,
    apcisBenefit bit NOT NULL,
    apcroundOff INT NOT NULL,
    apcminVal numeric(4, 1) NOT NULL,
    apcdisplayFormat INT NOT NULL,
    apcsymbol NVARCHAR(20) NULL,
    apcdisplayOrder INT NOT NULL,
    apcdesc NVARCHAR(max) NULL,
    apcisDisplay bit NOT NULL,
    apcisDefault bit NOT NULL,
    apccolorSetting NVARCHAR(30) NULL,
    apcDis BIT NOT NULL DEFAULT(0),
    apcUsrIns INT NULL,
    apcTimIns DATETIME NULL DEFAULT(GETDATE()),
    apcUsrUpd INT NULL,
    apcTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendancePayCode_code ON dbo.tblAttendancePayCode(apccode);
-- ================================================================================================
-- 📄 Table: tblAttendanceOvertimeEngine, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceOvertimeEngine(
    aoteId INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (aoteId ASC),
    aoteovertimeType INT NOT NULL,
    aotestartTime DATETIME2(7) NOT NULL,
    aoteendTime DATETIME2(7) NOT NULL,
    aoteapplyReason NVARCHAR(max) NULL,
    aoteapplyTime DATETIME2(7) NOT NULL,
    aoteattachment NVARCHAR(100) NULL,
    fkapcid INT NULL FOREIGN KEY REFERENCES dbo.tblAttendancePayCode(apcid),
    aoteDis BIT NOT NULL DEFAULT(0),
    aoteUsrIns INT NULL,
    aoteTimIns DATETIME NULL DEFAULT(GETDATE()),
    aoteUsrUpd INT NULL,
    aoteTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAttendanceOvertimeEngine_Type ON dbo.tblAttendanceOvertimeEngine (aoteovertimeType);
CREATE NONCLUSTERED INDEX IX_tblAttendanceOvertimeEngine_StartTime ON dbo.tblAttendanceOvertimeEngine (aotestartTime);
CREATE NONCLUSTERED INDEX IX_tblAttendanceOvertimeEngine_EndTime ON dbo.tblAttendanceOvertimeEngine (aoteendTime);
CREATE NONCLUSTERED INDEX IX_tblAttendanceOvertimeEngine_ApplyTime ON dbo.tblAttendanceOvertimeEngine (aoteapplyTime);
CREATE NONCLUSTERED INDEX IX_tblAttendanceOvertimeEngine_PayCodeID ON dbo.tblAttendanceOvertimeEngine (fkapcid);
CREATE NONCLUSTERED INDEX IX_tblAttendanceOvertimeEngine_Start_End ON dbo.tblAttendanceOvertimeEngine (aotestartTime, aoteendTime);
-- ================================================================================================
-- 📄 Table: tblAttendanceOvertimePolicy, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceOvertimePolicy(
    aopid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (aopid ASC),
    aopcreateTime DATETIME2(7) NULL,
    aopcreateUser NVARCHAR(150) NULL,
    aopchangeTime DATETIME2(7) NULL,
    aopchangeUser NVARCHAR(150) NULL,
    aopstatus INT NOT NULL DEFAULT(0),
    aopmode INT NOT NULL,
    aophrsFrom numeric(4, 1) NOT NULL,
    aophrsTo numeric(4, 1) NOT NULL,
    aopmaster char(32) NOT NULL,
    aopovernightPayCodeId INT NULL,
    fkapcid INT NULL FOREIGN KEY REFERENCES dbo.tblAttendancePayCode(apcid),
    aoptDis BIT NOT NULL DEFAULT(0),
    aopUsrIns INT NULL,
    aopTimIns DATETIME NULL DEFAULT(GETDATE()),
    aopUsrUpd INT NULL,
    aopTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAttendanceOvertimePolicy_Status ON dbo.tblAttendanceOvertimePolicy (aopstatus);
CREATE NONCLUSTERED INDEX IX_tblAttendanceOvertimePolicy_Mode ON dbo.tblAttendanceOvertimePolicy (aopmode);
CREATE NONCLUSTERED INDEX IX_tblAttendanceOvertimePolicy_Hours ON dbo.tblAttendanceOvertimePolicy (aophrsFrom, aophrsTo);
CREATE NONCLUSTERED INDEX IX_tblAttendanceOvertimePolicy_OvernightPayCode ON dbo.tblAttendanceOvertimePolicy (aopovernightPayCodeId);
CREATE NONCLUSTERED INDEX IX_tblAttendanceOvertimePolicy_PayCode ON dbo.tblAttendanceOvertimePolicy (fkapcid);
CREATE NONCLUSTERED INDEX IX_tblAttendanceOvertimePolicy_CreateTime ON dbo.tblAttendanceOvertimePolicy (aopcreateTime);
CREATE NONCLUSTERED INDEX IX_tblAttendanceOvertimePolicy_ChangeTime ON dbo.tblAttendanceOvertimePolicy (aopchangeTime);
-- ================================================================================================
-- 📄 Table: tblEmployeeContract, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeContract(
    conID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (conID ASC),
    fkEmpID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkcntID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblContractType(cntID),
    conStartDate DATE NOT NULL,
    conEndDate DATE NULL ,
    conBasicSalary DECIMAL(18,2) NOT NULL CHECK(conBasicSalary>=0),
    conAllowances DECIMAL(18,2) NOT NULL DEFAULT(0),
    conDeductionsFixed DECIMAL(18,2) NOT NULL DEFAULT(0),
    conOvertimeRatePerHour DECIMAL(18,4) NULL,
    conGraceMinutes INT NOT NULL DEFAULT(15),
    conLatePenaltyPerMinute DECIMAL(18,4) NULL,
    conIsActive BIT NOT NULL DEFAULT(1),
    conDis BIT NOT NULL DEFAULT(0),
    conUsrIns INT NULL,
    conTimIns DATETIME NULL DEFAULT(GETDATE()),
    conUsrUpd INT NULL,
    conTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CH_tblEmployeeContract_DATE CHECK(conEndDate IS NULL OR conEndDate>=conStartDate) 
);
CREATE INDEX IX_tblEmployeeContract_Employee ON dbo.tblEmployeeContract(fkEmpID,conStartDate DESC);
-- ================================================================================================
-- 📄 Table: tblAttendanceDevice, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceDevice(
    devID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (devID ASC),
    devCode NVARCHAR(50) NOT NULL UNIQUE,
    devName NVARCHAR(200) NOT NULL,
    devIP NVARCHAR(39) NULL,
    devSerialNumber NVARCHAR(100) NULL,
    devTerminalTZ INT NULL,
    devHeartbeat INT NULL,
    devTransferMode INT NULL,
    devTransferInterval INT NULL,
    devTransferTime NVARCHAR(100) NULL,
    devFirmwareVersion NVARCHAR(100) NULL,
    devPushProtocol NVARCHAR(50) NULL,
    devPushVersion NVARCHAR(50) NULL,
    devLanguage INT NULL,
    devPlatform NVARCHAR(30) NULL,
    devVendor NVARCHAR(50) NULL,
    devUserCount INT NULL,
    devTransactionCount INT NULL,
    devFingerprintCount INT NULL,
    devFaceCount INT NULL,
    devPalmCount INT NULL,
    devFingerprintAlgorithmVersion NVARCHAR(10) NULL,
    devFaceAlgorithmVersion NVARCHAR(10) NULL,
    devFaceVerificationCount INT NULL,
    devPalmAlgorithmVersion NVARCHAR(10) NULL,
    devLockFunction INT NULL,
    devLogStamp NVARCHAR(30) NULL,
    devOperationLogStamp NVARCHAR(30) NULL,
    devCaptureStamp NVARCHAR(30) NULL,
    devRealIP NVARCHAR(39) NULL,
    devState INT NULL,
    devProductType INT NULL,
    devIsAttendance INT NULL,
    devIsRegistration INT NULL,
    devPurpose INT NULL,
    devControllerType INT NULL,
    devAuthentication INT NULL,
    devStyle NVARCHAR(20) NULL,
    devUploadFlag NVARCHAR(10) NULL,
    devIsTFT BIT NULL,
    devLastActivity DATETIME2(7) NULL,
    devUploadTime DATETIME2(7) NULL,
    devPushTime DATETIME2(7) NULL,
    devIsAccess INT NULL,
    fkStrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    devIsActive BIT NOT NULL DEFAULT(1),
    devDis BIT NOT NULL DEFAULT(0),
    devUsrIns INT NULL,
    devTimIns DATETIME NULL DEFAULT(GETDATE()),
    devUsrUpd INT NULL,
    devTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendanceDevice_IP ON dbo.tblAttendanceDevice(devIP);
CREATE UNIQUE INDEX UX_tblAttendanceDevice_Serial ON dbo.tblAttendanceDevice(devSerialNumber) WHERE devSerialNumber IS NOT NULL;
-- ================================================================================================
-- 📄 Table: tblAttendanceLog, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceLog(
    atlID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (atlID ASC),
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkshfID INT NULL FOREIGN KEY REFERENCES dbo.tblShift(shfID),
    fkdevID INT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceDevice(devID),
    fkstrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    atlLogDateTime DATETIME2(7) NOT NULL,
    atlLogType NVARCHAR(20) NOT NULL,
    atlPunchState NVARCHAR(5) NULL,
    atlVerifyType INT NULL,
    atlWorkCode NVARCHAR(20) NULL,
    atlSourceType NVARCHAR(30) NOT NULL DEFAULT('FINGERPRINT'),
    atlSourceRecordID INT NULL,
    atlEmpCode NVARCHAR(20) NULL,
    atlTerminalSerial NVARCHAR(50) NULL,
    atlTerminalAlias NVARCHAR(50) NULL,
    atlAreaAlias NVARCHAR(100) NULL,
    atlCompanyCode NVARCHAR(50) NULL,
    atlLongitude FLOAT NULL,
    atlLatitude FLOAT NULL,
    atlGPSLocation NVARCHAR(MAX) NULL,
    atlMobile NVARCHAR(50) NULL,
    atlSource INT NULL,
    atlPurpose INT NULL,
    atlCRC NVARCHAR(100) NULL,
    atlIsAttendance INT NULL,
    atlReserved NVARCHAR(100) NULL,
    atlUploadTime DATETIME2(7) NULL,
    atlSyncStatus INT NULL DEFAULT(0),
    atlSyncTime DATETIME2(7) NULL,
    atlIsMask INT NULL,
    atlTemperature NUMERIC(4,1) NULL CHECK(atlTemperature IS NULL OR atlTemperature BETWEEN 20 AND 50),
    atlStatus NVARCHAR(30) NULL DEFAULT(1),
    atlNotes NVARCHAR(500) NULL,
    atlDis BIT NOT NULL DEFAULT(0),
    atlUsrIns INT NULL,
    atlTimIns DATETIME NULL DEFAULT(GETDATE()),
    atlUsrUpd INT NULL,
    atlTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendanceLog_EmployeeDate ON dbo.tblAttendanceLog(fkempID,atlLogDateTime);
CREATE INDEX IX_tblAttendanceLog_DeviceDate ON dbo.tblAttendanceLog(fkdevID,atlLogDateTime);
CREATE INDEX IX_tblAttendanceLog_StoreDate ON dbo.tblAttendanceLog(fkstrID,atlLogDateTime);
CREATE UNIQUE INDEX UX_tblAttendanceLog_Source ON dbo.tblAttendanceLog(atlSourceType,atlSourceRecordID) WHERE atlSourceRecordID IS NOT NULL;
-- ================================================================================================
-- 📄 Table: tblEmployeeAttendanceIdentity, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeAttendanceIdentity(
    eidID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (eidID ASC),
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkDevID INT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceDevice(devID),
    eidFingerprINTEmployeeID INT NULL,
    eidDeviceUserCode NVARCHAR(100) NULL UNIQUE,
    eidFingerprIntNo NVARCHAR(100) NULL,
    eidCardNo NVARCHAR(100) NULL,
    eidFaceID NVARCHAR(100) NULL,
    eidIsActive BIT NOT NULL DEFAULT(1),
    eidDis BIT NOT NULL DEFAULT(0),
    eidUsrIns INT NULL,
    eidTimIns DATETIME NULL DEFAULT(GETDATE()),
    eidUsrUpd INT NULL,
    eidTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployeeAttendanceIdentity_Employee ON dbo.tblEmployeeAttendanceIdentity(fkempID);
-- ================================================================================================
-- 📄 Table: tblLeaveType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblLeaveType(
    lvtID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (lvtID ASC),
    lvtCode NVARCHAR(50) NULL,
    lvtNameAr NVARCHAR(200) NOT NULL,
    lvtNameEn NVARCHAR(200) NULL,
    lvtIsPaid BIT NOT NULL DEFAULT(1),
    lvtAnnualEntitlementDays DECIMAL(10,2) NULL,
    lvtRequiresApproval BIT NOT NULL DEFAULT(1),
    lvtDis BIT NOT NULL DEFAULT(0),
    lvtUsrIns INT NULL,
    lvtTimIns DATETIME NULL DEFAULT(GETDATE()),
    lvtUsrUpd INT NULL,
    lvtTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX UX_tblLeaveType_Code ON dbo.tblLeaveType(lvtCode) WHERE lvtCode IS NOT NULL;
-- ================================================================================================
-- 📄 Table: tblLeaveRequest, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblLeaveRequest(
    lvrID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (lvrID ASC),
    fkEmpID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fklvtID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblLeaveType(lvtID),
    lvrDateFrom DATE NOT NULL,
    lvrDateTo DATE NOT NULL ,
    lvrDaysCount DECIMAL(10,2) NOT NULL CHECK(lvrDaysCount>0),
    lvrStatus NVARCHAR(20) NOT NULL DEFAULT('Pending'),
    fkempAppId INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    lvrFingerprinTWorkflowID INT NULL,
    lvrNotes NVARCHAR(500) NULL,
    lvrDis BIT NOT NULL DEFAULT(0),
    lvrUsrIns INT NULL,
    lvrTimIns DATETIME NULL DEFAULT(GETDATE()),
    lvrUsrUpd INT NULL,
    lvrTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblLeaveRequest_DATE CHECK(lvrDateTo>=lvrDateFrom)
);
CREATE INDEX IX_tblLeaveRequest_Employee ON dbo.tblLeaveRequest(fkEmpID,lvrDateFrom);
-- ================================================================================================
-- 📄 Table: tblEmployeeFamilyRelationship, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeFamilyRelationship(
    efrID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (efrID ASC),
    efrCode NVARCHAR(50) NOT NULL UNIQUE, 
    efrNameAr NVARCHAR(100) NOT NULL, 
    efrNameEn NVARCHAR(100) NULL,
    efrIsActive BIT NOT NULL DEFAULT(1),
    efrDis BIT NOT NULL DEFAULT(0),
    efrUsrIns INT NULL,
    efrTimIns DATETIME NULL DEFAULT(GETDATE()),
    efrUsrUpd INT NULL,
    efrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblEmployeeFamilyRelationship_IsActive ON dbo.tblEmployeeFamilyRelationship (efrIsActive);
CREATE NONCLUSTERED INDEX IX_tblEmployeeFamilyRelationship_NameAr ON dbo.tblEmployeeFamilyRelationship (efrNameAr);
CREATE NONCLUSTERED INDEX IX_tblEmployeeFamilyRelationship_NameEn ON dbo.tblEmployeeFamilyRelationship (efrNameEn);
CREATE NONCLUSTERED INDEX IX_tblEmployeeFamilyRelationship_Dis ON dbo.tblEmployeeFamilyRelationship (efrDis);
-- ================================================================================================
-- 📄 Table: tblEmployeeFamily, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeFamily(
    efmID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (efmID ASC),
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID), 
    fkefrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployeeFamilyRelationship(efrID), 
    efmNameAr NVARCHAR(200) NOT NULL, 
    efmNameEn NVARCHAR(200) NULL,
    fkNatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblNationality(NatID),
    efmBirthDate DATE NULL, 
    efmGender NVARCHAR(1) NULL, 
    efmIsDependent BIT NOT NULL DEFAULT(1),
    efmDis BIT NOT NULL DEFAULT(0),
    efmUsrIns INT NULL,
    efmTimIns DATETIME NULL DEFAULT(GETDATE()),
    efmUsrUpd INT NULL,
    efmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployeeFamily_Employee ON dbo.tblEmployeeFamily(fkempID);
-- ================================================================================================
-- 📄 Table: tblEmployeeEmergencyContact, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeEmergencyContact(
    eecID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (eecID ASC),
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID), 
    eecName NVARCHAR(200) NOT NULL, 
    eecRelationship NVARCHAR(100) NULL, 
    eecMobile NVARCHAR(50) NULL, 
    eecPhone NVARCHAR(50) NULL, 
    eecAddress NVARCHAR(300) NULL,
    eecIsPrimary BIT NOT NULL DEFAULT(0),
    eecDis BIT NOT NULL DEFAULT(0),
    eecUsrIns INT NULL,
    eecTimIns DATETIME NULL DEFAULT(GETDATE()),
    eecUsrUpd INT NULL,
    eecTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblEmployeeEmergencyContact_Employee ON dbo.tblEmployeeEmergencyContact (fkempID);
CREATE NONCLUSTERED INDEX IX_tblEmployeeEmergencyContact_IsPrimary ON dbo.tblEmployeeEmergencyContact (eecIsPrimary);
CREATE NONCLUSTERED INDEX IX_tblEmployeeEmergencyContact_Name ON dbo.tblEmployeeEmergencyContact (eecName);
-- ================================================================================================
-- 📄 Table: tblEmployeeQualification, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeQualification(
    eqlID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (eqlID ASC),
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID), 
    eqlQualificationType NVARCHAR(100) NOT NULL, 
    eqlInstitution NVARCHAR(200) NULL, 
    eqlSpecialization NVARCHAR(200) NULL, 
    eqlStartDate DATE NULL, 
    eqlEndDate DATE NULL, 
    eqlCertificateNo NVARCHAR(100) NULL,
    eqlDis BIT NOT NULL DEFAULT(0),
    eqlUsrIns INT NULL,
    eqlTimIns DATETIME NULL DEFAULT(GETDATE()),
    eqlUsrUpd INT NULL,
    eqlTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployeeQualification_Employee ON dbo.tblEmployeeQualification(fkempID);
-- ================================================================================================
-- 📄 Table: tblEmployeeBankAccount, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeBankAccount(
    ebaID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ebaID ASC),
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID), 
    ebaBankName NVARCHAR(200) NULL, 
    ebaAccountNo NVARCHAR(100) NULL, 
    ebaIBAN NVARCHAR(100) NULL, 
    ebaIsPrimary BIT NOT NULL DEFAULT(1),
    ebaDis BIT NOT NULL DEFAULT(0),
    ebaUsrIns INT NULL,
    ebaTimIns DATETIME NULL DEFAULT(GETDATE()),
    ebaUsrUpd INT NULL,
    ebaTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX UX_tblEmployeeBankAccount_IBAN ON dbo.tblEmployeeBankAccount(ebaIBAN) WHERE ebaIBAN IS NOT NULL;
-- ================================================================================================
-- 📄 Table: tblEmployeeDocument, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeDocument(
    edcID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (edcID ASC),
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID), 
    edcDocType NVARCHAR(100) NOT NULL, 
    edcDocNumber NVARCHAR(100) NULL, 
    edcIssueDate DATE NULL, 
    edcExpiryDate DATE NULL, 
    edcFileRef NVARCHAR(500) NULL, 
    edcNotes NVARCHAR(500) NULL,
    edcDis BIT NOT NULL DEFAULT(0),
    edcUsrIns INT NULL,
    edcTimIns DATETIME NULL DEFAULT(GETDATE()),
    edcUsrUpd INT NULL,
    edcTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployeeDocument_Employee ON dbo.tblEmployeeDocument(fkempID);
-- ================================================================================================
-- 📄 Table: tblHISProvider, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblHISProvider
(
    hprID               INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (hprID ASC),
    hprCode             NVARCHAR(30) NOT NULL UNIQUE,
    hprName             NVARCHAR(200) NOT NULL,
    hprNameAr           NVARCHAR(200) NULL,
    hprProviderType     NVARCHAR(30) NOT NULL CHECK (hprProviderType IN ('PHYSICIAN','DENTIST','NURSE','TECHNICIAN','THERAPIST','PHARMACIST','OTHER')),
    hprLicenseNo        NVARCHAR(100) NULL,
    hprSpecialty        NVARCHAR(150) NULL,
    fkdptID             INT NULL FOREIGN KEY REFERENCES dbo.tblDepartment(dptID),
    hprPhone            NVARCHAR(30) NULL,
    hprEmail            NVARCHAR(254) NULL,
    hprIsActive         BIT NOT NULL CONSTRAINT DF_tblHISProvider_IsActive DEFAULT (1),
    hprCreatedAt        DATETIME2(0) NOT NULL CONSTRAINT DF_tblHISProvider_CreatedAt DEFAULT (SYSDATETIME()),
    hprUpdatedAt        DATETIME2(0) NULL,
    hprDis BIT NOT NULL DEFAULT(0),
    hprUsrIns INT NULL,
    hprTimIns DATETIME NULL DEFAULT(GETDATE()),
    hprUsrUpd INT NULL,
    hprTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 Table: tblRCMPayer, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRCMPayer
(
    payID               INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (payID ASC),
    payCode             NVARCHAR(30) NOT NULL UNIQUE,
    payNameAr           NVARCHAR(200) NOT NULL,
    payNameEn           NVARCHAR(200) NULL,
    payType             NVARCHAR(30) NOT NULL CHECK(payType IN ('INSURANCE','TPA','CORPORATE','GOVERNMENT','SELF_PAY','OTHER')),
    payTaxNumber        NVARCHAR(50) NULL,
    payLicenseNo        NVARCHAR(100) NULL,
    payCRNumber NVARCHAR(50) NOT NULL,
    payBuildingNumber NVARCHAR(20) NOT NULL,
    payStreetName NVARCHAR(200) NOT NULL,
    payDistrict NVARCHAR(200) NOT NULL,
    fkCtyID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCity(CtyID),
    insAdditionalNumber NVARCHAR(20) NULL,
    insPostalCode NVARCHAR(20) NOT NULL,
    insUnitNumber NVARCHAR(20) NULL,
    payPhone            NVARCHAR(30) NULL,
    payEmail            NVARCHAR(254) NULL,
    payAddress          NVARCHAR(500) NULL,
    payIsActive         BIT NOT NULL DEFAULT (1),
    payCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    payContactPerson NVARCHAR(200) NULL,
    payStatus TINYINT NOT NULL DEFAULT(0),
    payDis BIT NOT NULL DEFAULT(0),
    payUsrIns INT NULL,
    payTimIns DATETIME NULL  DEFAULT(GETDATE()),
    payUsrUpd INT NULL,
    payTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblRCMPayer_IsActive ON dbo.tblRCMPayer (payIsActive);
CREATE NONCLUSTERED INDEX IX_tblRCMPayer_NameAr ON dbo.tblRCMPayer (payNameAr);
CREATE NONCLUSTERED INDEX IX_tblRCMPayer_NameEn ON dbo.tblRCMPayer (payNameEn);
-- ================================================================================================
-- 📄 Table: tblInsuranceProvider, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblInsuranceProvider(
    insID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (insID ASC),
    fkpayID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblRCMPayer(payID),
    insCode NVARCHAR(50) NOT NULL UNIQUE,
    insNameAr NVARCHAR(200) NOT NULL,
    insDis BIT NOT NULL DEFAULT(0),
    insUsrIns INT NULL,
    insTimIns DATETIME NULL  DEFAULT(GETDATE()),
    insUsrUpd INT NULL,
    insTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblInsuranceProvider_NameAr ON dbo.tblInsuranceProvider (insNameAr);
-- ================================================================================================
-- 📄 TABLE: tblInsuranceClasses, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblInsuranceClasses(
    ClssID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (ClssID ASC),
    ClssName NVARCHAR(10) NOT NULL,
    ClssDescription NVARCHAR(200) NULL,
    ClssDis BIT NOT NULL DEFAULT(0),
    ClssUsrIns INT NULL,
    ClssTimIns DATETIME NULL  DEFAULT(GETDATE()),
    ClssUsrUpd INT NULL,
    ClssTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblInsurancePolicies, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblInsurancePolicies(
    insPID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (insPID ASC),
    insPPolicyNumber NVARCHAR(100) NOT NULL UNIQUE,
    fkinsID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceProvider(insID),
    fkClssID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceClasses(ClssID),
    insPStartDate DATE NOT NULL,
    insPEndDate DATE NOT NULL,
    insPContractNotes NVARCHAR(500) NULL,
    insPSchemaCode NVARCHAR(5) NULL,
    insPNphiesPolicyCode NVARCHAR(50) NULL,
    insPNphiesStatus NVARCHAR(50) NULL,
    insPNphiesLastSync DATETIME NULL,
    insPDis BIT NOT NULL DEFAULT(0),
    insPUsrIns INT NULL,
    insPTimIns DATETIME NULL  DEFAULT(GETDATE()),
    insPUsrUpd INT NULL,
    insPTimUpd DATETIME NULL  DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblPolicyTerms, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPolicyTerms(
    TrmID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (TrmID ASC),
    fkpayID   INT NOT NULL FOREIGN KEY (fkpayID) REFERENCES dbo.tblRCMPayer(payID),
    fkinsPID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsurancePolicies(insPID),
    TrmServiceType NVARCHAR(100) NOT NULL,
    TrmCoPaymentPercent DECIMAL(5,2) NULL,
    TrmMaxCoPaymentAmount DECIMAL(18,2) NULL,
    TrmNotes NVARCHAR(500) NULL,
    TrmIsActive         BIT NOT NULL DEFAULT (1),
    TrmDis BIT NOT NULL DEFAULT(0),
    TrmUsrIns INT NULL,
    TrmTimIns DATETIME NULL DEFAULT(GETDATE()),
    TrmUsrUpd INT NULL,
    TrmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblPolicyDepartmentLimits, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPolicyDepartmentLimits(
    pdlmID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (pdlmID ASC),
    pdlmCode NVARCHAR(40) NOT NULL UNIQUE,
    pdlmName NVARCHAR(200) NOT NULL,
    pdlmCoverageType NVARCHAR(30) NOT NULL CHECK(pdlmCoverageType IN ('INPATIENT','OUTPATIENT','DENTAL','OPTICAL','MATERNITY','COMPREHENSIVE','OTHER')),
    fkinsPID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsurancePolicies(insPID),
    fkpayID   INT NOT NULL FOREIGN KEY (fkpayID) REFERENCES dbo.tblRCMPayer(payID),
    fkdptID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDepartment(dptID),
    fkTrmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPolicyTerms(TrmID),      
    pdlmCoPaymentPercent DECIMAL(5,2) NULL,
    pdlmMaxCoPaymentAmount DECIMAL(18,2) NULL,
    pdlmApprovalThreshold DECIMAL(18,2) NULL,
    pdlmCopayRate DECIMAL(7,4) NOT NULL DEFAULT (0) CHECK (pdlmCopayRate BETWEEN 0 AND 100),
    pdlmDeductible DECIMAL(19,4) NOT NULL DEFAULT (0) CHECK (pdlmDeductible >= 0),  
    pdlmAnnualLimit DECIMAL(19,4) NULL CHECK(pdlmAnnualLimit IS NULL OR pdlmAnnualLimit >= 0),
    pdlmEffectiveFrom DATE NULL,
    pdlmEffectiveTo DATE NULL,
    pdlmDis BIT NOT NULL DEFAULT(0),
    pdlmUsrIns INT NULL,
    pdlmTimIns DATETIME NULL DEFAULT(GETDATE()),
    pdlmUsrUpd INT NULL,
    pdlmTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblPolicyDepartmentLimits_Dates CHECK(pdlmEffectiveTo IS NULL OR pdlmEffectiveFrom IS NULL OR pdlmEffectiveTo >= pdlmEffectiveFrom)
);
-- ================================================================================================
-- 📂 ITEMS ANS SERVICES MODULE
-- Author:		<Eng.Moamen Khedr>
-- Create date: <18/10/2026>
-- Description:	-- AYSERDB is the central database for the Ayser INTegrated Business Management System, designed to support an INTegrated ERP + HIS + CRM platform.
-- The database provides the core data architecture for managing:
-- Products, Items, Warehouses and Stock Transactions
-- Description:	AYSERDB is INTended to be the master/core database architecture of the Ayser platform. 
-- The database structure will be developed in a modular manner, maINTaining clear relationships between master data, 
-- transactional data, accounting data, healthcare data, and system/security data.
-- The initial database design will prioritize data INTegrity, scalability, maINTainability, security, auditability, 
-- and modular expansion, while preserving the logical clarity of the existing SQL Server architecture during the transition
-- and redesign toward Oracle Database.
-- Database Name: AYSERDB
-- System: Ayser
-- Architecture: ERP + HIS + CRM
-- Database Role: Core / Master Database
-- ================================================================================================
-- 📄 TABLE: tblItemTypes, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemTypes(
    ItmTID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (itmTID ASC),
    ItmTName NVARCHAR(100) NOT NULL,
    ItmTDescription NVARCHAR(255) NULL,
    ItmTDis BIT NOT NULL DEFAULT(0),
    ItmTUsrIns INT NULL,
    ItmTTimIns DATETIME NULL DEFAULT(GETDATE()),
    ItmTUsrUpd INT NULL,
    ItmTTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX IX_tblItemTypes_Name ON dbo.tblItemTypes(ItmTName);
-- ================================================================================================
-- 📄 TABLE: tblItemCategories, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemCategories (
    itmCID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (itmCID ASC),
    ParentitmCID INT NULL FOREIGN KEY REFERENCES dbo.tblItemCategories(itmCID),
    itmCCode NVARCHAR(50) NULL UNIQUE,
    itmCNameAr NVARCHAR(200) NOT NULL,
    itmCNameEn NVARCHAR(200) NULL,
    itmCDescription NVARCHAR(255) NULL,
    itmCIsActive BIT DEFAULT 1,
    itmCIDDis BIT NOT NULL DEFAULT(0),
    itmCIDeUsrIns INT NULL,
    itmCIDTimIns DATETIME NULL DEFAULT(GETDATE()),
    itmCIDUsrUpd INT NULL,
    itmCIDTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblItemCategories_NameAr ON dbo.tblItemCategories(itmCNameAr);
CREATE NONCLUSTERED INDEX IX_tblItemCategories_IsActive ON dbo.tblItemCategories(itmCIsActive);
CREATE NONCLUSTERED INDEX IX_tblItemCategories_NameEn ON dbo.tblItemCategories (itmCNameEn);
CREATE NONCLUSTERED INDEX IX_tblItemCategories_Active_NameAr ON dbo.tblItemCategories (itmCIsActive, itmCNameAr);
-- ================================================================================================
-- 📄 TABLE: tblItemBrands, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemBrands(
    BrndID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (BrndID ASC),
    BrndName NVARCHAR(150) NOT NULL,
    BrndStatus BIT NOT NULL DEFAULT(0),
    BrndNotes NVARCHAR(255) NULL,
    BrndDis BIT NOT NULL DEFAULT(0),
    BrndUsrIns INT NULL,
    BrndTimIns DATETIME NULL DEFAULT(GETDATE()),
    BrndUsrUpd INT NULL,
    BrndTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX IX_tblItemBrands_Name ON dbo.tblItemBrands(BrndName);
CREATE INDEX IX_tblItemBrands_Status ON dbo.tblItemBrands(BrndStatus);
-- ================================================================================================
-- 📄 TABLE: tblItems, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItems(
    ItmID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (itmID ASC),
    ItmNo INT NULL,
    ItmCode NVARCHAR(50) NULL UNIQUE,
    ItmNameAr NVARCHAR(500) NOT NULL,
    ItmNameEn NVARCHAR(500) NULL,
    fkItmTID INT NOT NULL FOREIGN KEY REFERENCES tblItemTypes(ItmTID),
    fkMunID INT NULL FOREIGN KEY REFERENCES tblMeasureUnits(MunID),
    fkitmCID INT NULL FOREIGN KEY REFERENCES dbo.tblItemCategories(itmCID),
    ItmCategory NVARCHAR(50) CHECK(ItmCategory IN('CONSULTATION','PROCEDURE','LAB','RADIOLOGY','PHARMACY','ROOM','BED','SURGERY','THERAPY','SUPPLY','OTHER')),
    IZtcConrice DECIMAL(18,2) NULL DEFAULT (0) CHECK (IZtcConrice >= 0),
    ItmCost DECIMAL(18,2) NULL,
    ItmTaxRate DECIMAL(7,4) NOT NULL DEFAULT (0) CHECK (ItmTaxRate BETWEEN 0 AND 100),
    ItmExpiryDate DATE NULL,
    ItmWarrantyPeriod INT NULL,
    ItmNotes NVARCHAR(255) NULL,
    ItmIsActive BIT NOT NULL DEFAULT (1),
    ItmIsBillable       BIT NOT NULL DEFAULT (1),
    ItmCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    ItmNphiesServiceCode NVARCHAR(50) NULL,
    ItmNphiesCategory NVARCHAR(100) NULL,
    ItmNphiesLastSync DATETIME NULL,
    ItmDis BIT NOT NULL DEFAULT(0),
    ItmUsrIns INT NULL,
    ItmTimIns DATETIME NULL DEFAULT(GETDATE()),
    ItmUsrUpd INT NULL,
    ItmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblItems_NameAr ON dbo.tblItems(ItmNameAr);
CREATE INDEX IX_tblItems_Code ON dbo.tblItems(ItmCode);
CREATE INDEX IX_tblItems_IsActive ON dbo.tblItems(ItmIsActive);
CREATE INDEX IX_tblItems_CategoryID ON dbo.tblItems(fkitmCID);
-- ================================================================================================
-- 📄 TABLE: tblItemUnits, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemUnits (
    ItmUID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (ItmUID ASC),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkMunID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblMeasureUnits(MunID),
    ItmULevel INT NULL CHECK (ItmULevel >= 0),
    ItmUConversionFactor DECIMAL(18,4) NULL CHECK (ItmUConversionFactor > 0),
    ItmUBarcode NVARCHAR(100) NULL UNIQUE,
    ItmUPrice DECIMAL(18,2) NULL CHECK (ItmUPrice >= 0),
    ItmUSalePrice DECIMAL(18,2) NULL CHECK (ItmUSalePrice >= 0),
    ItmUMinSalePrice DECIMAL(18,2) NULL CHECK (ItmUMinSalePrice >= 0),
    ItmURetailPrice DECIMAL(18,2) NULL CHECK (ItmURetailPrice >= 0),
    ItmUBatchPrice DECIMAL(18,2) NULL CHECK (ItmUBatchPrice >= 0),
    ItmUIsDefault BIT DEFAULT 0,
    ItmUDis BIT NOT NULL DEFAULT(0),
    ItmUUsrIns INT NULL,
    ItmUTimIns DATETIME NULL DEFAULT(GETDATE()),
    ItmUUsrUpd INT NULL,
    ItmUTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblItemUnits_ItemID ON dbo.tblItemUnits(fkItmID);
CREATE INDEX IX_tblItemUnits_UnitID ON dbo.tblItemUnits(fkMunID);
CREATE INDEX IX_tblItemUnits_IsDefault ON dbo.tblItemUnits(ItmUIsDefault);
-- ================================================================================================
-- 📄 TABLE: tblItemVariant, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemVariant(
    itmvrID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (itmvrID ASC),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    itmvrSKU NVARCHAR(100) NULL UNIQUE,
    itmvrBarcode NVARCHAR(100) NULL,
    itmvrColor NVARCHAR(100) NULL,
    itmvrSize NVARCHAR(100) NULL,
    itmvrModel NVARCHAR(100) NULL,
    itmvrBrand NVARCHAR(100) NULL,
    itmvrAttributes NVARCHAR(MAX) NULL,
    itmvrCost DECIMAL(18,4) NULL,
    itmvrPrice DECIMAL(18,4) NULL,
    itmvrIsActive BIT NOT NULL DEFAULT(1),
    itmvrDis BIT NOT NULL DEFAULT(0),
    itmvrUsrIns INT NULL,
    itmvrTimIns DATETIME NULL DEFAULT(GETDATE()),
    itmvrUsrUpd INT NULL,
    itmvrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblItemVariant_ItemID ON dbo.tblItemVariant (itmvrID);
CREATE NONCLUSTERED INDEX IX_tblItemVariant_Barcode ON dbo.tblItemVariant (itmvrBarcode);
CREATE NONCLUSTERED INDEX IX_tblItemVariant_Color ON dbo.tblItemVariant (itmvrColor);
CREATE NONCLUSTERED INDEX IX_tblItemVariant_Size ON dbo.tblItemVariant (itmvrSize);
CREATE NONCLUSTERED INDEX IX_tblItemVariant_Model ON dbo.tblItemVariant (itmvrModel);
CREATE NONCLUSTERED INDEX IX_tblItemVariant_Brand ON dbo.tblItemVariant (itmvrBrand);
CREATE NONCLUSTERED INDEX IX_tblItemVariant_IsActive ON dbo.tblItemVariant (itmvrIsActive);
CREATE NONCLUSTERED INDEX IX_tblItemVariant_Item_Active ON dbo.tblItemVariant (fkItmID, itmvrIsActive);
CREATE NONCLUSTERED INDEX IX_tblItemVariant_Item_Barcode ON dbo.tblItemVariant (fkItmID, itmvrBarcode);
-- ================================================================================================
-- 📄 TABLE: tblItemBatch, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemBatch(
    batID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (batID ASC),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    batBatchNo NVARCHAR(100) NOT NULL UNIQUE,
    batLotNo NVARCHAR(100) NULL ,
    batManufactureDate DATE NULL,
    batExpiryDate DATE NULL ,
    fkStrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    batQty DECIMAL(18,3) NOT NULL DEFAULT(0),
    batCost DECIMAL(18,4) NULL,
    batIsActive BIT NOT NULL DEFAULT(1),
    batDis BIT NOT NULL DEFAULT(0),
    batUsrIns INT NULL,
    batTimIns DATETIME NULL DEFAULT(GETDATE()),
    batUsrUpd INT NULL,
    batTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblItemBatch_EXDATE CHECK (batExpiryDate IS NULL OR batManufactureDate IS NULL OR batExpiryDate >= batManufactureDate)
);
CREATE NONCLUSTERED INDEX IX_tblItemBatch_ItemID ON dbo.tblItemBatch (fkItmID);
CREATE NONCLUSTERED INDEX IX_tblItemBatch_StoreID ON dbo.tblItemBatch (fkStrID);
CREATE NONCLUSTERED INDEX IX_tblItemBatch_BatchNo ON dbo.tblItemBatch (batBatchNo);
CREATE NONCLUSTERED INDEX IX_tblItemBatch_LotNo ON dbo.tblItemBatch (batLotNo);
CREATE NONCLUSTERED INDEX IX_tblItemBatch_ManufactureDate ON dbo.tblItemBatch (batManufactureDate);
CREATE NONCLUSTERED INDEX IX_tblItemBatch_ExpiryDate ON dbo.tblItemBatch (batExpiryDate);
CREATE NONCLUSTERED INDEX IX_tblItemBatch_IsActive ON dbo.tblItemBatch (batIsActive);
CREATE NONCLUSTERED INDEX IX_tblItemBatch_Store_Expiry ON dbo.tblItemBatch (fkStrID, batExpiryDate);
CREATE NONCLUSTERED INDEX IX_tblItemBatch_Item_Active ON dbo.tblItemBatch (fkItmID, batIsActive);
-- ================================================================================================
-- 📄 TABLE: tblItemSerial, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemSerial(
    serID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (serID ASC) ,
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkitmvrID INT NULL FOREIGN KEY REFERENCES dbo.tblItemVariant(itmvrID),
    serSerialNo NVARCHAR(150) NOT NULL UNIQUE,
    serIMEI1 NVARCHAR(50) NULL UNIQUE,
    serIMEI2 NVARCHAR(50) NULL,
    fkStrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkCusID INT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    serStatus TINYINT NOT NULL DEFAULT(0),
    serPurchaseDate DATE NULL,
    serSaleDate DATE NULL,
    serWarrantyEndDate DATE NULL,
    serDis BIT NOT NULL DEFAULT(0),
    serUsrIns INT NULL,
    serTimIns DATETIME NULL DEFAULT(GETDATE()),
    serUsrUpd INT NULL,
    serTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblItemSerial_ItemID ON dbo.tblItemSerial (fkItmID);
CREATE NONCLUSTERED INDEX IX_tblItemSerial_VariantID ON dbo.tblItemSerial (fkitmvrID);
CREATE NONCLUSTERED INDEX IX_tblItemSerial_StoreID ON dbo.tblItemSerial (fkStrID);
CREATE NONCLUSTERED INDEX IX_tblItemSerial_Status ON dbo.tblItemSerial (serStatus);
CREATE NONCLUSTERED INDEX IX_tblItemSerial_PurchaseDate ON dbo.tblItemSerial (serPurchaseDate);
CREATE NONCLUSTERED INDEX IX_tblItemSerial_SaleDate ON dbo.tblItemSerial (serSaleDate);
CREATE NONCLUSTERED INDEX IX_tblItemSerial_WarrantyEndDate ON dbo.tblItemSerial (serWarrantyEndDate);
CREATE NONCLUSTERED INDEX IX_tblItemSerial_CustomerID ON dbo.tblItemSerial (fkCusID);
CREATE NONCLUSTERED INDEX IX_tblItemSerial_Item_Status ON dbo.tblItemSerial (fkItmID, serStatus);
CREATE NONCLUSTERED INDEX IX_tblItemSerial_Store_Status ON dbo.tblItemSerial (fkStrID, serStatus);
-- ================================================================================================
-- 📄 TABLE: tblItemPricePlans, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemPricePlans(
    itppID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (itppID ASC),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkItmUID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItemUnits(ItmUID),
    itppPriceValue DECIMAL(18,2) NOT NULL,
    itppToPriceValue DECIMAL(18,2) NULL,
    itppDiscountPercentage FLOAT NULL,
    itppPriceLevel TINYINT NULL,
    fkPSTID INT NULL FOREIGN KEY REFERENCES dbo.tblPriceSystemType(PSTID),
    fkStrId INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    itppDis BIT NOT NULL DEFAULT(0),
    itppUsrIns INT NULL,
    itppTimIns DATETIME NULL DEFAULT(GETDATE()),
    itppUsrUpd INT NULL,
    itppTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblItemPricePlans_ItemID ON dbo.tblItemPricePlans(fkItmID);
CREATE INDEX IX_tblItemPricePlans_UnitID ON dbo.tblItemPricePlans(fkItmUID);
CREATE INDEX IX_tblItemPricePlans_SystemID ON dbo.tblItemPricePlans(fkStrId);
-- ================================================================================================
-- 📄 TABLE: tblItemPricing, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemPricing (
    iZtcConrID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (iZtcConrID ASC),
    fkItmUID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItemUnits(ItmUID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkitppID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItemPricePlans(itppID),
    iZtcConrCashPrice DECIMAL(18,2) NOT NULL,
    iZtcConrSalePrice DECIMAL(18,2) NULL,
    iZtcConrMinSalePrice DECIMAL(18,2) NULL,
    iZtcConrRetailPrice DECIMAL(18,2) NULL,
    iZtcConrBatchPrice DECIMAL(18,2) NULL,
	iZtcConrBarcode1 nvarchar(30) NULL,
	iZtcConrBarcode2 nvarchar(30) NULL,
	iZtcConrBarcode3 nvarchar(30) NULL,
	iZtcConrConversion decimal(9, 4) NULL,
	iZtcConrDefault decimal(9, 4) NULL,
	iZtcConrWeight bit NOT NULL,
    fkStrId INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
	iZtcConrStatus tinyint NOT NULL,
	iZtcConrManufacture bit NOT NULL,
	iZtcConrConversionWithCondition decimal(9, 4) NULL,
    iZtcConrDis BIT NOT NULL DEFAULT(0),
    iZtcConrUsrIns INT NULL,
    iZtcConrTimIns DATETIME NULL DEFAULT(GETDATE()),
    iZtcConrUsrUpd INT NULL,
    iZtcConrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblItemPricing_ItemUnitID ON dbo.tblItemPricing(fkItmUID);
-- ================================================================================================
-- 📄 TABLE: tblPrdPriceQuan, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemPricQuantity(
	prId int IDENTITY(1,1) NOT FOR REPLICATION NOT NULL PRIMARY KEY CLUSTERED (prId ASC),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
	pr1 decimal(10, 3) NOT NULL,
	pr2 decimal(10, 3) NOT NULL,
	pr3 decimal(10, 3) NOT NULL,
	prQuantity1 float NOT NULL,
	prQuantity2 float NOT NULL,
	prQuantity3 float NOT NULL,
    fkStrId INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
	prStatus bit NOT NULL,
    PrDis BIT NOT NULL DEFAULT(0),
    PrUsrIns INT NULL,
    PrTimIns DATETIME NULL DEFAULT(GETDATE()),
    PrUsrUpd INT NULL,
    PrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblItemCosts, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemCosts(
    CostID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CostID ASC),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkItmUID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItemUnits(ItmUID),
    CostLastCost DECIMAL(18,2) NULL,
    CostPreviousCost DECIMAL(18,2) NULL,
    CostAverageCost DECIMAL(18,2) NULL,
    CostStandardCost DECIMAL(18,2) NULL,
    CostDis BIT NOT NULL DEFAULT(0),
    CostUsrIns INT NULL,
    CostTimIns DATETIME NULL DEFAULT(GETDATE()),
    CostUsrUpd INT NULL,
    CostTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblItemCosts_ItemID ON dbo.tblItemCosts(fkItmID);
-- ================================================================================================
-- 📄 TABLE: tblItemComponents, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemComponents (
    itmComID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (itmComID ASC),
    fkParentItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkCompItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    itmComQuantity DECIMAL(18,3) NOT NULL,
    fkItmUID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItemUnits(ItmUID),
    itmComDis BIT NOT NULL DEFAULT(0),
    itmComUsrIns INT NULL,
    itmComTimIns DATETIME NULL DEFAULT(GETDATE()),
    itmComUsrUpd INT NULL,
    itmComTimUpd DATETIME NULL DEFAULT(GETDATE()) 
);
CREATE INDEX IX_tblItemComponents_ParentItemID ON dbo.tblItemComponents(fkParentItmID);
CREATE INDEX IX_tblItemComponents_ComponentItemID ON dbo.tblItemComponents(fkCompItmID);
-- ================================================================================================
-- 📄 TABLE: tblItemMaterials, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemMaterials(
	itmMatid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (itmMatid ASC),
	itmComID int NULL,
	itmMatquan float NULL,
    itmMatDis BIT NOT NULL DEFAULT(0),
    itmMatUsrIns INT NULL,
    itmMatTimIns DATETIME NULL DEFAULT(GETDATE()),
    itmMatUsrUpd INT NULL,
    itmMatTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblItemBarcodes, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemBarcodes (
    ItmBrID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ItmBrID ASC),
    fkItmUID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItemUnits(ItmUID),
    ItmBrBarcode NVARCHAR(50) NOT NULL UNIQUE,
    fkStrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    ItmBrIsActive BIT DEFAULT 1,
    ItmBrDis BIT NOT NULL DEFAULT(0),
    ItmBrUsrIns INT NULL,
    ItmBrTimIns DATETIME NULL DEFAULT(GETDATE()),
    ItmBrUsrUpd INT NULL,
    ItmBrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblItemBarcodes_ItemUnitID ON dbo.tblItemBarcodes(fkItmUID);
CREATE INDEX IX_tblItemBarcodes_BranchID ON dbo.tblItemBarcodes(fkStrID);
-- ================================================================================================
-- 📄 TABLE: tblItemLevels, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemLevels(
	itmLvlID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (itmLvlID ASC),
	itmLvlCodeAr nvarchar(50) NULL,
	itmLvlCodeEn nvarchar(50) NULL,
	itmLvlNameAr nvarchar(50) NULL,
	itmLvlNameEn nvarchar(50) NULL,
    itmLvlDis BIT NOT NULL DEFAULT(0),
    itmLvlUsrIns INT NULL,
    itmLvlTimIns DATETIME NULL DEFAULT(GETDATE()),
    itmLvlUsrUpd INT NULL,
    itmLvlTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblBarcodeTemplateMapping, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBarcodeTemplateMapping (
    btmID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (btmID ASC),
    fkItmBrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItemBarcodes(ItmBrID),
    fkBctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblBarcodeTemplates(BctID),
    btmIsDefault BIT DEFAULT 0,
    btmeDis BIT NOT NULL DEFAULT(0),
    btmUsrIns INT NULL,
    btmTimIns DATETIME NULL DEFAULT(GETDATE()),
    btmUsrUpd INT NULL,
    btmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblBarcodeTemplateMapping_ItemBarcodeID ON dbo.tblBarcodeTemplateMapping(fkItmBrID);
CREATE INDEX IX_tblBarcodeTemplateMapping_TemplateID ON dbo.tblBarcodeTemplateMapping(fkBctID);
-- ================================================================================================
-- 📄 TABLE: tblItemService, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemService(
    srvID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (srvID ASC),
    fkitmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID) UNIQUE,
    srvDurationMinutes INT NULL CHECK (srvDurationMinutes IS NULL OR srvDurationMinutes > 0),
    srvCost DECIMAL(18,4) NOT NULL DEFAULT(0),
    srvCommissionRate DECIMAL(9,4) NULL CHECK (srvCommissionRate IS NULL OR srvCommissionRate BETWEEN 0 AND 100),
    srvIsAppointmentRequired BIT NOT NULL DEFAULT(0),
    srvIsConsumable BIT NOT NULL DEFAULT(0),
    srvIsActive BIT NOT NULL DEFAULT(1),
    srvDis BIT NOT NULL DEFAULT(0),
    srvUsrIns INT NULL,
    srvTimIns DATETIME NULL DEFAULT(GETDATE()),
    srvUsrUpd INT NULL,
    srvTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblItemService_IsActive ON dbo.tblItemService (srvIsActive);
CREATE NONCLUSTERED INDEX IX_tblItemService_AppointmentRequired ON dbo.tblItemService (srvIsAppointmentRequired);
CREATE NONCLUSTERED INDEX IX_tblItemService_Consumable ON dbo.tblItemService (srvIsConsumable);
CREATE NONCLUSTERED INDEX IX_tblItemService_Duration ON dbo.tblItemService (srvDurationMinutes);
CREATE NONCLUSTERED INDEX IX_tblItemService_Active_Appointment ON dbo.tblItemService (srvIsActive, srvIsAppointmentRequired);
-- ================================================================================================
-- 📄 TABLE: tblOfferType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblOfferType(
    OffTID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (OffTID ASC),
    OffTName NVARCHAR(200) NOT NULL,
    OffTDescription NVARCHAR(255) NULL,
    OffTIsActive BIT NOT NULL DEFAULT 1,
    OffTDis BIT NOT NULL DEFAULT(0),
    OffTUsrIns INT NULL,
    OffTTimIns DATETIME NULL DEFAULT(GETDATE()),
    OffTUsrUpd INT NULL,
    OffTTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX IX_tblOfferType_Name ON dbo.tblOfferType(OffTName);
CREATE INDEX IX_tblOfferType_IsActive ON dbo.tblOfferType(OffTIsActive);
-- ================================================================================================
-- 📄 TABLE: tblItemOffers, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemOffers(
    OffID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (OffID ASC),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkItmUID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItemUnits(ItmUID),
    fkOffTID INT NULL FOREIGN KEY REFERENCES dbo.tblOfferType(OffTID),
    OffQuantity FLOAT NULL,
    OffPrice DECIMAL(18,2) NULL,
    OffDiscount DECIMAL(18,2) NULL,
    OffStartDate DATETIME NULL,
    OffEndDate DATETIME NULL,
    OffNotes NVARCHAR(255) NULL,
    OffDis BIT NOT NULL DEFAULT(0),
    OffUsrIns INT NULL,
    OffTimIns DATETIME NULL DEFAULT(GETDATE()),
    OffUsrUpd INT NULL,
    OffTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblItemOffers_ItemID ON dbo.tblItemOffers(fkItmID);
CREATE INDEX IX_tblItemOffers_OfferTypeID ON dbo.tblItemOffers(fkOffTID);
-- ================================================================================================
-- 📄 TABLE: tblOfferBonus, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblOfferBonus(
    OffBnID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (OffBnID ASC),
    fkOffID INT NULL FOREIGN KEY REFERENCES dbo.tblItemOffers(OffID),
    fkItmID INT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkItmUID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItemUnits(ItmUID),
    OffBQuantity FLOAT NULL,
    OffBDis BIT NOT NULL DEFAULT(0),
    OffBUsrIns INT NULL,
    OffBTimIns DATETIME NULL DEFAULT(GETDATE()),
    OffBUsrUpd INT NULL,
    OffBTimUpd DATETIME NULL DEFAULT(GETDATE())        
);
CREATE NONCLUSTERED INDEX IX_OfferBonus_OfferID ON dbo.tblOfferBonus (fkOffID);
CREATE NONCLUSTERED INDEX IX_OfferBonus_ItemID ON dbo.tblOfferBonus (fkItmID);
CREATE NONCLUSTERED INDEX IX_OfferBonus_MeasureUnitID ON dbo.tblOfferBonus (fkItmUID);
CREATE NONCLUSTERED INDEX IX_OfferBonus_Dis ON dbo.tblOfferBonus (OffBDis);
CREATE NONCLUSTERED INDEX IX_OfferBonus_Offer_Item ON dbo.tblOfferBonus (fkOffID, fkItmID);
-- ================================================================================================
-- 📄 TABLE: tblItemManufacturing, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemManufacturing(
    mfgID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (mfgID ASC),
    fkitmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID) UNIQUE,
    mfgBatchSize DECIMAL(18,3) NOT NULL DEFAULT(1) CHECK (mfgBatchSize > 0),
    mfgWasteRate DECIMAL(9,4) NOT NULL DEFAULT(0) CHECK (mfgWasteRate BETWEEN 0 AND 100),
    fkItmUID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItemUnits(ItmUID),
    mfgIsActive BIT NOT NULL DEFAULT(1),
    mfgRuleDis BIT NOT NULL DEFAULT(0),
    mfgRuleUsrIns INT NULL,
    mfgRuleTimIns DATETIME NULL DEFAULT(GETDATE()),
    mfgRuleUsrUpd INT NULL,
    mfgRuleTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblItemManufacturing_ProductionUnitID ON dbo.tblItemManufacturing (fkItmUID);
CREATE NONCLUSTERED INDEX IX_tblItemManufacturing_IsActive ON dbo.tblItemManufacturing (mfgIsActive);
CREATE NONCLUSTERED INDEX IX_tblItemManufacturing_Active_ProductionUnit ON dbo.tblItemManufacturing (mfgIsActive, fkItmUID);
CREATE NONCLUSTERED INDEX IX_tblItemManufacturing_Dis ON dbo.tblItemManufacturing (mfgRuleDis);
-- ================================================================================================
-- 📄 TABLE: tblManufacturingBOM, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblManufacturingBOM(
    bomID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (bomID ASC),
    fkitmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(itmID) UNIQUE,
    bomVersionNo INT NOT NULL DEFAULT(1),
    bomStartDate DATE NULL,
    bomEndDate DATE NULL ,
    bomIsDefault BIT NOT NULL DEFAULT(0),
    bomIsActive BIT NOT NULL DEFAULT(1),
    bomNotes NVARCHAR(500) NULL,
    bomDis BIT NOT NULL DEFAULT(0),
    bomUsrIns INT NULL,
    bomTimIns DATETIME NULL DEFAULT(GETDATE()),
    bomUsrUpd INT NULL,
    bomTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblManufacturingBOM_DATE CHECK (bomEndDate IS NULL OR bomStartDate IS NULL OR bomEndDate >= bomStartDate)
);
CREATE NONCLUSTERED INDEX IX_tblManufacturingBOM_ItemID ON dbo.tblManufacturingBOM (fkitmID);
CREATE NONCLUSTERED INDEX IX_tblManufacturingBOM_StartDate ON dbo.tblManufacturingBOM (bomStartDate);
CREATE NONCLUSTERED INDEX IX_tblManufacturingBOM_EndDate ON dbo.tblManufacturingBOM (bomEndDate);
CREATE NONCLUSTERED INDEX IX_tblManufacturingBOM_IsDefault ON dbo.tblManufacturingBOM (bomIsDefault);
CREATE NONCLUSTERED INDEX IX_tblManufacturingBOM_IsActive ON dbo.tblManufacturingBOM (bomIsActive);
CREATE NONCLUSTERED INDEX IX_tblManufacturingBOM_Item_Active ON dbo.tblManufacturingBOM (fkitmID, bomIsActive);
-- ================================================================================================
-- 📄 TABLE: tblManufacturingBOMDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblManufacturingBOMDetail(
    bomdID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (bomdID ASC),
    fkbomID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblManufacturingBOM(bomID),
    fkitmComID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItemComponents(itmComID),
    bomdQuantity DECIMAL(18,6) NOT NULL CHECK (bomdQuantity > 0),
    fkItmUID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItemUnits(ItmUID),
    bomdWasteRate DECIMAL(9,4) NOT NULL DEFAULT(0)  CHECK (bomdWasteRate BETWEEN 0 AND 100),
    bomdIsOptional BIT NOT NULL DEFAULT(0),
    bomdDis BIT NOT NULL DEFAULT(0),
    bomdUsrIns INT NULL,
    bomdTimIns DATETIME NULL DEFAULT(GETDATE()),
    bomdUsrUpd INT NULL,
    bomdTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblManufacturingBOMDetail_BOMID ON dbo.tblManufacturingBOMDetail (fkbomID);
CREATE NONCLUSTERED INDEX IX_tblManufacturingBOMDetail_ComponentItemID ON dbo.tblManufacturingBOMDetail (fkitmComID);
CREATE NONCLUSTERED INDEX IX_tblManufacturingBOMDetail_UnitID ON dbo.tblManufacturingBOMDetail (fkItmUID);
CREATE NONCLUSTERED INDEX IX_tblManufacturingBOMDetail_IsOptional ON dbo.tblManufacturingBOMDetail (bomdIsOptional);
CREATE NONCLUSTERED INDEX IX_tblManufacturingBOMDetail_BOM_Item ON dbo.tblManufacturingBOMDetail (fkbomID, fkitmComID);
-- ================================================================================================
-- 📄 TABLE: tblManufacturingOrder, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblManufacturingOrder(
    mgoID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (mgoID ASC),
    mgoNo NVARCHAR(50) NOT NULL UNIQUE,
    mgoDate DATETIME NOT NULL DEFAULT(GETDATE()),
    fkStrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkBOMID INT NULL FOREIGN KEY REFERENCES dbo.tblManufacturingBOM(bomID),
    mgoPlannedQty DECIMAL(18,3) NOT NULL CHECK (mgoPlannedQty > 0),
    mgoProducedQty DECIMAL(18,3) NOT NULL DEFAULT(0),
    mgoRejectedQty DECIMAL(18,3) NOT NULL DEFAULT(0),
    mgoStatus TINYINT NOT NULL DEFAULT(0) CHECK (mgoStatus BETWEEN 0 AND 6),
    mgoStartDate DATETIME NULL,
    mgoEndDate DATETIME NULL,
    mgoNotes NVARCHAR(1000) NULL,
    mgoDis BIT NOT NULL DEFAULT(0),
    mgoUsrIns INT NULL,
    mgoTimIns DATETIME NULL DEFAULT(GETDATE()),
    mgoUsrUpd INT NULL,
    mgoTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblManufacturingOrder_Date ON dbo.tblManufacturingOrder (mgoDate);
CREATE NONCLUSTERED INDEX IX_tblManufacturingOrder_StoreID ON dbo.tblManufacturingOrder (fkStrId);
CREATE NONCLUSTERED INDEX IX_tblManufacturingOrder_ItemID  ON dbo.tblManufacturingOrder (fkItmID);
CREATE NONCLUSTERED INDEX IX_tblManufacturingOrder_BOMID ON dbo.tblManufacturingOrder (fkBOMID);
CREATE NONCLUSTERED INDEX IX_tblManufacturingOrder_Status ON dbo.tblManufacturingOrder (mgoStatus);
CREATE NONCLUSTERED INDEX IX_tblManufacturingOrder_StartDate ON dbo.tblManufacturingOrder (mgoStartDate);
CREATE NONCLUSTERED INDEX IX_tblManufacturingOrder_EndDate ON dbo.tblManufacturingOrder (mgoEndDate);
CREATE NONCLUSTERED INDEX IX_tblManufacturingOrder_Store_Date ON dbo.tblManufacturingOrder (fkStrId, mgoDate);
CREATE NONCLUSTERED INDEX IX_tblManufacturingOrder_Item_Status ON dbo.tblManufacturingOrder (fkItmID, mgoStatus);
CREATE NONCLUSTERED INDEX IX_tblManufacturingOrder_Status_Date ON dbo.tblManufacturingOrder (mgoStatus, mgoDate);
-- ================================================================================================
-- 📄 TABLE: tblManufacturingOrderDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblManufacturingOrderDetail(
    mgodID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (mgodID ASC),
    fkmgoID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblManufacturingOrder(mgoID),
    fkitmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    mgodRequiredQty DECIMAL(18,6) NOT NULL CHECK (mgodRequiredQty > 0),
    mgodIssuedQty DECIMAL(18,6) NOT NULL DEFAULT(0),
    fkItmUID INT NULL FOREIGN KEY REFERENCES dbo.tblItemUnits(ItmUID),
    fkStrId INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    mgodIsByProduct BIT NOT NULL DEFAULT(0),
    mgodDis BIT NOT NULL DEFAULT(0),
    mgodUsrIns INT NULL,
    mgodTimIns DATETIME NULL DEFAULT(GETDATE()),
    mgodUsrUpd INT NULL,
    mgodTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblManufacturingOrderDetail_OrderID ON dbo.tblManufacturingOrderDetail (fkmgoID);
CREATE NONCLUSTERED INDEX IX_tblManufacturingOrderDetail_ItemID ON dbo.tblManufacturingOrderDetail (fkitmID);
CREATE NONCLUSTERED INDEX IX_tblManufacturingOrderDetail_UnitID ON dbo.tblManufacturingOrderDetail (fkItmUID);
CREATE NONCLUSTERED INDEX IX_tblManufacturingOrderDetail_StoreID ON dbo.tblManufacturingOrderDetail (fkStrId);
CREATE NONCLUSTERED INDEX IX_tblManufacturingOrderDetail_IsByProduct ON dbo.tblManufacturingOrderDetail (mgodIsByProduct);
CREATE NONCLUSTERED INDEX IX_tblManufacturingOrderDetail_Order_Item ON dbo.tblManufacturingOrderDetail (fkmgoID, fkitmID);
-- ================================================================================================
-- 📄 TABLE: tblItemVat, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemVat(
    ItmVatID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ItmVatID ASC),
    fkTxTrID TINYINT NOT NULL FOREIGN KEY REFERENCES dbo.tblTaxTreatment(TxTrID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    ItmVatDis BIT NOT NULL DEFAULT(0),
    ItmVatUsrIns INT NULL,
    ItmVatTimIns DATETIME NULL DEFAULT(GETDATE()),
    ItmVatUsrUpd INT NULL,
    ItmVatTimUpd DATETIME NULL DEFAULT(GETDATE())   
);
CREATE NONCLUSTERED INDEX IX_ItemVat_VatID ON dbo.tblItemVat (fkTxTrID);
CREATE NONCLUSTERED INDEX IX_ItemVat_ItemID ON dbo.tblItemVat (fkItmID);
CREATE NONCLUSTERED INDEX IX_ItemVat_Vat_Item ON dbo.tblItemVat (fkTxTrID, fkItmID);
CREATE NONCLUSTERED INDEX IX_ItemVat_Dis ON dbo.tblItemVat (ItmVatDis);
-- ================================================================================================
-- 📄 TABLE: tblItemExpirateQuan, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemExpirateQuan(
	expId int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (expId ASC),
	expStrid smallint NOT NULL,
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkItmUID INT NULL FOREIGN KEY REFERENCES dbo.tblItemUnits(ItmUID),
	expPrdMsurStatus tinyint NOT NULL,
	expPrdPriceQuanId int NOT NULL,
	expPrdPrice decimal(10, 3) NOT NULL,
	expQuan float NOT NULL,
	expPrdDate date NOT NULL,
	expDate date NOT NULL,
    fkStrId INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
	expStatus tinyint NOT NULL
);
-- ================================================================================================
-- 📂 RCM Remaining MODULE
-- Author:		<Eng.Moamen Khedr>
-- Create date: <18/10/2026>
-- Description:	-- AYSERDB is the central database for the Ayser INTegrated Business Management System, designed to support an INTegrated ERP + HIS + CRM platform.
-- The database provides the core data architecture for managing:
-- Products, Items, Warehouses and Stock Transactions
-- Description:	AYSERDB is INTended to be the master/core database architecture of the Ayser platform. 
-- The database structure will be developed in a modular manner, maINTaining clear relationships between master data, 
-- transactional data, accounting data, healthcare data, and system/security data.
-- The initial database design will prioritize data INTegrity, scalability, maINTainability, security, auditability, 
-- and modular expansion, while preserving the logical clarity of the existing SQL Server architecture during the transition
-- and redesign toward Oracle Database.
-- Database Name: AYSERDB
-- System: Ayser
-- Architecture: ERP + HIS + CRM
-- Database Role: Core / Master Database
-- ================================================================================================
-- 📄 TABLE: tblInsuranceSchemaPricing, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblInsuranceSchemaPricing(
    inspID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (inspID ASC),
    fkinsID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceProvider(insID),                   
    inspSchemaCode NVARCHAR(5) NOT NULL,          -- رمز الاتفاقية/الـ Schema
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),                 
    inspCashPrice DECIMAL(18,2) NOT NULL,         -- السعر الكاش الأساسي
    inspDiscountPercent DECIMAL(5,2) NOT NULL,    -- نسبة الخصم حسب التعاقد
    inspSchemaPrice AS (inspCashPrice - (inspCashPrice * inspDiscountPercent / 100)) PERSISTED,
    inspCoverageStatus NVARCHAR(20) NOT NULL CHECK (inspCoverageStatus IN (N'مغطاة', N'غير مغطاة', N'جزئية')),     
    inspNotes NVARCHAR(500) NULL,
    inspDis BIT NOT NULL DEFAULT(0),
    inspUsrIns INT NULL,
    inspTimIns DATETIME NULL DEFAULT(GETDATE()),
    inspUsrUpd INT NULL,
    inspTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblContractCompanies, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContractCompanies(
    ConComID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (ConComID ASC),
    ConComNameAr NVARCHAR(200) NOT NULL,
    ConComNameEn NVARCHAR(200) NULL,
    ConComDiscountPercent DECIMAL(5,2) NULL,   -- نسبة الخصم المئوية
    ConComDiscountAmount DECIMAL(18,2) NULL,   -- خصم رقمي ثابت
    ConComPatientSharePercent DECIMAL(5,2) NULL, -- نسبة تحمل المريض لو فيه اتفاقية مشتركة
    ConComStartDate DATE NOT NULL,
    ConComEndDate DATE NOT NULL,
    ConComStatus TINYINT NOT NULL DEFAULT(0),   -- 1 = فعال ، 0 = غير فعال
    ConComDis BIT NOT NULL DEFAULT(0),
    ConComUsrIns INT NULL,
    ConComTimIns DATETIME NULL DEFAULT(GETDATE()),
    ConComUsrUpd INT NULL,
    ConComTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblContractCompanyPricing, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContractCompanyPricing(
    ccpID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (ccpID ASC),
    fkConComID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblContractCompanies(ConComID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    ccpCashPrice DECIMAL(18,2) NOT NULL,
    ccpDiscountPercent DECIMAL(5,2) NULL,
    ccpDiscountAmount DECIMAL(18,2) NULL,
    ccpContractPrice AS ( ccpCashPrice - ISNULL(ccpDiscountAmount,0) - (ccpCashPrice * ISNULL(ccpDiscountPercent,0) / 100)) PERSISTED,
    ccpPatientSharePercent DECIMAL(5,2) NULL, -- نسبة تحمل المريض
    ccpDis BIT NOT NULL DEFAULT(0),
    ccpUsrIns INT NULL,
    ccpTimIns DATETIME NULL DEFAULT(GETDATE()),
    ccpUsrUpd INT NULL,
    ccpTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 Table: tblEmployeeInsurance, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeInsurance(
    einID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (einID ASC),
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID), 
    fkinsID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceProvider(insID), 
    einPolicyNumber NVARCHAR(100) NULL, 
    einStartDate DATE NOT NULL, 
    einEndDate DATE NULL, 
    einCoverageDetails NVARCHAR(1000) NULL,
    einDis BIT NOT NULL DEFAULT(0),
    einUsrIns INT NULL,
    einTimIns DATETIME NULL DEFAULT(GETDATE()),
    einUsrUpd INT NULL,
    einTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployeeInsurance_Employee ON dbo.tblEmployeeInsurance(fkempID);
-- ================================================================================================
-- 📄 Table: tblPenalty, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPenalty(
    penID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (penID ASC) ,
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID), 
    penDate DATE NOT NULL, 
    penReason NVARCHAR(500) NOT NULL, 
    penAmount DECIMAL(18,2) NOT NULL DEFAULT(0) CHECK(penAmount>=0),
    penDis BIT NOT NULL DEFAULT(0),
    penUsrIns INT NULL,
    penTimIns DATETIME NULL DEFAULT(GETDATE()),
    penUsrUpd INT NULL,
    penTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblPenalty_EmployeeDate ON dbo.tblPenalty(fkempID,penDate);
-- ================================================================================================
-- 📄 Table: tblReward, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblReward(
    rewID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rewID ASC),
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID), 
    rewDate DATE NOT NULL, 
    rewReason NVARCHAR(500) NOT NULL, 
    rewAmount DECIMAL(18,2) NOT NULL DEFAULT(0) CHECK(rewAmount>=0),
    rewDis BIT NOT NULL DEFAULT(0),
    rewUsrIns INT NULL,
    rewTimIns DATETIME NULL DEFAULT(GETDATE()),
    rewUsrUpd INT NULL,
    rewTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblReward_EmployeeDate ON dbo.tblReward(fkempID,rewDate);
-- ================================================================================================
-- 📄 Table: tblEmployeeLoan, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeLoan(
     LoanID              BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (LoanID ASC),
     LoanNo              NVARCHAR(50) NOT NULL UNIQUE,
     fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID), 
     LoanType            NVARCHAR(20) NOT NULL CHECK(LoanType IN ('Loan','Advance')),
     LoanDate            DATE NOT NULL,
     LoanAmount          DECIMAL(18,2) NOT NULL CHECK(LoanAmount > 0),
     LoanInstallmentAmount   DECIMAL(18,2) NOT NULL CHECK(LoanInstallmentAmount > 0),
     LoanNumberOfInstallments INT NOT NULL CHECK(LoanNumberOfInstallments > 0),
     LoanFirstInstallmentDate DATE NOT NULL,
     LoanPaidAmount          DECIMAL(18,2) NOT NULL DEFAULT(0) ,
     LoanRemainingAmount     DECIMAL(18,2) NOT NULL DEFAULT(0) ,
     LoanStatus              NVARCHAR(20) NOT NULL DEFAULT('Active') CHECK(LoanStatus IN ('Active','Completed','Cancelled','Suspended')),
     LoanNotes               NVARCHAR(500) NULL,
     LoanDis BIT NOT NULL DEFAULT(0),
     LoanUsrIns INT NULL,
     LoanTimIns DATETIME NULL DEFAULT(GETDATE()),
     LoanUsrUpd INT NULL,
     LoanTimUpd DATETIME NULL DEFAULT(GETDATE()),
     CONSTRAINT CK_tblEmployeeLoan_PAID CHECK(LoanPaidAmount >= 0 AND LoanPaidAmount <= LoanAmount),
     CONSTRAINT CK_tblEmployeeLoan_REMAIN CHECK(LoanRemainingAmount >= 0 AND LoanRemainingAmount <= LoanAmount)
);
CREATE INDEX IX_tblEmployeeLoan_Employee ON dbo.tblEmployeeLoan(fkempID);
CREATE INDEX IX_tblEmployeeLoan_Status ON dbo.tblEmployeeLoan(LoanStatus);
CREATE INDEX IX_tblEmployeeLoan_Date ON dbo.tblEmployeeLoan(LoanDate);
CREATE INDEX IX_tblEmployeeLoan_EmployeeStatus ON dbo.tblEmployeeLoan(fkempID, LoanStatus);
-- ================================================================================================
-- 📄 Table: tblTraining, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblTraining(
    trnID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (trnID ASC),
    trnTitleAr NVARCHAR(200) NOT NULL, 
    trnTitleEn NVARCHAR(200) NULL, 
    trnStartDate DATE NOT NULL, 
    trnEndDate DATE NULL, 
    trnProvider NVARCHAR(200) NULL, 
    trnCost DECIMAL(18,2) NULL,
    trnDis BIT NOT NULL DEFAULT(0),
    trnUsrIns INT NULL,
    trnTimIns DATETIME NULL DEFAULT(GETDATE()),
    trnUsrUpd INT NULL,
    trnTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblTraining_DATE CHECK(trnEndDate IS NULL OR trnEndDate>=trnStartDate)
);
CREATE NONCLUSTERED INDEX IX_tblTraining_StartDate ON dbo.tblTraining (trnStartDate);
CREATE NONCLUSTERED INDEX IX_tblTraining_EndDate ON dbo.tblTraining (trnEndDate);
CREATE NONCLUSTERED INDEX IX_tblTraining_TitleAr ON dbo.tblTraining (trnTitleAr);
CREATE NONCLUSTERED INDEX IX_tblTraining_TitleEn ON dbo.tblTraining (trnTitleEn);
-- ================================================================================================
-- 📄 Table: tblTrainingEnrollment, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblTrainingEnrollment(
    tenID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (tenID ASC),
    fktrnID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblTraining(trnID), 
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID) UNIQUE (fktrnID,fkempID), 
    tenStatus NVARCHAR(30) NOT NULL DEFAULT('Enrolled'), 
    tenScore DECIMAL(10,2) NULL, 
    tenCertificateNo NVARCHAR(100) NULL,
    tenDis BIT NOT NULL DEFAULT(0),
    tenUsrIns INT NULL,
    tenTimIns DATETIME NULL DEFAULT(GETDATE()),
    tenUsrUpd INT NULL,
    tenTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblTrainingEnrollment_Employee ON dbo.tblTrainingEnrollment (fkempID);
CREATE NONCLUSTERED INDEX IX_tblTrainingEnrollment_Status ON dbo.tblTrainingEnrollment (tenStatus);
CREATE NONCLUSTERED INDEX IX_tblTrainingEnrollment_Certificate ON dbo.tblTrainingEnrollment (tenCertificateNo);
-- ================================================================================================
-- 📄 Table: tblPerformanceEvaluation, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPerformanceEvaluation(
    pevID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (pevID ASC),
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID), 
    pevDate DATE NOT NULL, 
    fkempEvaluatorID INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID), 
    pevScore DECIMAL(10,2) NULL, 
    pevComments NVARCHAR(2000) NULL,
    pevDis BIT NOT NULL DEFAULT(0),
    pevUsrIns INT NULL,
    pevTimIns DATETIME NULL DEFAULT(GETDATE()),
    pevUsrUpd INT NULL,
    pevTimUpd DATETIME NULL DEFAULT(GETDATE()) 
);
CREATE NONCLUSTERED INDEX IX_tblPerformanceEvaluation_Employee ON dbo.tblPerformanceEvaluation (fkempID); 
CREATE NONCLUSTERED INDEX IX_tblPerformanceEvaluation_Date ON dbo.tblPerformanceEvaluation (pevDate);
CREATE NONCLUSTERED INDEX IX_tblPerformanceEvaluation_Evaluator ON dbo.tblPerformanceEvaluation (fkempEvaluatorID);
CREATE NONCLUSTERED INDEX IX_tblPerformanceEvaluation_Employee_Date ON dbo.tblPerformanceEvaluation (fkempID, pevDate);
-- ================================================================================================
-- 📄 Table: tblEmployeeAttendanceDay, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeAttendanceDay(
    adyID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (adyID ASC),
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkstrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    adyWorkDate DATE NOT NULL UNIQUE(fkempID,adyWorkDate),
    adyFirstIn DATETIME2(7) NULL,
    adyLastOut DATETIME2(7) NULL,
    adyWorkedMinutes INT NOT NULL DEFAULT(0),
    adyLateMinutes INT NOT NULL DEFAULT(0),
    adyEarlyOutMinutes INT NOT NULL DEFAULT(0),
    adyOvertimeMinutes INT NOT NULL DEFAULT(0),
    adyAbsent BIT NOT NULL DEFAULT(0),
    adyStatus NVARCHAR(30) NULL,
    adySourceCode NVARCHAR(50) NULL,
    adyIsCalculated BIT NOT NULL DEFAULT(0),
    adyDis BIT NOT NULL DEFAULT(0),
    adyUsrIns INT NULL,
    adyTimIns DATETIME NULL DEFAULT(GETDATE()),
    adyUsrUpd INT NULL,
    adyTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblEmployeeAttendanceDay_Employee ON dbo.tblEmployeeAttendanceDay (fkempID);
CREATE NONCLUSTERED INDEX IX_tblEmployeeAttendanceDay_Store ON dbo.tblEmployeeAttendanceDay (fkstrID);
CREATE NONCLUSTERED INDEX IX_tblEmployeeAttendanceDay_WorkDate ON dbo.tblEmployeeAttendanceDay (adyWorkDate);
CREATE NONCLUSTERED INDEX IX_tblEmployeeAttendanceDay_Store_WorkDate ON dbo.tblEmployeeAttendanceDay (fkstrID, adyWorkDate);
CREATE NONCLUSTERED INDEX IX_tblEmployeeAttendanceDay_Status ON dbo.tblEmployeeAttendanceDay (adyStatus);
CREATE NONCLUSTERED INDEX IX_tblEmployeeAttendanceDay_Calculated ON dbo.tblEmployeeAttendanceDay (adyIsCalculated);
CREATE NONCLUSTERED INDEX IX_tblEmployeeAttendanceDay_Date_Calculated ON dbo.tblEmployeeAttendanceDay (adyWorkDate, adyIsCalculated);
-- ================================================================================================
-- 📄 Table: tblEmployeeOvertime, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeOvertime(
    eotID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (eotID ASC),
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID), 
    eotDate DATE NOT NULL, 
    fkadyID BIGINT NULL FOREIGN KEY REFERENCES dbo.tblEmployeeAttendanceDay(adyID), 
    eotHours DECIMAL(10,2) NOT NULL CHECK(eotHours>=0), 
    eotRatePerHour DECIMAL(18,4) NULL, 
    eotAmount DECIMAL(18,2) NULL,
    eotStatus NVARCHAR(20) NOT NULL DEFAULT('Pending'), 
    eotApprovedBy INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID), 
    eotApprovedDate DATETIME NULL, 
    eotNotes NVARCHAR(500) NULL,
    eotDis BIT NOT NULL DEFAULT(0),
    eotUsrIns INT NULL,
    eotTimIns DATETIME NULL DEFAULT(GETDATE()),
    eotUsrUpd INT NULL,
    eotTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployeeOvertime_EmployeeDate ON dbo.tblEmployeeOvertime(fkempID,eotDate);
-- ================================================================================================
-- 📄 Table: tblHoliday, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblHoliday(
    hldID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (hldID ASC),
    hldCode NVARCHAR(50) NOT NULL UNIQUE, 
    hldNameAr NVARCHAR(200) NOT NULL, 
    hldNameEn NVARCHAR(200) NULL, 
    hldDateFrom DATE NOT NULL, 
    hldDateTo DATE NOT NULL , 
    hldIsPaid BIT NOT NULL DEFAULT(1), 
    hldIsActive BIT NOT NULL DEFAULT(1),
    hldDis BIT NOT NULL DEFAULT(0),
    hldUsrIns INT NULL,
    hldTimIns DATETIME NULL DEFAULT(GETDATE()),
    hldUsrUpd INT NULL,
    hldTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblHoliday_DATE CHECK(hldDateTo>=hldDateFrom)
);
CREATE NONCLUSTERED INDEX IX_tblHoliday_DateFrom ON dbo.tblHoliday (hldDateFrom);
CREATE NONCLUSTERED INDEX IX_tblHoliday_DateTo ON dbo.tblHoliday (hldDateTo);
CREATE NONCLUSTERED INDEX IX_tblHoliday_DateRange ON dbo.tblHoliday (hldDateFrom, hldDateTo);
CREATE NONCLUSTERED INDEX IX_tblHoliday_IsActive ON dbo.tblHoliday (hldIsActive);
CREATE NONCLUSTERED INDEX IX_tblHoliday_IsPaid ON dbo.tblHoliday (hldIsPaid);
-- ================================================================================================
-- 📄 Table: tblPayrollPeriod, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPayrollPeriod(
    pprID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (pprID ASC),
    pprCode NVARCHAR(50) NOT NULL UNIQUE, 
    pprDateFrom DATE NOT NULL, 
    pprDateTo DATE NOT NULL , 
    pprStatus NVARCHAR(20) NOT NULL DEFAULT('Open'), 
    pprIsClosed BIT NOT NULL DEFAULT(0),
    pprDis BIT NOT NULL DEFAULT(0),
    pprUsrIns INT NULL,
    pprTimIns DATETIME NULL DEFAULT(GETDATE()),
    pprUsrUpd INT NULL,
    pprTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblPayrollPeriod_DATE CHECK(pprDateTo>=pprDateFrom)
);
CREATE NONCLUSTERED INDEX IX_tblPayrollPeriod_DateFrom ON dbo.tblPayrollPeriod (pprDateFrom);
CREATE NONCLUSTERED INDEX IX_tblPayrollPeriod_DateTo ON dbo.tblPayrollPeriod (pprDateTo);
CREATE NONCLUSTERED INDEX IX_tblPayrollPeriod_DateRange ON dbo.tblPayrollPeriod (pprDateFrom, pprDateTo);
CREATE NONCLUSTERED INDEX IX_tblPayrollPeriod_Status ON dbo.tblPayrollPeriod (pprStatus);
CREATE NONCLUSTERED INDEX IX_tblPayrollPeriod_IsClosed ON dbo.tblPayrollPeriod (pprIsClosed);
-- ================================================================================================
-- 📄 Table: tblPayroll, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPayroll(
    payID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (payID ASC),
    fkpprID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPayrollPeriod(pprID), 
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID) UNIQUE(fkpprID,fkempID), 
    payBasicSalary DECIMAL(18,2) NOT NULL DEFAULT(0), 
    payAllowances DECIMAL(18,2) NOT NULL DEFAULT(0), 
    payDeductions DECIMAL(18,2) NOT NULL DEFAULT(0), 
    payOvertime DECIMAL(18,2) NOT NULL DEFAULT(0), 
    payNetAmount DECIMAL(18,2) NOT NULL DEFAULT(0), 
    payStatus NVARCHAR(20) NOT NULL DEFAULT('Draft'),
    payDis BIT NOT NULL DEFAULT(0),
    payUsrIns INT NULL,
    payTimIns DATETIME NULL DEFAULT(GETDATE()),
    payUsrUpd INT NULL,
    payTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblPayroll_EmployeePeriod ON dbo.tblPayroll(fkempID,fkpprID);
-- ================================================================================================
-- 📄 Table: tblPayrollLine, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPayrollLine(
    pylID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (pylID ASC),
    fkpayID BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblPayroll(payID) , 
    pylComponentCode NVARCHAR(50) NOT NULL, 
    pylComponentName NVARCHAR(200) NULL, 
    pylAmount DECIMAL(18,2) NOT NULL CHECK(pylAmount>=0), 
    pylLineType NVARCHAR(20) NOT NULL,
    pylDis BIT NOT NULL DEFAULT(0),
    pylUsrIns INT NULL,
    pylTimIns DATETIME NULL DEFAULT(GETDATE()),
    pylUsrUpd INT NULL,
    pylTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblPayrollLine_PayrollID ON dbo.tblPayrollLine (fkpayID);
CREATE NONCLUSTERED INDEX IX_tblPayrollLine_ComponentCode ON dbo.tblPayrollLine (pylComponentCode);
CREATE NONCLUSTERED INDEX IX_tblPayrollLine_LineType ON dbo.tblPayrollLine (pylLineType);
CREATE NONCLUSTERED INDEX IX_tblPayrollLine_Payroll_Component ON dbo.tblPayrollLine (fkpayID, pylComponentCode);
CREATE NONCLUSTERED INDEX IX_tblPayrollLine_Payroll_LineType ON dbo.tblPayrollLine (fkpayID, pylLineType);
-- ================================================================================================
-- 📄 Table: tblEmployeeLoanInstallment, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeLoanInstallment
(
    eliID       BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (eliID ASC),
    fkLoanID              BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployeeLoan(LoanID),
    eliNo       INT NOT NULL UNIQUE(fkLoanID, eliNo) CHECK(eliNo > 0),
    eliDueDate             DATE NOT NULL,
    eliAmount   DECIMAL(18,2) NOT NULL CHECK(eliAmount > 0),
    eliPaidAmount          DECIMAL(18,2) NOT NULL DEFAULT(0) ,
    eliRemainingAmount     DECIMAL(18,2) NOT NULL DEFAULT(0) ,
    fkpayID           BIGINT NULL FOREIGN KEY REFERENCES dbo.tblPayroll(payID),
    fkpylID       BIGINT NULL FOREIGN KEY REFERENCES dbo.tblPayrollLine(pylID),
    eliLoanInstallmentStatus  NVARCHAR(20) NOT NULL DEFAULT('Pending') CHECK(eliLoanInstallmentStatus IN ('Pending','Paid','PartiallyPaid','Overdue','Cancelled')),
    eliPaidDate            DATE NULL,
    eliNotes               NVARCHAR(500) NULL,
    eliDis BIT NOT NULL DEFAULT(0),
    eliUsrIns INT NULL,
    eliTimIns DATETIME NULL DEFAULT(GETDATE()),
    eliUsrUpd INT NULL,
    eliTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblEmployeeLoanInstallment_PAIDAMOUNT CHECK(eliPaidAmount >= 0 AND eliPaidAmount <= eliAmount),
    CONSTRAINT CK_tblEmployeeLoanInstallment_REMAININGAMOUNT CHECK(eliRemainingAmount >= 0 AND eliRemainingAmount <= eliAmount)
);
CREATE INDEX IX_tblEmployeeLoanInstallment_Loan ON dbo.tblEmployeeLoanInstallment(fkLoanID);
CREATE INDEX IX_tblEmployeeLoanInstallment_DueDate ON dbo.tblEmployeeLoanInstallment(eliDueDate);
CREATE INDEX IX_tblEmployeeLoanInstallment_Status ON dbo.tblEmployeeLoanInstallment(eliLoanInstallmentStatus);
CREATE INDEX IX_tblEmployeeLoanInstallment_Payroll ON dbo.tblEmployeeLoanInstallment(fkpayID);
CREATE INDEX IX_tblEmployeeLoanInstallment_PayrollLine ON dbo.tblEmployeeLoanInstallment(fkpylID);
CREATE INDEX IX_tblEmployeeLoanInstallment_DueStatus ON dbo.tblEmployeeLoanInstallment(eliDueDate, eliLoanInstallmentStatus);
-- ================================================================================================
-- 📄 Table: tblSalaryTermsType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalaryTermsType
(
    sttID INT IDENTITY(1,1) NOT NULL,
    sttCode              NVARCHAR(50) NULL PRIMARY KEY CLUSTERED (sttID ASC),
    sttNameAR            NVARCHAR(50) NULL,
    sttNameEN            NVARCHAR(50) NULL,
    sttDis BIT NOT NULL DEFAULT(0),
    sttUsrIns INT NULL,
    sttTimIns DATETIME NULL DEFAULT(GETDATE()),
    sttUsrUpd INT NULL,
    sttTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblSalaryTermsType_Code ON dbo.tblSalaryTermsType(sttCode);
-- ================================================================================================
-- 📄 Table: tblSalaryTermsUsed, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalaryTermsUsed
(
    stuID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (stuID ASC),
    stuCode              NVARCHAR(50) NULL,
    stuNameAR            NVARCHAR(50) NULL,
    stuNameEN            NVARCHAR(50) NULL,
    stuDis BIT NOT NULL DEFAULT(0),
    stuUsrIns INT NULL,
    stuTimIns DATETIME NULL DEFAULT(GETDATE()),
    stuUsrUpd INT NULL,
    stuTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_SalaryTermsUsed_Code ON dbo.tblSalaryTermsUsed(stuCode);
-- ================================================================================================
-- 📄 Table: tblSalaryTermsFeildApplay, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalaryTermsFeildApplay
(
    stfID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (stfID ASC),
    stfCode   NVARCHAR(50) NULL,
    stfNameAR NVARCHAR(50) NULL,
    stfNameEN NVARCHAR(50) NULL,
    stfDis BIT NOT NULL DEFAULT(0),
    stfUsrIns INT NULL,
    stfTimIns DATETIME NULL DEFAULT(GETDATE()),
    stfUsrUpd INT NULL,
    stfTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_SalaryTermsFeildApplay_Code ON dbo.tblSalaryTermsFeildApplay(stfCode);
-- ================================================================================================
-- 📄 Table: tblSalaryTermAccountType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalaryTermAccountType
(
    statID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (statID ASC),
    statNameAR           NVARCHAR(50) NULL,
    statNameEN           NVARCHAR(50) NULL,
    statDis BIT NOT NULL DEFAULT(0),
    statUsrIns INT NULL,
    statTimIns DATETIME NULL DEFAULT(GETDATE()),
    statUsrUpd INT NULL,
    statTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_SalaryTermAccountType_AccountTypeAR ON dbo.tblSalaryTermAccountType (statNameAR);
CREATE NONCLUSTERED INDEX IX_SalaryTermAccountType_AccountTypeEN ON dbo.tblSalaryTermAccountType (statNameEN);
CREATE NONCLUSTERED INDEX IX_SalaryTermAccountType_Dis ON dbo.tblSalaryTermAccountType (statDis);
-- ================================================================================================
-- 📄 Table: tblSalaryAddSubTypes, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalaryAddSubTypes
(
    sastid     INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (sastid ASC),
    sastsname   NVARCHAR(50) NULL,
    sastISAdd  BIT NULL,
    sastDis BIT NOT NULL DEFAULT(0),
    sastUsrIns INT NULL,
    sastTimIns DATETIME NULL DEFAULT(GETDATE()),
    sastUsrUpd INT NULL,
    sastTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_SalaryAddSubTypes_ISAdd ON dbo.tblSalaryAddSubTypes(sastISAdd);
-- ================================================================================================
-- 📄 Table: tblSalaryInsuranceGuid, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalaryInsuranceGuid
(
    sigID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (sigID ASC),
    sigCode                  NVARCHAR(50) NULL,
    sigNameAR                NVARCHAR(50) NULL,
    sigNameEN                NVARCHAR(50) NULL,
    sigDis BIT NOT NULL DEFAULT(0),
    sigUsrIns INT NULL,
    sigTimIns DATETIME NULL DEFAULT(GETDATE()),
    sigUsrUpd INT NULL,
    sigTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_SalaryInsuranceGuid_Code ON dbo.tblSalaryInsuranceGuid(sigCode);
-- ================================================================================================
-- 📄 Table: tblSalaryTaxGuid, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalaryTaxGuid
(
    stgID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (stgID ASC),
    stgCode            NVARCHAR(50) NULL,
    stgNameAR          NVARCHAR(50) NULL,
    stgNameEN          NVARCHAR(50) NULL,
    stgDis BIT NOT NULL DEFAULT(0),
    stgUsrIns INT NULL,
    stgTimIns DATETIME NULL DEFAULT(GETDATE()),
    stgUsrUpd INT NULL,
    stgTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_SalaryTaxGuid_Code ON dbo.tblSalaryTaxGuid(stgCode);
-- ================================================================================================
-- 📄 Table: tblSalaryLeaveWorkContainer, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalaryLeaveWorkContainer
(
    slwID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (slwID ASC),
    slwCode                       NVARCHAR(50) NULL,
    slwNameAR                     NVARCHAR(50) NULL,
    slwNameEN                     NVARCHAR(50) NULL,
    slwDis BIT NOT NULL DEFAULT(0),
    slwUsrIns INT NULL,
    slwTimIns DATETIME NULL DEFAULT(GETDATE()),
    slwUsrUpd INT NULL,
    slwTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_SalaryLeaveWorkContainer_Code ON dbo.tblSalaryLeaveWorkContainer(slwCode);
-- ================================================================================================
-- 📄 Table: tblSalaryTerms, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalaryTerms
(
    stID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (stID ASC),
    stCode NVARCHAR(50) NULL,
    stNameAR NVARCHAR(50) NULL,
    stNameEN NVARCHAR(50) NULL,
    fkstuID INT NULL FOREIGN KEY REFERENCES dbo.tblSalaryTermsUsed(stuID),
    stAppliedFor INT NULL,
    fkstfID INT NULL FOREIGN KEY REFERENCES dbo.tblSalaryTermsFeildApplay(stfID),
    stValue FLOAT NULL,
    stScenario NVARCHAR(50) NULL,
    stBasicComponentCode NVARCHAR(50) NULL,
    stMultiply FLOAT NULL,
    stdivision FLOAT NULL,
    stApproximation FLOAT NULL,
    stMaximum FLOAT NULL,
    stMinimum FLOAT NULL,
    stNoAndUnit BIT NULL,
    stOperatingElement FLOAT NULL,
    stNumberUnit NVARCHAR(50) NULL,
    stDefaultLimit NVARCHAR(50) NULL,
    fkstatID INT NULL FOREIGN KEY REFERENCES dbo.tblSalaryTermAccountType(statID),
    fkDepitstatID INT NULL FOREIGN KEY REFERENCES dbo.tblSalaryTermAccountType(statID),
    fkDepitAcctID INT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    fkCreditstatID INT NULL FOREIGN KEY REFERENCES dbo.tblSalaryTermAccountType(statID),
    fkCreditAcctID INT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    fkDepitcccID INT NULL FOREIGN KEY REFERENCES dbo.tblCostcenterCategory(cccID),
    fkDepitccnID INT NULL FOREIGN KEY REFERENCES dbo.tblCostcenter(ccnID),
    fkCreditcccID INT NULL FOREIGN KEY REFERENCES dbo.tblCostcenterCategory(cccID),
    fkCreditccnID INT NULL FOREIGN KEY  REFERENCES dbo.tblCostcenter(ccnID),
    stNotEqualZero BIT NULL,
    stCanDelete BIT NULL,
    stAutoMake BIT NULL,
    stCanEdit BIT NULL,
    stCanDistributeValue BIT NULL,
    fkslwID INT NULL FOREIGN KEY REFERENCES dbo.tblSalaryLeaveWorkContainer(slwID),
    fkstgID INT NULL FOREIGN KEY REFERENCES dbo.tblSalaryTaxGuid(stgID),
    fksigID INT NULL FOREIGN KEY REFERENCES dbo.tblSalaryInsuranceGuid(sigID),
    stDis BIT NOT NULL DEFAULT(0),
    stUsrIns INT NULL,
    stTimIns DATETIME NULL DEFAULT(GETDATE()),
    stUsrUpd INT NULL,
    stTimUpd DATETIME NULL DEFAULT(GETDATE()),
    fksttID INT NULL FOREIGN KEY REFERENCES dbo.tblSalaryTermsType(sttID)
);
CREATE INDEX IX_SalaryTerms_Code ON dbo.tblSalaryTerms(stCode);
CREATE INDEX IX_SalaryTerms_fkstuID ON dbo.tblSalaryTerms(fkstuID);
CREATE INDEX IX_SalaryTerms_Type ON dbo.tblSalaryTerms(fksttID);
-- ================================================================================================
-- 📄 Table: tblEmployerSalaryTerm, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployerSalaryTerm
(
    estID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (estID ASC),
    fkEmprID            INT NULL FOREIGN KEY REFERENCES dbo.tblemployee(empID),
    fkstID         INT NULL FOREIGN KEY REFERENCES dbo.tblSalaryTerms(stID),
    estAmount                FLOAT NULL,
    fkDepitAcctID        INT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    fkCreditAcctID       INT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    fkDepitccnID     INT NULL FOREIGN KEY REFERENCES dbo.tblCostcenter(ccnID),
    fkCreditccnID    INT NULL FOREIGN KEY REFERENCES dbo.tblCostcenter(ccnID),
    estCode                  NVARCHAR(150) NULL,
    estDis BIT NOT NULL DEFAULT(0),
    estUsrIns INT NULL,
    estTimIns DATETIME NULL DEFAULT(GETDATE()),
    estUsrUpd INT NULL,
    estTimUpd DATETIME NULL DEFAULT(GETDATE()),
    fkstatID  INT NULL FOREIGN KEY REFERENCES dbo.tblSalaryTermAccountType(statID)
);
CREATE INDEX IX_tblEmployerSalaryTerm_EmployerID ON dbo.tblEmployerSalaryTerm(fkEmprID);
CREATE INDEX IX_tblEmployerSalaryTerm_SalaryTermsID ON dbo.tblEmployerSalaryTerm(estID);
CREATE INDEX IX_tblEmployerSalaryTerm_Code ON dbo.tblEmployerSalaryTerm(estCode);
-- ================================================================================================
-- 📄 Table: tblEmployerSalaryDoc, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployerSalaryDoc
(
    esdID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (esdID ASC),
    fkDOCTID           INT NULL FOREIGN KEY REFERENCES dbo.tblDOCType(DOCTID),
    fkDocID               INT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    esdWritingDate         DATETIME NULL,
    fkEmprID          INT NULL FOREIGN KEY REFERENCES dbo.tblemployee(empID),
    fkdptID       INT NULL FOREIGN KEY REFERENCES dbo.tblDepartment(dptID),
    fkAcpID  INT NULL FOREIGN KEY REFERENCES dbo.tblAccountingPeriod(AcpID),
    fkCurrID          INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    esdNote                NVARCHAR(50) NULL,
    esdAdditional          FLOAT NULL,
    esdDeduction           FLOAT NULL,
    esdNet                 FLOAT NULL,
    esdother               FLOAT NULL,
    esdDis BIT NOT NULL DEFAULT(0),
    esdUsrIns INT NULL,
    esdTimIns DATETIME NULL DEFAULT(GETDATE()),
    esdUsrUpd INT NULL,
    esdTimUpd DATETIME NULL DEFAULT(GETDATE()),
    esdNo       NVARCHAR(50) NULL 
);
CREATE INDEX IX_tblEmployerSalaryDoc_EmployerID ON dbo.tblEmployerSalaryDoc(fkEmprID);
CREATE INDEX IX_tblEmployerSalaryDoc_WritingDate ON dbo.tblEmployerSalaryDoc(esdWritingDate);
CREATE INDEX IX_tblEmployerSalaryDoc_DocType_DocID ON dbo.tblEmployerSalaryDoc(fkDOCTID, fkDocID);
-- ================================================================================================
-- 📄 Table: tblSalaryUnit, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalaryUnit
(
    sunID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (sunID ASC),
    sunCode NVARCHAR(50) NULL,
    sunNameAR NVARCHAR(50) NULL,
    sunNameEN NVARCHAR(50) NULL,
    sunDis BIT NOT NULL DEFAULT(0),
    sunUsrIns INT NULL,
    sunTimIns DATETIME NULL CONSTRAINT DF_tblSalaryUnit_TimIns DEFAULT(GETDATE()),
    sunUsrUpd INT NULL,
    sunTimUpd DATETIME NULL CONSTRAINT DF_tblSalaryUnit_TimUpd DEFAULT(GETDATE())
);
CREATE INDEX IX_tblSalaryUnit_Code ON dbo.tblSalaryUnit(sunCode);
-- ================================================================================================
-- 📄 Table: tblEmployerSalaryDocDetails, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployerSalaryDocDetails
(
    esddID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (esddID ASC),
    fkesdID INT NULL FOREIGN KEY REFERENCES dbo.tblEmployerSalaryDoc(esdID),
    fkstID INT NULL FOREIGN KEY REFERENCES dbo.tblSalaryTerms(stID),
    esddAdditional FLOAT NULL,
    esddDeduction FLOAT NULL,
    esddNumber FLOAT NULL,
    fksunID INT NULL FOREIGN KEY REFERENCES dbo.tblSalaryUnit(sunID),
    fkCreditAcctID INT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    fkDepitAcctID INT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    fkCreditccnID INT NULL FOREIGN KEY REFERENCES dbo.tblCostcenter(ccnID),
    fkDepitccnID INT NULL FOREIGN KEY REFERENCES dbo.tblCostcenter(ccnID),
    esddOtherValue FLOAT NULL,
    esddDis BIT NOT NULL DEFAULT(0),
    esddUsrIns INT NULL,
    esddTimIns DATETIME NULL DEFAULT(GETDATE()),
    esddUsrUpd INT NULL,
    esddTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployerSalaryDocDetails_DocID ON dbo.tblEmployerSalaryDocDetails(fkesdID);
CREATE INDEX IX_tblEmployerSalaryDocDetails_SalaryTermsID ON dbo.tblEmployerSalaryDocDetails(fkstID);
CREATE INDEX IX_tblEmployerSalaryDocDetails_Unit ON dbo.tblEmployerSalaryDocDetails(fksunID);
CREATE INDEX IX_tblEmployerSalaryDocDetails_Accounts ON dbo.tblEmployerSalaryDocDetails(fkCreditAcctID, fkDepitAcctID);
CREATE INDEX IX_tblEmployerSalaryDocDetails_CostCenters ON dbo.tblEmployerSalaryDocDetails(fkCreditccnID, fkDepitccnID);
-- ================================================================================================
-- 📄 Table: tblEmployerContractType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployerContractType
(
    emcID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (emcID ASC),
    emcNameAr  NVARCHAR(50) NULL,
    emcNameEn  NVARCHAR(50) NULL,
    emcDis BIT NOT NULL DEFAULT(0),
    emcUsrIns INT NULL,
    emcTimIns DATETIME NULL DEFAULT(GETDATE()),
    emcUsrUpd INT NULL,
    emcTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_EmployerContractType_NameAr ON dbo.tblEmployerContractType(emcNameAr);
CREATE INDEX IX_EmployerContractType_NameEn ON dbo.tblEmployerContractType(emcNameEn);
-- ================================================================================================
-- 📄 Table: tblAccessCombination, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAccessCombination(
    acmid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (acmid ASC),
    acmcreateTime DATETIME2(7) NULL,
    acmcreateUser NVARCHAR(150) NULL,
    acmchangeTime DATETIME2(7) NULL,
    acmchangeUser NVARCHAR(150) NULL,
    acmstatus INT NOT NULL DEFAULT(0),
    acmcombinationNo INT NOT NULL,
    acmcombinationName NVARCHAR(100) NOT NULL,
    acmgroup1 INT NULL,
    acmgroup2 INT NULL,
    acmgroup3 INT NULL,
    acmgroup4 INT NULL,
    acmgroup5 INT NULL,
    acmremark NVARCHAR(999) NULL,
    acmupdateTime DATETIME2(7) NULL,
    fkstrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    acmDis BIT NOT NULL DEFAULT(0),
    acmUsrIns INT NULL,
    acmTimIns DATETIME NULL DEFAULT(GETDATE()),
    acmUsrUpd INT NULL,
    acmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAccessCombination_Store ON dbo.tblAccessCombination(fkstrId);
CREATE INDEX IX_tblAccessCombination_combinationNo ON dbo.tblAccessCombination(acmcombinationNo);
-- ================================================================================================
-- 📄 Table: tblAccessGroup, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAccessGroup(
    acgid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (acgid ASC),
    acgcreateTime DATETIME2(7) NULL,
    acgcreateUser NVARCHAR(150) NULL,
    acgchangeTime DATETIME2(7) NULL,
    acgchangeUser NVARCHAR(150) NULL,
    acgstatus INT NOT NULL DEFAULT(0),
    acggroupNo INT NOT NULL,
    acggroupName NVARCHAR(100) NOT NULL,
    acgverifyMode INT NOT NULL,
    acgtimezone1 INT NULL,
    acgtimezone2 INT NULL,
    acgtimezone3 INT NULL,
    acgisIncludeHoliday INT NOT NULL,
    acgupdateTime DATETIME2(7) NULL,
    fkstrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(strId),
    acgDis BIT NOT NULL DEFAULT(0),
    acgUsrIns INT NULL,
    acgTimIns DATETIME NULL DEFAULT(GETDATE()),
    acgUsrUpd INT NULL,
    acgTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAccessGroup_Store ON dbo.tblAccessGroup(fkstrId);
CREATE INDEX IX_tblAccessGroup_groupNo ON dbo.tblAccessGroup(acggroupNo);
-- ================================================================================================
-- 📄 Table: tblAccessHoliday, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAccessHoliday(
    achid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (achid ASC),
    achcreateTime DATETIME2(7) NULL,
    achcreateUser NVARCHAR(150) NULL,
    achchangeTime DATETIME2(7) NULL,
    achchangeUser NVARCHAR(150) NULL,
    achstatus INT NOT NULL DEFAULT(0),
    achupdateTime DATETIME2(7) NULL,
    fkStrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkhldId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHoliday(hldId),
    fkaczId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccessTimeZone(atzId),
    achtDis BIT NOT NULL DEFAULT(0),
    achUsrIns INT NULL,
    achTimIns DATETIME NULL DEFAULT(GETDATE()),
    achUsrUpd INT NULL,
    achTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAccessHoliday_Store ON dbo.tblAccessHoliday(fkStrId);
-- ================================================================================================
-- 📄 Table: tblAttCalcLog, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttCalcLog(
    aclid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (aclid ASC),
    fkdptId INT NULL FOREIGN KEY REFERENCES dbo.tblDepartment(dptID),
    fkempId INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    aclstartDate DATETIME2(7) NOT NULL,
    aclendDate DATETIME2(7) NOT NULL,
    aclupdateTime DATETIME2(7) NOT NULL,
    acllogType INT NOT NULL,
    aclDis BIT NOT NULL DEFAULT(0),
    aclUsrIns INT NULL,
    aclTimIns DATETIME NULL DEFAULT(GETDATE()),
    aclUsrUpd INT NULL,
    aclTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttCalcLog_Employee ON dbo.tblAttCalcLog(fkempId);
CREATE INDEX IX_tblAttCalcLog_Department ON dbo.tblAttCalcLog(fkdptId);
-- ================================================================================================
-- 📄 Table: tblAttendanceCode, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceCode(
    acdid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (acdid ASC),
    acdcode NVARCHAR(20) NOT NULL,
    acdalias NVARCHAR(50) NOT NULL,
    acddisplayFormat INT NOT NULL,
    acdsymbol NVARCHAR(20) NOT NULL,
    acdroundOff INT NOT NULL,
    acdminVal numeric(4, 1) NOT NULL,
    acdsymbolOnly bit NOT NULL,
    acdorder INT NOT NULL,
    acdcolorSetting NVARCHAR(30) NULL,
    acdtDis BIT NOT NULL DEFAULT(0),
    acdUsrIns INT NULL,
    acdTimIns DATETIME NULL DEFAULT(GETDATE()),
    acdUsrUpd INT NULL,
    acdTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_Attendance_code ON dbo.tblAttendanceCode(acdcode);
CREATE INDEX IX_Attendance_alias ON dbo.tblAttendanceCode(acdalias);
-- ================================================================================================
-- 📄 Table: tblAttendanceGroup, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceGroup(                              
    agrid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (agrid ASC),
    agrcreateTime DATETIME2(7) NULL,
    agrcreateUser NVARCHAR(150) NULL,
    agrchangeTime DATETIME2(7) NULL,
    agrchangeUser NVARCHAR(150) NULL,
    agrstatus INT NOT NULL DEFAULT(0),
    agrcode NVARCHAR(50) NOT NULL,
    agrname NVARCHAR(100) NOT NULL,
    fkcomID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    agrDis BIT NOT NULL DEFAULT(0),
    agrUsrIns INT NULL,
    agrTimIns DATETIME NULL DEFAULT(GETDATE()),
    agrUsrUpd INT NULL,
    agrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendanceGroup_code ON dbo.tblAttendanceGroup(agrcode);
-- ================================================================================================
-- 📄 Table: tblEmployeeAttendanceSetting, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeAttendanceSetting(
    aemid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (aemid ASC),
    aemcreateTime DATETIME2(7) NULL,
    aemcreateUser NVARCHAR(150) NULL,
    aemchangeTime DATETIME2(7) NULL,
    aemchangeUser NVARCHAR(150) NULL,
    aemstatus INT NOT NULL DEFAULT(0),
    aemenableAttendance bit NOT NULL,
    aemenableSchedule bit NOT NULL,
    aemenableOvertime bit NOT NULL,
    aemenableHoliday bit NOT NULL,
    aemenableCompensatory bit NOT NULL,
    aemipAddress NVARCHAR(39) NULL,
    fkempId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkagrid INT NOT NULL FOREIGN KEY(fkagrid) REFERENCES dbo.tblAttendanceGroup(agrId),
    aemDis BIT NOT NULL DEFAULT(0),
    aemUsrIns INT NULL,
    aemTimIns DATETIME NULL DEFAULT(GETDATE()),
    aemUsrUpd INT NULL,
    aemTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployeeAttendanceSetting_Employee ON dbo.tblEmployeeAttendanceSetting(fkempId);
-- ================================================================================================
-- 📄 Table: tblAccessPrivilege, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAccessPrivilege(
    acpid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (acpid ASC),
    acpcreateTime DATETIME2(7) NULL,
    acpcreateUser NVARCHAR(150) NULL,
    acpchangeTime DATETIME2(7) NULL,
    acpchangeUser NVARCHAR(150) NULL,
    acpstatus INT NOT NULL DEFAULT(0),
    acpisGroupTimezone INT NOT NULL,
    acptimezone1 INT NULL,
    acptimezone2 INT NULL,
    acptimezone3 INT NULL,
    acpisGroupVerifycode INT NOT NULL,
    acpverifyMode INT NULL,
    acpupdateTime DATETIME2(7) NULL,
    fkstrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(strId),
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkacgId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccessGroup(acgId),
    acpDis BIT NOT NULL DEFAULT(0),
    acpUsrIns INT NULL,
    acpTimIns DATETIME NULL DEFAULT(GETDATE()),
    acpUsrUpd INT NULL,
    acpTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAccessPrivilege_Employee ON dbo.tblAccessPrivilege(fkempID);
CREATE INDEX IX_tblAccessPrivilege_Store ON dbo.tblAccessPrivilege(fkstrId);
-- ================================================================================================
-- 📄 Table: tblAccessTerminal, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAccessTerminal(
    actrid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (actrid ASC),
    actrcreateTime DATETIME2(7) NULL,
    actrcreateUser NVARCHAR(150) NULL,
    actrchangeTime DATETIME2(7) NULL,
    actrchangeUser NVARCHAR(150) NULL,
    actrstatus INT NOT NULL DEFAULT(0),
    actrdoorName NVARCHAR(50) NULL,
    actrdoorLockDelay INT NOT NULL,
    actrdoorSensorDelay INT NOT NULL,
    actrdoorSensorType INT NOT NULL,
    actrdoorAlarmDelay INT NOT NULL,
    actrretryTimes INT NOT NULL,
    fkHldID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHoliday(hldID),
    actrncTimePeriod INT NOT NULL,
    actrnoTimePeriod INT NOT NULL,
    actrspeakerAlarm INT NOT NULL,
    actrduressFunOn INT NOT NULL,
    actralarm11 INT NOT NULL,
    actralarm1N INT NOT NULL,
    actralarmPassword INT NOT NULL,
    actrduressAlarmDelay INT NOT NULL,
    actrantiPassbackMode INT NOT NULL,
    actrantiDoorDirection INT NOT NULL,
    actrverifyMode485 INT NOT NULL,
    actrpushTime DATETIME2(7) NULL,
    fkdevID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceDevice(devID),
    actrDis BIT NOT NULL DEFAULT(0),
    actrUsrIns INT NULL,
    actrTimIns DATETIME NULL DEFAULT(GETDATE()),
    actrUsrUpd INT NULL,
    actrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAccessTerminal_Device ON dbo.tblAccessTerminal(fkdevID);
-- ================================================================================================
-- 📄 Table: tblTemperatureSetup, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblTemperatureSetup(
    tmstid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (tmstid ASC),
    tmstcreateTime DATETIME2(7) NULL,
    tmstcreateUser NVARCHAR(150) NULL,
    tmstchangeTime DATETIME2(7) NULL,
    tmstchangeUser NVARCHAR(150) NULL,
    tmststatus INT NOT NULL DEFAULT(0),
    tmsttempAlarm bit NOT NULL,
    tmsttempWarning numeric(4, 1) NOT NULL,
    tmsttempWarningF numeric(4, 1) NULL,
    tmsttempUnit INT NOT NULL,
    tmstmaskAlarm bit NOT NULL,
    tmstisDefault bit NOT NULL,
    tmstDis BIT NOT NULL DEFAULT(0),
    tmstUsrIns INT NULL,
    tmstTimIns DATETIME NULL DEFAULT(GETDATE()),
    tmstUsrUpd INT NULL,
    tmstTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblTemperatureSetup_Status ON dbo.tblTemperatureSetup (tmststatus);
CREATE NONCLUSTERED INDEX IX_tblTemperatureSetup_IsDefault ON dbo.tblTemperatureSetup (tmstisDefault);
CREATE NONCLUSTERED INDEX IX_tblTemperatureSetup_Unit ON dbo.tblTemperatureSetup (tmsttempUnit);
CREATE NONCLUSTERED INDEX IX_tblTemperatureSetup_CreateTime ON dbo.tblTemperatureSetup (tmstcreateTime);
CREATE NONCLUSTERED INDEX IX_tblTemperatureSetup_ChangeTime ON dbo.tblTemperatureSetup (tmstchangeTime);
-- ================================================================================================
-- 📄 Table: tblTemperatureTransaction, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblTemperatureTransaction(
    tmtid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (tmtid ASC),
    tmtcreateTime DATETIME2(7) NULL,
    tmtcreateUser NVARCHAR(150) NULL,
    tmtchangeTime DATETIME2(7) NULL,
    tmtchangeUser NVARCHAR(150) NULL,
    tmtstatus INT NOT NULL DEFAULT(0),
    tmtempCode NVARCHAR(50) NOT NULL,
    tmtarea NVARCHAR(30) NOT NULL,
    tmtcheckDatetime DATETIME2(7) NULL,
    tmtcheckDate date NOT NULL,
    tmtcheckTime time(7) NOT NULL,
    tmttemperature numeric(4, 1) NOT NULL,
    tmtisMask INT NOT NULL,
    tmtuploadTime DATETIME2(7) NOT NULL,
    tmtsource INT NOT NULL,
    tmtterminalSn NVARCHAR(50) NULL,
    fkempId INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkdevID INT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceDevice(devID),
    tmtDis BIT NOT NULL DEFAULT(0),
    tmtUsrIns INT NULL,
    tmtTimIns DATETIME NULL DEFAULT(GETDATE()),
    tmtUsrUpd INT NULL,
    tmtTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblTemperatureTransaction_Employee ON dbo.tblTemperatureTransaction(fkempId);
CREATE INDEX IX_tblTemperatureTransaction_Device ON dbo.tblTemperatureTransaction(fkdevID);
CREATE INDEX IX_tblTemperatureTransaction_empCode ON dbo.tblTemperatureTransaction(tmtempCode);
-- ================================================================================================
-- 📄 Table: tblAttendanceTransactionProof, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceTransactionProof(
    atpid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (atpid ASC),
    atpactionTime DATETIME2(7) NOT NULL,
    atpstartTime DATETIME2(7) NOT NULL,
    atpendTime DATETIME2(7) NOT NULL,
    atpterminalCount INT NULL,
    atpserverCount INT NULL,
    atpflag INT NULL,
    atpreservedInit INT NULL,
    atpreservedFloat float NULL,
    atpreservedChar NVARCHAR(30) NULL,
    fkdevID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceDevice(devID),
    atpDis BIT NOT NULL DEFAULT(0),
    atpUsrIns INT NULL,
    atpTimIns DATETIME NULL DEFAULT(GETDATE()),
    atpUsrUpd INT NULL,
    atpTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendanceTransactionProof_Device ON dbo.tblAttendanceTransactionProof(fkdevID);
-- ================================================================================================
-- 📄 Table: tblAttendancePayloadOvertime, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendancePayloadOvertime(
    aplotid NVARCHAR(36) NOT NULL PRIMARY KEY CLUSTERED (aplotid ASC),
    aplotnormalWt INT NULL,
    aplotnormalOt INT NULL,
    aplotweekendOt INT NULL,
    aplotholidayOt INT NULL,
    aplotLv1 INT NULL,
    aplotLv2 INT NULL,
    aplotLv3 INT NULL,
    aplottotalOt INT NULL ,
    aplotDis BIT NOT NULL DEFAULT(0),
    aplotUsrIns INT NULL,
    aplotTimIns DATETIME NULL DEFAULT(GETDATE()),
    aplotUsrUpd INT NULL,
    aplotTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 Table: tblAttendancePayloadTimeCard, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendancePayloadTimeCard(
    ptcid char(32) NOT NULL PRIMARY KEY CLUSTERED (ptcid ASC),
    ptcattDate date NOT NULL,
    ptcweek INT NOT NULL,
    ptcweekday INT NOT NULL,
    ptcdateType INT NOT NULL,
    ptctimeTableAlias NVARCHAR(50) NOT NULL,
    ptccheckIn DATETIME2(7) NOT NULL,
    ptccheckOut DATETIME2(7) NOT NULL,
    ptcworkDay numeric(4, 1) NOT NULL,
    ptcclockIn DATETIME2(7) NULL,
    ptcclockOut DATETIME2(7) NULL,
    ptcbreakOut DATETIME2(7) NULL,
    ptcbreakIn DATETIME2(7) NULL,
    ptclockDown bit NOT NULL,
    ptcpresent INT NOT NULL,
    ptcfullAttendance INT NOT NULL,
    ptcpayload NVARCHAR(max) NULL,
    fkempId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkInTransId INT NULL FOREIGN KEY REFERENCES dbo.tblTemperatureTransaction(tmtid),
    fkoutTransId INT NULL FOREIGN KEY REFERENCES dbo.tblTemperatureTransaction(tmtid),
    fkshfID  INT NULL FOREIGN KEY REFERENCES dbo.tblShift(shfID),
    ptcDis BIT NOT NULL DEFAULT(0),
    ptcUsrIns INT NULL,
    ptcTimIns DATETIME NULL DEFAULT(GETDATE()),
    ptcUsrUpd INT NULL,
    ptcTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendancePayloadTimeCard_Employee ON dbo.tblAttendancePayloadTimeCard(fkempId);
-- ================================================================================================
-- 📄 Table: tblAttendancePayloadAttCode, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendancePayloadAttCode(
    pacid char(32) NOT NULL PRIMARY KEY CLUSTERED (pacid ASC),
    pacattDate date NOT NULL,
    pacweek INT NOT NULL,
    pacweekday INT NOT NULL,
    pacattCodeAlias NVARCHAR(50) NOT NULL,
    pacattCodeSymbol NVARCHAR(20) NULL,
    pacduration INT NOT NULL,
    pacworkday numeric(4, 1) NOT NULL,
    pachours numeric(6, 1) NOT NULL,
    pacminutes numeric(8, 1) NOT NULL,
    pacisWeekly bit NOT NULL,
    fkapcid INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendancePayCode(apcid),
    fkempId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkshfID INT NULL FOREIGN KEY REFERENCES dbo.tblShift(shfID),
    fkptcid char(32) NULL FOREIGN KEY REFERENCES dbo.tblAttendancePayloadTimeCard(ptcid) ,
    pactDis BIT NOT NULL DEFAULT(0),
    pacUsrIns INT NULL,
    pacTimIns DATETIME NULL DEFAULT(GETDATE()),
    pacUsrUpd INT NULL,
    pacTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendancePayloadAttCode_Employee ON dbo.tblAttendancePayloadAttCode(fkempId);
-- ================================================================================================
-- 📄 Table: tblAttendanceBreakTime, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceBreakTime(
    abrid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (abrid ASC),
    abralias NVARCHAR(50) NOT NULL,
    abrperiodStart time(7) NOT NULL,
    abrduration INT NOT NULL,
    abrendMargin INT NOT NULL,
    abrfuncKey INT NOT NULL,
    abravailableIntervalType INT NOT NULL,
    abravailableInterval INT NOT NULL,
    abrmultiplePunch INT NOT NULL,
    abrcalcType INT NOT NULL,
    abrminimumDuration INT NULL,
    abrearlyIn INT NOT NULL,
    abrlateIn INT NOT NULL,
    abrprofitRule bit NOT NULL,
    abrminEarlyIn INT NOT NULL,
    abrlossRule bit NOT NULL,
    abrminLateIn INT NOT NULL,
    abrwithSalary INT NOT NULL,
    fkcomID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    fklossapcid INT NULL FOREIGN KEY REFERENCES dbo.tblAttendancePayCode(apcid),
    fkprofitapcid INT NULL FOREIGN KEY REFERENCES dbo.tblAttendancePayCode(apcid),
    abrDis BIT NOT NULL DEFAULT(0),
    abrUsrIns INT NULL,
    abrTimIns DATETIME NULL DEFAULT(GETDATE()),
    abrUsrUpd INT NULL,
    abrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendanceBreakTime_alias ON dbo.tblAttendanceBreakTime(abralias);
-- ================================================================================================
-- 📄 Table: tblAttendancePayloadBase, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendancePayloadBase(
    aplbid NVARCHAR(36) NOT NULL PRIMARY KEY CLUSTERED (aplbid ASC),
    aplbattDate date NULL,
    aplbweekday INT NULL,
    aplbcheckIn DATETIME2(7) NULL,
    aplbcheckOut DATETIME2(7) NULL,
    aplbduration INT NULL,
    aplbdutyDuration INT NULL,
    aplbworkDay float NOT NULL,
    aplbclockIn DATETIME2(7) NULL,
    aplbclockOut DATETIME2(7) NULL,
    aplbtotalTime INT NULL,
    aplbdutyWorked INT NULL,
    aplbactualWorked INT NULL,
    aplbunscheduled INT NULL,
    aplbremaining INT NULL,
    aplbtotalWorked INT NULL,
    aplblate INT NULL,
    aplbearlyLeave INT NULL,
    aplbshort INT NULL,
    aplbabsent INT NULL,
    aplbleave INT NULL,
    aplbexception NVARCHAR(50) NULL,
    aplbdayOff INT NOT NULL,
    aplbbreakTimeId NVARCHAR(36) NULL,
    fkempId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empid),
    fkaplotid NVARCHAR(36) NULL FOREIGN KEY REFERENCES dbo.tblAttendancePayloadOvertime(aplotid),
    fkshfID INT NULL FOREIGN KEY REFERENCES dbo.tblShift(shfid),
    aplbDis BIT NOT NULL DEFAULT(0),
    aplbUsrIns INT NULL,
    aplbTimIns DATETIME NULL DEFAULT(GETDATE()),
    aplbUsrUpd INT NULL,
    aplbTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendancePayloadBase_Employee ON dbo.tblAttendancePayloadBase(fkempId);
-- ================================================================================================
-- 📄 Table: tblAttendancePayloadBreak, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendancePayloadBreak(
    pbrid NVARCHAR(36) NOT NULL PRIMARY KEY CLUSTERED (pbrid ASC),
    pbrbreakOut DATETIME2(7) NULL,
    pbrbreakIn DATETIME2(7) NULL,
    pbrduration INT NULL,
    pbrtaken INT NULL,
    pbractualDuration INT NULL,
    pbrearlyIn INT NULL,
    pbrlateIn INT NULL,
    pbrlate INT NULL,
    pbrearlyLeave INT NULL,
    pbrabsent INT NULL,
    pbrworkTime INT NULL,
    pbrovertime INT NULL,
    pbrweekendOt INT NULL,
    pbrholidayOt INT NULL,
    pbrDis BIT NOT NULL DEFAULT(0),
    pbrUsrIns INT NULL,
    pbrTimIns DATETIME NULL DEFAULT(GETDATE()),
    pbrUsrUpd INT NULL,
    pbrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAttendancePayloadBreak_BreakOut ON dbo.tblAttendancePayloadBreak (pbrbreakOut);
CREATE NONCLUSTERED INDEX IX_tblAttendancePayloadBreak_BreakIn ON dbo.tblAttendancePayloadBreak (pbrbreakIn);
CREATE NONCLUSTERED INDEX IX_tblAttendancePayloadBreak_BreakRange ON dbo.tblAttendancePayloadBreak (pbrbreakOut, pbrbreakIn);
-- ================================================================================================
-- 📄 Table: tblAttendancePayloadEffectPunch, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendancePayloadEffectPunch(
    pepid char(32) NOT NULL PRIMARY KEY CLUSTERED (pepid ASC),
    pepattDate date NOT NULL,
    peppunchDatetime DATETIME2(7) NOT NULL,
    peppunchDate date NOT NULL,
    peppunchTime time(7) NOT NULL,
    pepweek INT NOT NULL,
    pepweekday INT NOT NULL,
    pepworkCode NVARCHAR(20) NOT NULL,
    peppunchState NVARCHAR(5) NOT NULL,
    pepadjustState NVARCHAR(5) NOT NULL,
    fkempId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empid),
    fkshfId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblShift(shfid),
    fktmtid INT NOT NULL FOREIGN KEY REFERENCES dbo.tblTemperatureTransaction(tmtid),
    pepDis BIT NOT NULL DEFAULT(0),
    pepUsrIns INT NULL,
    pepTimIns DATETIME NULL DEFAULT(GETDATE()),
    pepUsrUpd INT NULL,
    pepTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendancePayloadEffectPunch_Employee ON dbo.tblAttendancePayloadEffectPunch(fkempId);
CREATE INDEX IX_tblAttendancePayloadEffectPunch_Date ON dbo.tblAttendancePayloadEffectPunch(pepattDate);
-- ================================================================================================
-- 📄 Table: tblAttendancePayloadException, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendancePayloadException(
    pexid NVARCHAR(36) NOT NULL PRIMARY KEY CLUSTERED (pexid ASC),
    pexstartTime DATETIME2(7) NOT NULL,
    pexendTime DATETIME2(7) NOT NULL,
    pexduration INT NULL,
    pexdays float NULL,
    pexdataType INT NOT NULL,
    pexdescription NVARCHAR(50) NULL,
    fkacdid NVARCHAR(36) NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendancePayloadBase(aplbid),
    fkaplbid INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceCode(acdid),
    pexDis BIT NOT NULL DEFAULT(0),
    pexUsrIns INT NULL,
    pexTimIns DATETIME NULL DEFAULT(GETDATE()),
    pexUsrUpd INT NULL,
    pexTimUpd DATETIME NULL DEFAULT(GETDATE()) 
);
CREATE NONCLUSTERED INDEX IX_tblAttendancePayloadException_StartTime ON dbo.tblAttendancePayloadException (pexstartTime);
CREATE NONCLUSTERED INDEX IX_tblAttendancePayloadException_EndTime ON dbo.tblAttendancePayloadException (pexendTime);
CREATE NONCLUSTERED INDEX IX_tblAttendancePayloadException_DateRange ON dbo.tblAttendancePayloadException (pexstartTime, pexendTime);
CREATE NONCLUSTERED INDEX IX_tblAttendancePayloadException_DataType ON dbo.tblAttendancePayloadException (pexdataType);
CREATE NONCLUSTERED INDEX IX_tblAttendancePayloadException_ItemID ON dbo.tblAttendancePayloadException (fkaplbid);
CREATE NONCLUSTERED INDEX IX_tblAttendancePayloadException_ScheduleID ON dbo.tblAttendancePayloadException (fkacdid);
-- ================================================================================================
-- 📄 Table: tblAttendancePayloadMultiPunchSet, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendancePayloadMultiPunchSet(
    pmsid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (pmsid ASC),
    pmsattDate date NOT NULL,
    pmsweekday INT NULL,
    pmsdataIndex INT NOT NULL,
    pmsclockIn DATETIME2(7) NULL,
    fktmtInid INT NULL FOREIGN KEY REFERENCES dbo.tblTemperatureTransaction(tmtid),
    pmsclockOut DATETIME2(7) NULL,
    fktmtOutid INT NULL FOREIGN KEY REFERENCES dbo.tblTemperatureTransaction(tmtid),
    pmstotalTime INT NULL,
    pmsworkedTime INT NULL,
    pmsdataType INT NOT NULL,
    fkempId INT NOT NULL  FOREIGN KEY REFERENCES dbo.tblEmployee(empId),
    fkshfId INT NULL FOREIGN KEY REFERENCES dbo.tblShift(shfid),
    pmsDis BIT NOT NULL DEFAULT(0),
    pmsUsrIns INT NULL,
    pmsTimIns DATETIME NULL DEFAULT(GETDATE()),
    pmsUsrUpd INT NULL,
    pmsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendancePayloadMultiPunchSet_Employee ON dbo.tblAttendancePayloadMultiPunchSet(fkempId);
CREATE INDEX IX_tblAttendancePayloadMultiPunchSet_Date ON dbo.tblAttendancePayloadMultiPunchSet(pmsattDate);
-- ================================================================================================
-- 📄 Table: tblAttendancePayloadPairing, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendancePayloadPairing(
    ppaid char(32) NOT NULL PRIMARY KEY CLUSTERED (ppaid ASC),
    ppastamp bigINT NOT NULL,
    ppaattDate date NOT NULL,
    ppaweek INT NOT NULL,
    ppaweekday INT NOT NULL,
    ppadataType INT NOT NULL,
    ppaclockIn DATETIME2(7) NULL,
    ppainDate date NULL,
    ppaINTime time(7) NULL,
    ppaclockOut DATETIME2(7) NULL,
    ppaoutDate date NULL,
    ppaoutTime time(7) NULL,
    ppaduration INT NOT NULL,
    ppaworkedDuration INT NOT NULL,
    ppadataIndex INT NOT NULL,
    ppaworkday numeric(4, 1) NOT NULL,
    fkempId INT NOT NULL  FOREIGN KEY REFERENCES dbo.tblEmployee(empId),
    fktmtInid INT NOT NULL FOREIGN KEY REFERENCES dbo.tblTemperatureTransaction(tmtid),
    fktmtOutid INT NOT NULL FOREIGN KEY REFERENCES dbo.tblTemperatureTransaction(tmtid),
    fkapcid INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendancePayCode(apcid),
    fkshfId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblShift(shfid),
    ppaDis BIT NOT NULL DEFAULT(0),
    ppaUsrIns INT NULL,
    ppaTimIns DATETIME NULL DEFAULT(GETDATE()),
    ppaUsrUpd INT NULL,
    ppaTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendancePayloadPairing_Employee ON dbo.tblAttendancePayloadPairing(fkempId);
CREATE INDEX IX_tblAttendancePayloadPairing_Date ON dbo.tblAttendancePayloadPairing(ppaattDate);
-- ================================================================================================
-- 📄 Table: tblAttendancePayloadPayCode, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendancePayloadPayCode(
    aplpid char(32) NOT NULL PRIMARY KEY CLUSTERED (aplpid ASC),
    aplpattDate date NOT NULL,
    aplpweek INT NOT NULL,
    aplpweekday INT NOT NULL,
    aplppayCodeAlias NVARCHAR(50) NOT NULL,
    aplppayCodeSymbol NVARCHAR(20) NULL,
    aplpduration INT NOT NULL,
    aplpworkday numeric(4, 1) NOT NULL,
    aplphours numeric(6, 1) NOT NULL,
    aplpminutes numeric(8, 1) NOT NULL,
    aplpisException INT NOT NULL,
    aplpisWeekly bit NOT NULL,
    aplpyear INT NOT NULL,
    fkempId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkapcid INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendancePayCode(apcid),
    fkshfID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblShift(shfID),
    fkptcid char(32) NULL FOREIGN KEY REFERENCES dbo.tblAttendancePayloadTimeCard(ptcid),
    aplpDis BIT NOT NULL DEFAULT(0),
    aplpUsrIns INT NULL,
    aplpTimIns DATETIME NULL DEFAULT(GETDATE()),
    aplpUsrUpd INT NULL,
    aplpTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendancePayloadPayCode_Employee ON dbo.tblAttendancePayloadPayCode(fkempId);
CREATE INDEX IX_tblAttendancePayloadPayCode_Date ON dbo.tblAttendancePayloadPayCode(aplpattDate);
CREATE INDEX IX_tblAttendancePayloadPayCode_PayCode ON dbo.tblAttendancePayloadPayCode(fkapcid);
CREATE INDEX IX_tblAttendancePayloadPayCode_TimeCard ON dbo.tblAttendancePayloadPayCode(fkptcid);
-- ================================================================================================
-- 📄 Table: tblAttendancePayloadPunch, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendancePayloadPunch(
    ppnid NVARCHAR(36) NOT NULL PRIMARY KEY CLUSTERED (ppnid ASC),
    ppnattDate date NULL,
    ppncorrectState NVARCHAR(3) NULL,
    fkempId INT NOT NULL  FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fktmtid INT NULL FOREIGN KEY REFERENCES dbo.tblTemperatureTransaction(tmtid),
    fkaplbid NVARCHAR(36) NULL FOREIGN KEY REFERENCES dbo.tblAttendancePayloadBase(aplbid),
    ppntDis BIT NOT NULL DEFAULT(0),
    ppnUsrIns INT NULL,
    ppnTimIns DATETIME NULL DEFAULT(GETDATE()),
    ppnUsrUpd INT NULL,
    ppnTimUpd DATETIME NULL DEFAULT(GETDATE()) 
);
CREATE INDEX IX_tblAttendancePayloadPunch_Employee ON dbo.tblAttendancePayloadPunch(fkempId);
CREATE INDEX IX_tblAttendancePayloadPunch_Date ON dbo.tblAttendancePayloadPunch(ppnattDate);
CREATE INDEX IX_tblAttendancePayloadPunch_OriginalTrans ON dbo.tblAttendancePayloadPunch(fktmtid);
-- ================================================================================================
-- 📄 Table: tblAttendancePolicy, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendancePolicy(
    aplid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (aplid ASC),
    aplcreateTime DATETIME2(7) NULL,
    aplcreateUser NVARCHAR(150) NULL,
    aplchangeTime DATETIME2(7) NULL,
    aplchangeUser NVARCHAR(150) NULL,
    aplstatus INT NOT NULL DEFAULT(0),
    apluseOt INT NOT NULL,
    aplweekend1 INT NOT NULL,
    aplweekend2 INT NOT NULL,
    aplstartOfWeek INT NOT NULL,
    aplmaxHrs numeric(4, 1) NOT NULL,
    apldayChange time(7) NOT NULL,
    fkaplparingRule INT NOT NULL,
    fkaplovertimePolicy INT NOT NULL,
    aplpunchPeriod INT NOT NULL,
    fkapldailyOt bit NOT NULL,
    fkapldailyOtRule char(32) NULL,
    fkaplweeklyOt bit NOT NULL,
    fkaplweeklyOtRule char(32) NULL,
    fkaplweekendOt bit NOT NULL,
    fkaplweekendOtRule char(32) NULL,
    fkaplholidayOt bit NOT NULL,
    fkaplholidayOtRule char(32) NULL,
    apllateIn2absence INT NOT NULL,
    aplearlyOut2absence INT NOT NULL,
    aplmissIn INT NOT NULL,
    apllateInHrs INT NOT NULL,
    aplmissOut INT NOT NULL,
    aplearlyOutHrs INT NOT NULL,
    aplrequireCapture bit NOT NULL,
    aplrequireWorkCode bit NOT NULL,
    aplrequirePunchState bit NOT NULL,
    aplmaxLateIn INT NOT NULL,
    aplmaxEarlyOut INT NOT NULL,
    aplmaxAbsent INT NOT NULL,
    aplglobalFrequency INT NOT NULL,
    aplglobalSendDay INT NOT NULL,
    aplemailSendTime time(7) NOT NULL,
    aplsendingDay INT NOT NULL,
    aplweekend1ColorSetting NVARCHAR(30) NULL,
    aplweekend2ColorSetting NVARCHAR(30) NULL,
    aplenableCompensatory bit NOT NULL,
    fkaplbotUid NVARCHAR(100) NULL,
    fkapcid INT NULL FOREIGN KEY REFERENCES dbo.tblAttendancePayCode(apcid),
    aplDis BIT NOT NULL DEFAULT(0),
    aplUsrIns INT NULL,
    aplTimIns DATETIME NULL DEFAULT(GETDATE()),
    aplUsrUpd INT NULL,
    aplTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAttendancePolicy_Status ON dbo.tblAttendancePolicy (aplstatus);
CREATE NONCLUSTERED INDEX IX_tblAttendancePolicy_UseOT ON dbo.tblAttendancePolicy (apluseOt);
CREATE NONCLUSTERED INDEX IX_tblAttendancePolicy_OTPayCode ON dbo.tblAttendancePolicy (fkapcid);
CREATE NONCLUSTERED INDEX IX_tblAttendancePolicy_DailyOtRule ON dbo.tblAttendancePolicy (fkapldailyOtRule);
CREATE NONCLUSTERED INDEX IX_tblAttendancePolicy_WeeklyOtRule ON dbo.tblAttendancePolicy (fkaplweeklyOtRule);
CREATE NONCLUSTERED INDEX IX_tblAttendancePolicy_WeekendOtRule ON dbo.tblAttendancePolicy (fkaplweekendOtRule);
CREATE NONCLUSTERED INDEX IX_tblAttendancePolicy_HolidayOtRule ON dbo.tblAttendancePolicy (fkaplholidayOtRule);
-- ================================================================================================
-- 📄 Table: tblAttendanceReportSetting, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceReportSetting(
    arsid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (arsid ASC),
    arsfilterByHireDate bit NOT NULL,
    arsresignEmp INT NOT NULL,
    arsshortDate INT NOT NULL,
    arsshortTime INT NOT NULL,
    arsautoCalculate bit NOT NULL,
    arscalculateTime time(7) NULL,
    arsDis BIT NOT NULL DEFAULT(0),
    arsUsrIns INT NULL,
    arsTimIns DATETIME NULL DEFAULT(GETDATE()),
    arsUsrUpd INT NULL,
    arsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAttendanceReportSetting_HireDate ON dbo.tblAttendanceReportSetting (arsfilterByHireDate);
CREATE NONCLUSTERED INDEX IX_tblAttendanceReportSetting_AutoCalculate ON dbo.tblAttendanceReportSetting (arsautoCalculate);
CREATE NONCLUSTERED INDEX IX_tblAttendanceReportSetting_CalculateTime ON dbo.tblAttendanceReportSetting (arscalculateTime);
-- ================================================================================================
-- 📄 Table: tblAttendanceRule, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceRule(
    aruparamName NVARCHAR(20) NOT NULL PRIMARY KEY CLUSTERED (aruparamName ASC),
    aruparamValue NVARCHAR(max) NOT NULL,
    aruDis BIT NOT NULL DEFAULT(0),
    aruUsrIns INT NULL,
    aruTimIns DATETIME NULL CONSTRAINT DF_tblAttendanceRule_aruTimIns DEFAULT(GETDATE()),
    aruUsrUpd INT NULL,
    aruTimUpd DATETIME NULL CONSTRAINT DF_tblAttendanceRule_aruTimUpd DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 Table: tblEmployeeAttendanceSchedule, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeAttendanceSchedule(
    ascid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ascid ASC),
    ascstartDate date NOT NULL,
    ascendDate date NOT NULL,
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkshfID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblShift(shfID),
    ascDis BIT NOT NULL DEFAULT(0),
    ascUsrIns INT NULL,
    ascTimIns DATETIME NULL DEFAULT(GETDATE()),
    ascUsrUpd INT NULL,
    ascTimUpd DATETIME NULL DEFAULT(GETDATE()) 
);
CREATE INDEX IX_tblEmployeeAttendanceSchedule_Employee ON dbo.tblEmployeeAttendanceSchedule(fkempID);
-- ================================================================================================
-- 📄 Table: tblAttendanceShiftRule, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceShiftRule(
    ashid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ashid ASC),
    ashalias NVARCHAR(50) NOT NULL,
    ashcycleUnit INT NOT NULL,
    ashshiftCycle INT NOT NULL,
    ashworkWeekend bit NOT NULL,
    ashweekendType INT NOT NULL,
    ashworkDayOff bit NOT NULL,
    ashdayOffType INT NOT NULL,
    ashautoShift INT NOT NULL,
    ashenableOtRule bit NOT NULL,
    ashfrequency INT NOT NULL,
    ashotRule char(32) NULL,
    fkcomID INT NOT NULL FOREIGN KEY(fkcomID) REFERENCES dbo.tblCompany(ComID),
    ashDis BIT NOT NULL DEFAULT(0),
    ashUsrIns INT NULL,
    ashTimIns DATETIME NULL DEFAULT(GETDATE()),
    ashUsrUpd INT NULL,
    ashTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendanceShiftRule_alias ON dbo.tblAttendanceShiftRule(ashalias);
-- ================================================================================================
-- 📄 Table: tblAttendanceCalculateLastDate, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceCalculateLastDate(
    aldid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (aldid ASC),
    aldlastDate DATETIME2(7) NOT NULL,
    aldDis BIT NOT NULL DEFAULT(0),
    aldUsrIns INT NULL,
    aldTimIns DATETIME NULL DEFAULT(GETDATE()),
    aldUsrUpd INT NULL,
    aldTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAttendanceCalculateLastDate_LastDate ON dbo.tblAttendanceCalculateLastDate (aldlastDate);
-- ================================================================================================
-- 📄 Table: tblAttendanceCalculateTask, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceCalculateTask(
    actid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (actid ASC),
    fkempId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    actstartDate DATETIME2(7) NOT NULL,
    actendDate DATETIME2(7) NOT NULL,
    actevent NVARCHAR(128) NULL ,
    actDis BIT NOT NULL DEFAULT(0),
    actUsrIns INT NULL,
    actTimIns DATETIME NULL DEFAULT(GETDATE()),
    actUsrUpd INT NULL,
    actTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAttendanceCalculateTask_Emp ON dbo.tblAttendanceCalculateTask (fkempId);
CREATE NONCLUSTERED INDEX IX_tblAttendanceCalculateTask_StartDate ON dbo.tblAttendanceCalculateTask (actstartDate);
CREATE NONCLUSTERED INDEX IX_tblAttendanceCalculateTask_EndDate ON dbo.tblAttendanceCalculateTask (actendDate);
CREATE NONCLUSTERED INDEX IX_tblAttendanceCalculateTask_Emp_Date ON dbo.tblAttendanceCalculateTask (fkempId, actstartDate, actendDate);
-- ================================================================================================
-- 📄 Table: tblAttendanceTimeInterval, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceTimeInterval(
    atiid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (atiid ASC),
    atialias NVARCHAR(50) NOT NULL,
    atiuseMode INT NOT NULL,
    atiINTime time(7) NOT NULL,
    atiinAheadMargin INT NOT NULL,
    atiinAboveMargin INT NOT NULL,
    atioutAheadMargin INT NOT NULL,
    atioutAboveMargin INT NOT NULL,
    atiduration INT NOT NULL,
    atiinRequired INT NOT NULL,
    atioutRequired INT NOT NULL,
    atiallowLate INT NOT NULL,
    atiallowLeaveEarly INT NOT NULL,
    atiworkDay float NOT NULL,
    atiearlyIn INT NOT NULL,
    atiminEarlyIn INT NOT NULL,
    aticountEarlyInInterval bit NOT NULL,
    atilateOut INT NOT NULL,
    atiminLateOut INT NOT NULL,
    aticountLateOutInterval bit NOT NULL,
    atiovertimeLv INT NOT NULL,
    atiovertimeLv1 INT NOT NULL,
    atiovertimeLv2 INT NOT NULL,
    atiovertimeLv3 INT NOT NULL,
    atimultiplePunch INT NOT NULL,
    atiavailableIntervalType INT NOT NULL,
    atiavailableInterval INT NOT NULL,
    atiworkTimeDuration INT NOT NULL,
    atifuncKey INT NOT NULL,
    atiworkType INT NOT NULL,
    atidayChange time(7) NOT NULL,
    atienableEarlyIn bit NOT NULL,
    atienableLateOut bit NOT NULL,
    atienableOvertime bit NOT NULL,
    atiotRule char(32) NULL,
    aticolorSetting NVARCHAR(30) NULL,
    atienableMaxOtLimit bit NOT NULL,
    atimaxOtLimit INT NOT NULL,
    atiovertimePolicy INT NOT NULL,
    aticompensateDuration INT NOT NULL,
    fkComId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(Comid),
    fkapcId INT NULL FOREIGN KEY REFERENCES dbo.tblAttendancePayCode(apcid),
    atiDis BIT NOT NULL DEFAULT(0),
    atiUsrIns INT NULL,
    atiTimIns DATETIME NULL DEFAULT(GETDATE()),
    atiUsrUpd INT NULL,
    atiTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendanceTimeInterval_alias ON dbo.tblAttendanceTimeInterval(atialias);
-- ================================================================================================
-- 📄 Table: tblAttendanceChangeSchedule, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceChangeSchedule(
    acsworkflowinstancePtrId INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (acsworkflowinstancePtrId ASC),
    acsattDate date NOT NULL,
    acspreviousTimeINTerval NVARCHAR(100) NULL,
    acsapplyTime DATETIME2(7) NOT NULL,
    acsapplyReason NVARCHAR(200) NULL,
    acsattachment NVARCHAR(100) NULL,
    fkatiid INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceTimeInterval(atiid),
    acsDis BIT NOT NULL DEFAULT(0),
    acsUsrIns INT NULL,
    acsTimIns DATETIME NULL DEFAULT(GETDATE()),
    acsUsrUpd INT NULL,
    acsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAttendanceChangeSchedule_AttDate ON dbo.tblAttendanceChangeSchedule (acsattDate);
CREATE NONCLUSTERED INDEX IX_tblAttendanceChangeSchedule_ApplyTime ON dbo.tblAttendanceChangeSchedule (acsapplyTime);
CREATE NONCLUSTERED INDEX IX_tblAttendanceChangeSchedule_TimeInterval ON dbo.tblAttendanceChangeSchedule (fkatiid);
CREATE NONCLUSTERED INDEX IX_tblAttendanceChangeSchedule_AttDate_ApplyTime ON dbo.tblAttendanceChangeSchedule (acsattDate, acsapplyTime);
-- ================================================================================================
-- 📄 Table: tblAttendanceCustomReport, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceCustomReport(
    acrid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (acrid ASC),
    acrname NVARCHAR(100) NOT NULL,
    acrdescription NVARCHAR(max) NULL,
    acrdataSource NVARCHAR(50) NULL,
    acrdateRange NVARCHAR(50) NULL,
    acrselectedFields NVARCHAR(max) NOT NULL,
    acrcreatedAt DATETIME2(7) NOT NULL,
    acrupdatedAt DATETIME2(7) NOT NULL,
    acrDis BIT NOT NULL DEFAULT(0),
    acrUsrIns INT NULL,
    acrTimIns DATETIME NULL DEFAULT(GETDATE()),
    acrUsrUpd INT NULL,
    acrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAttendanceCustomReport_Name ON dbo.tblAttendanceCustomReport (acrname);
CREATE NONCLUSTERED INDEX IX_tblAttendanceCustomReport_DataSource ON dbo.tblAttendanceCustomReport (acrdataSource);
CREATE NONCLUSTERED INDEX IX_tblAttendanceCustomReport_DateRange ON dbo.tblAttendanceCustomReport (acrdateRange);
CREATE NONCLUSTERED INDEX IX_tblAttendanceCustomReport_CreatedAt ON dbo.tblAttendanceCustomReport (acrcreatedAt);
CREATE NONCLUSTERED INDEX IX_tblAttendanceCustomReport_UpdatedAt ON dbo.tblAttendanceCustomReport (acrupdatedAt);
-- ================================================================================================
-- 📄 Table: tblDepartmentAttendancePolicy, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDepartmentAttendancePolicy(
    adpid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (adpid ASC),
    adpcreateTime DATETIME2(7) NULL,
    adpcreateUser NVARCHAR(150) NULL,
    adpchangeTime DATETIME2(7) NULL,
    adpchangeUser NVARCHAR(150) NULL,
    adpstatus INT NOT NULL DEFAULT(0),
    adpuseOt INT NOT NULL,
    adpweekend1 INT NOT NULL,
    adpweekend2 INT NOT NULL,
    adpstartOfWeek INT NOT NULL,
    adpmaxHrs numeric(4, 1) NOT NULL,
    adpdayChange time(7) NOT NULL,
    adpparingRule INT NOT NULL,
    adpovertimePolicy INT NOT NULL,
    adppunchPeriod INT NOT NULL,
    adpdailyOt bit NOT NULL,
    adpdailyOtRule char(32) NULL,
    adpweeklyOt bit NOT NULL,
    adpweeklyOtRule char(32) NULL,
    adpweekendOt bit NOT NULL,
    adpweekendOtRule char(32) NULL,
    adpholidayOt bit NOT NULL,
    adpholidayOtRule char(32) NULL,
    adplateIn2absence INT NOT NULL,
    adpearlyOut2absence INT NOT NULL,
    adpmissIn INT NOT NULL,
    adplateInHrs INT NOT NULL,
    adpmissOut INT NOT NULL,
    adpearlyOutHrs INT NOT NULL,
    adprequireCapture bit NOT NULL,
    adprequireWorkCode bit NOT NULL,
    adprequirePunchState bit NOT NULL,
    adpmaxLateIn INT NOT NULL,
    adpmaxEarlyOut INT NOT NULL,
    adpmaxAbsent INT NOT NULL,
    adpdeptFrequency INT NOT NULL,
    adpdeptSendDay INT NOT NULL,
    adpemailSendTime time(7) NOT NULL,
    adpsendingDay INT NOT NULL,
    adpweekend1ColorSetting NVARCHAR(30) NULL,
    adpweekend2ColorSetting NVARCHAR(30) NULL,
    adpenableCompensatory bit NOT NULL,
    adpbotUid NVARCHAR(100) NULL,
    fkdptID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDepartment(dptID),
    fkapcid INT NULL FOREIGN KEY REFERENCES dbo.tblAttendancePayCode(apcid),
    adpDis BIT NOT NULL DEFAULT(0),
    adpUsrIns INT NULL,
    adpTimIns DATETIME NULL DEFAULT(GETDATE()),
    adpUsrUpd INT NULL,
    adpTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblDepartmentAttendancePolicy_Department ON dbo.tblDepartmentAttendancePolicy(fkdptID);
-- ================================================================================================
-- 📄 Table: tblDepartmentAttendanceSchedule, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDepartmentAttendanceSchedule(
    adsid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (adsid ASC),
    adscreateTime DATETIME2(7) NULL,
    adscreateUser NVARCHAR(150) NULL,
    adschangeTime DATETIME2(7) NULL,
    adschangeUser NVARCHAR(150) NULL,
    adsstatus INT NOT NULL DEFAULT(0),
    adsstartDate date NOT NULL,
    adsendDate date NOT NULL,
    fkdptID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDepartment(dptID),
    fkshfID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblShift(shfID),
    adsDis BIT NOT NULL DEFAULT(0),
    adsUsrIns INT NULL,
    adsTimIns DATETIME NULL DEFAULT(GETDATE()),
    adsUsrUpd INT NULL,
    adsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblDepartmentAttendanceSchedule_Department ON dbo.tblDepartmentAttendanceSchedule(fkdptID);
-- ================================================================================================
-- 📄 Table: tblDepartmentAttendanceRule, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDepartmentAttendanceRule(
    adrid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (adrid ASC),
    adralias NVARCHAR(50) NOT NULL,
    adrrule NVARCHAR(max) NULL,
    fkdptID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDepartment(dptID),
    adrDis BIT NOT NULL DEFAULT(0),
    adrUsrIns INT NULL,
    adrTimIns DATETIME NULL DEFAULT(GETDATE()),
    adrUsrUpd INT NULL,
    adrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblDepartmentAttendanceRule_Department ON dbo.tblDepartmentAttendanceRule(fkdptID);
CREATE INDEX IX_tblDepartmentAttendanceRule_alias ON dbo.tblDepartmentAttendanceRule(adralias);
-- ================================================================================================
-- 📄 Table: tblAttendanceGroupPolicy, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceGroupPolicy(
    agpid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (agpid ASC),
    agpcreateTime DATETIME2(7) NULL,
    agpcreateUser NVARCHAR(150) NULL,
    agpchangeTime DATETIME2(7) NULL,
    agpchangeUser NVARCHAR(150) NULL,
    agpstatus INT NOT NULL DEFAULT(0),
    agpuseOt INT NOT NULL,
    agpweekend1 INT NOT NULL,
    agpweekend2 INT NOT NULL,
    agpstartOfWeek INT NOT NULL,
    agpmaxHrs numeric(4, 1) NOT NULL,
    agpdayChange time(7) NOT NULL,
    agpparingRule INT NOT NULL,
    agpovertimePolicy INT NOT NULL,
    agppunchPeriod INT NOT NULL,
    agpdailyOt bit NOT NULL,
    agpdailyOtRule char(32) NULL,
    agpweeklyOt bit NOT NULL,
    agpweeklyOtRule char(32) NULL,
    agpweekendOt bit NOT NULL,
    agpweekendOtRule char(32) NULL,
    agpholidayOt bit NOT NULL,
    agpholidayOtRule char(32) NULL,
    agplateIn2absence INT NOT NULL,
    agpearlyOut2absence INT NOT NULL,
    agpmissIn INT NOT NULL,
    agplateInHrs INT NOT NULL,
    agpmissOut INT NOT NULL,
    agpearlyOutHrs INT NOT NULL,
    agprequireCapture bit NOT NULL,
    agprequireWorkCode bit NOT NULL,
    agprequirePunchState bit NOT NULL,
    agpmaxLateIn INT NOT NULL,
    agpmaxEarlyOut INT NOT NULL,
    agpmaxAbsent INT NOT NULL,
    agpgroupFrequency INT NOT NULL,
    agpgroupSendDay INT NOT NULL,
    agpemailSendTime time(7) NOT NULL,
    agpsendingDay INT NOT NULL,
    agpweekend1ColorSetting NVARCHAR(30) NULL,
    agpweekend2ColorSetting NVARCHAR(30) NULL,
    agpenableCompensatory bit NOT NULL,
    agpbotUid NVARCHAR(100) NULL,
    agpgroupEmailList NVARCHAR(250) NULL,
    fkshfID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblShift(shfID),
    fkagrid INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceGroup(agrId),
    fkapcid INT NULL FOREIGN KEY REFERENCES dbo.tblAttendancePayCode(apcid),
    agpDis BIT NOT NULL DEFAULT(0),
    agpUsrIns INT NULL,
    agpTimIns DATETIME NULL DEFAULT(GETDATE()),
    agpUsrUpd INT NULL,
    agpTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 Table: tblAttendanceGroupSchedule, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceGroupSchedule(
    agsid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (agsid ASC),
    agscreateTime DATETIME2(7) NULL,
    agscreateUser NVARCHAR(150) NULL,
    agschangeTime DATETIME2(7) NULL,
    agschangeUser NVARCHAR(150) NULL,
    agsstatus INT NOT NULL DEFAULT(0),
    agsstartDate date NOT NULL,
    agsendDate date NOT NULL,
    fkagrid INT NOT NULL FOREIGN KEY(fkagrid) REFERENCES dbo.tblAttendanceGroup(agrId),
    fkshfID INT NULL FOREIGN KEY(fkshfID) REFERENCES dbo.tblShift(shfID),
    agsDis BIT NOT NULL DEFAULT(0),
    agsUsrIns INT NULL,
    agsTimIns DATETIME NULL DEFAULT(GETDATE()),
    agsUsrUpd INT NULL,
    agsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAttendanceGroupSchedule_GroupID ON dbo.tblAttendanceGroupSchedule (fkagrid);
CREATE NONCLUSTERED INDEX IX_tblAttendanceGroupSchedule_Status ON dbo.tblAttendanceGroupSchedule (agsstatus);
CREATE NONCLUSTERED INDEX IX_tblAttendanceGroupSchedule_CreateTime ON dbo.tblAttendanceGroupSchedule (agscreateTime); 
CREATE NONCLUSTERED INDEX IX_tblAttendanceGroupSchedule_ChangeTime ON dbo.tblAttendanceGroupSchedule (agschangeTime);
-- ================================================================================================
-- 📄 Table: tblHolidayAttendanceRule, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblHolidayAttendanceRule(
    ahlid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ahlid ASC),
    ahlalias NVARCHAR(50) NOT NULL,
    ahlstartDate date NOT NULL,
    ahldurationDay INT NOT NULL,
    ahlendDate date NOT NULL,
    ahlenableOtRule bit NOT NULL,
    ahlotRule char(32) NULL,
    ahlcolorSetting NVARCHAR(30) NULL,
    fkagrId INT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceGroup(agrId),
    fkdptID INT NULL FOREIGN KEY REFERENCES dbo.tblDepartment(dptID),
    ahlDis BIT NOT NULL DEFAULT(0),
    ahlUsrIns INT NULL,
    ahlTimIns DATETIME NULL DEFAULT(GETDATE()),
    ahlUsrUpd INT NULL,
    ahlTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblHolidayAttendanceRule_Department ON dbo.tblHolidayAttendanceRule(fkdptID);
CREATE INDEX IX_tblHolidayAttendanceRule_alias ON dbo.tblHolidayAttendanceRule(ahlalias);
-- ================================================================================================
-- 📄 Table: tblAttendanceLeaveEngine, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceLeaveEngine(
    alvworkflowinstancePtrId INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (alvworkflowinstancePtrId ASC),
    alvstartTime DATETIME2(7) NOT NULL,
    alvendTime DATETIME2(7) NOT NULL,
    alvapplyReason NVARCHAR(max) NULL,
    alvapplyTime DATETIME2(7) NOT NULL,
    alvattachment NVARCHAR(100) NULL,
    alvleaveDay float NOT NULL,
    fkapcid INT NULL FOREIGN KEY REFERENCES dbo.tblAttendancePayCode(apcid),
    alvDis BIT NOT NULL DEFAULT(0),
    alvUsrIns INT NULL,
    alvTimIns DATETIME NULL DEFAULT(GETDATE()),
    alvUsrUpd INT NULL,
    alvTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAttendanceLeaveEngine_StartTime ON dbo.tblAttendanceLeaveEngine (alvstartTime);
CREATE NONCLUSTERED INDEX IX_tblAttendanceLeaveEngine_EndTime ON dbo.tblAttendanceLeaveEngine (alvendTime);
CREATE NONCLUSTERED INDEX IX_tblAttendanceLeaveEngine_ApplyTime ON dbo.tblAttendanceLeaveEngine (alvapplyTime);
CREATE NONCLUSTERED INDEX IX_tblAttendanceLeaveEngine_PayCodeID ON dbo.tblAttendanceLeaveEngine (fkapcid);
CREATE NONCLUSTERED INDEX IX_tblAttendanceLeaveEngine_Start_End ON dbo.tblAttendanceLeaveEngine (alvstartTime, alvendTime);
-- ================================================================================================
-- 📄 Table: tblAttendanceLeaveGroup, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceLeaveGroup(
    algid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (algid ASC),
    algcreateTime DATETIME2(7) NULL,
    algcreateUser NVARCHAR(150) NULL,
    algchangeTime DATETIME2(7) NULL,
    algchangeUser NVARCHAR(150) NULL,
    algstatus INT NOT NULL DEFAULT(0),
    algcode NVARCHAR(50) NOT NULL,
    algname NVARCHAR(100) NOT NULL,
    fkComId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    algDis BIT NOT NULL DEFAULT(0),
    algUsrIns INT NULL,
    algTimIns DATETIME NULL DEFAULT(GETDATE()),
    algUsrUpd INT NULL,
    algTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendanceLeaveGroup_code ON dbo.tblAttendanceLeaveGroup(algcode);
-- ================================================================================================
-- 📄 Table: tblAttendanceLeaveGroupDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceLeaveGroupDetail(
    agdid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (agdid ASC),
    agdcreateTime DATETIME2(7) NULL,
    agdcreateUser NVARCHAR(150) NULL,
    agdchangeTime DATETIME2(7) NULL,
    agdchangeUser NVARCHAR(150) NULL,
    agdstatus INT NOT NULL DEFAULT(0),
    agdleaveType INT NOT NULL,
    agdallowLeaveDay INT NOT NULL,
    agdminLeaveDay float NOT NULL,
    agddeductHolidayDay INT NOT NULL,
    agdleaveEntitlement INT NULL,
    agdleaveInterval INT NOT NULL,
    agdleaveDistributionTime INT NULL,
    agdstartDay NVARCHAR(5) NOT NULL,
    agdsetHireDay INT NOT NULL,
    agdallowExceedLimit INT NOT NULL,
    agdallowBalance INT NOT NULL,
    agdmaxBalance INT NULL,
    agdentitlementDetail NVARCHAR(999) NULL,
    fkalgid INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceLeaveGroup(algid),
    fkapcid INT NULL FOREIGN KEY REFERENCES dbo.tblAttendancePayCode(apcid),
    agdDis BIT NOT NULL DEFAULT(0),
    agdUsrIns INT NULL,
    agdTimIns DATETIME NULL DEFAULT(GETDATE()),
    agdUsrUpd INT NULL,
    agdTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAttendanceLeaveGroupDetail_LeaveGroupID ON dbo.tblAttendanceLeaveGroupDetail (fkalgid);
CREATE NONCLUSTERED INDEX IX_tblAttendanceLeaveGroupDetail_LeaveType ON dbo.tblAttendanceLeaveGroupDetail (agdleaveType);
CREATE NONCLUSTERED INDEX IX_tblAttendanceLeaveGroupDetail_PayCodeID ON dbo.tblAttendanceLeaveGroupDetail (fkapcid);
CREATE NONCLUSTERED INDEX IX_tblAttendanceLeaveGroupDetail_Status ON dbo.tblAttendanceLeaveGroupDetail (agdstatus);
CREATE NONCLUSTERED INDEX IX_tblAttendanceLeaveGroupDetail_CreateTime ON dbo.tblAttendanceLeaveGroupDetail (agdcreateTime);
CREATE NONCLUSTERED INDEX IX_tblAttendanceLeaveGroupDetail_ChangeTime ON dbo.tblAttendanceLeaveGroupDetail (agdchangeTime);
CREATE NONCLUSTERED INDEX IX_tblAttendanceLeaveGroupDetail_Group_LeaveType ON dbo.tblAttendanceLeaveGroupDetail (fkalgid, agdleaveType);
-- ================================================================================================
-- 📄 Table: tblAttendanceLeaveYearBalance, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceLeaveYearBalance(
    aybid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (aybid ASC),
    aybcreateTime DATETIME2(7) NULL,
    aybcreateUser NVARCHAR(150) NULL,
    aybchangeTime DATETIME2(7) NULL,
    aybchangeUser NVARCHAR(150) NULL,
    aybstatus INT NOT NULL DEFAULT(0),
    aybleaveType INT NULL,
    aybyear INT NULL,
    aybentitlementDays INT NULL,
    aybleaveDay float NULL,
    aybpreBalance INT NULL,
    fkempID INT NOT NULL FOREIGN KEY(fkapcid) REFERENCES dbo.tblEmployee(empid),
    fkapcid INT NULL FOREIGN KEY(fkapcid) REFERENCES dbo.tblAttendancePayCode(apcid),
    aybDis BIT NOT NULL DEFAULT(0),
    aybUsrIns INT NULL,
    aybTimIns DATETIME NULL DEFAULT(GETDATE()),
    aybUsrUpd INT NULL,
    aybTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendanceLeaveYearBalance_Employee ON dbo.tblAttendanceLeaveYearBalance(fkempID);
-- ================================================================================================
-- 📄 Table: tblAttendanceManualLog, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceManualLog(
    amlId INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (amlId ASC),
    amlpunchTime DATETIME2(7) NOT NULL,
    amlpunchState NVARCHAR(5) NOT NULL,
    amlapplyReason NVARCHAR(max) NULL,
    amlapplyTime DATETIME2(7) NOT NULL,
    amlattachment NVARCHAR(100) NULL,
    fkacdid INT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceCode(acdid),
    amlDis BIT NOT NULL DEFAULT(0),
    amlUsrIns INT NULL,
    amlTimIns DATETIME NULL DEFAULT(GETDATE()),
    amlUsrUpd INT NULL,
    amlTimUpd DATETIME NULL DEFAULT(GETDATE()) 
);
CREATE NONCLUSTERED INDEX IX_tblAttendanceManualLog_PunchTime ON dbo.tblAttendanceManualLog (amlpunchTime);
CREATE NONCLUSTERED INDEX IX_tblAttendanceManualLog_PunchState ON dbo.tblAttendanceManualLog (amlpunchState);
CREATE NONCLUSTERED INDEX IX_tblAttendanceManualLog_ApplyTime ON dbo.tblAttendanceManualLog (amlapplyTime);
CREATE NONCLUSTERED INDEX IX_tblAttendanceManualLog_WorkCodeID ON dbo.tblAttendanceManualLog (fkacdid);
-- ================================================================================================
-- 📄 Table: tblAttendanceReportParam, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceReportParam(
    arpparamName NVARCHAR(20) NOT NULL PRIMARY KEY CLUSTERED (arpparamName ASC),
    arpparamValue NVARCHAR(max) NOT NULL,
    arpDis BIT NOT NULL DEFAULT(0),
    arpUsrIns INT NULL,
    arpTimIns DATETIME NULL DEFAULT(GETDATE()),
    arpUsrUpd INT NULL,
    arpTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 Table: tblUser, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblUser(
    UsrId INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (usrId ASC),
    UsrName NVARCHAR(20) NOT NULL UNIQUE,
    UsrPass NVARCHAR(64) NOT NULL,
    fkEmpId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    UsrISDeleted BIT NOT NULL DEFAULT(0),
    UsrDis BIT NOT NULL DEFAULT(0),
    UsrIns INT NULL,
    UsrTimIns DATETIME NULL DEFAULT(GETDATE()),
    UsrUpd INT NULL,
    UsrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblUser_EmpId ON dbo.tblUser(fkEmpId);
CREATE INDEX IX_tblUser_IsDeleted ON dbo.tblUser(UsrISDeleted);
-- ================================================================================================
-- 📄 Table: tblAttendanceReportTemplate, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceReportTemplate(
    artid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (artid ASC),
    artcreateTime DATETIME2(7) NULL,
    artcreateUser NVARCHAR(150) NULL,
    artchangeTime DATETIME2(7) NULL,
    artchangeUser NVARCHAR(150) NULL,
    artstatus INT NOT NULL DEFAULT(0),
    artreport NVARCHAR(50) NOT NULL,
    arttemplateName NVARCHAR(50) NOT NULL,
    arttemplateValue NVARCHAR(max) NOT NULL,
    artisShare bit NOT NULL,
    artisAutoExport bit NOT NULL,
    artfixedDatePeriod bit NOT NULL,
    artlanguage NVARCHAR(10) NOT NULL,
    fkUsrId INT NULL FOREIGN KEY (fkUsrId) REFERENCES dbo.tblUser(UsrId),
    fkempId INT NULL FOREIGN KEY(fkempId) REFERENCES dbo.tblEmployee(empid),
    artDis BIT NOT NULL DEFAULT(0),
    artUsrIns INT NULL,
    artTimIns DATETIME NULL DEFAULT(GETDATE()),
    artUsrUpd INT NULL,
    artTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendanceReportTemplate_Employee ON dbo.tblAttendanceReportTemplate(fkempId);
-- ================================================================================================
-- 📄 Table: tblAttendanceShiftDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceShiftDetail(
    asdid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (asdid ASC),
    asdInTime time(7) NOT NULL,
    asdOutTime time(7) NOT NULL,
    asddayIndex INT NOT NULL,
    fkshfID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblShift(shfID),
    fkatiId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceTimeInterval(atiId),
    asdDis BIT NOT NULL DEFAULT(0),
    asdUsrIns INT NULL,
    asdTimIns DATETIME NULL DEFAULT(GETDATE()),
    asdUsrUpd INT NULL,
    asdTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAttendanceShiftDetail_fkshfID ON dbo.tblAttendanceShiftDetail (fkshfID);
CREATE NONCLUSTERED INDEX IX_tblAttendanceShiftDetail_TimeIntervalID ON dbo.tblAttendanceShiftDetail (fkatiId);
CREATE NONCLUSTERED INDEX IX_tblAttendanceShiftDetail_DayIndex ON dbo.tblAttendanceShiftDetail (asddayIndex);
CREATE NONCLUSTERED INDEX IX_tblAttendanceShiftDetail_Shift_Day ON dbo.tblAttendanceShiftDetail (fkshfID, asddayIndex);
CREATE NONCLUSTERED INDEX IX_tblAttendanceShiftDetail_Shift_Interval ON dbo.tblAttendanceShiftDetail (fkshfID, fkatiId);
-- ================================================================================================
-- 📄 Table: tblTemporaryAttendanceSchedule, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblTemporaryAttendanceSchedule(
    atsid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (atsid ASC),
    atscreateTime DATETIME2(7) NULL,
    atscreateUser NVARCHAR(150) NULL,
    atschangeTime DATETIME2(7) NULL,
    atschangeUser NVARCHAR(150) NULL,
    atsstatus INT NOT NULL DEFAULT(0),
    atsattDate date NOT NULL,
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkatiId INT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceTimeInterval(atiId),
    atsDis BIT NOT NULL DEFAULT(0),
    atsUsrIns INT NULL,
    atsTimIns DATETIME NULL DEFAULT(GETDATE()),
    atsUsrUpd INT NULL,
    atsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblTemporaryAttendanceSchedule_Employee ON dbo.tblTemporaryAttendanceSchedule(fkempID);
-- ================================================================================================
-- 📄 Table: tblAttendanceTempSchedule, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceTempSchedule(
    atmid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (atmid ASC),
    atmattDate date NULL,
    atmstartTime DATETIME2(7) NOT NULL,
    atmendTime DATETIME2(7) NOT NULL,
    atmruleFlag INT NOT NULL,
    atmworkType INT NOT NULL,
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    atiId INT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceTimeInterval(atiId),
    atmDis BIT NOT NULL DEFAULT(0),
    atmUsrIns INT NULL,
    atmTimIns DATETIME NULL DEFAULT(GETDATE()),
    atmUsrUpd INT NULL,
    atmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendanceTempSchedule_Employee ON dbo.tblAttendanceTempSchedule(fkempID);
-- ================================================================================================
-- 📄 Table: tblAttendanceTimeIntervalBreak, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceTimeIntervalBreak(
    atibid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (atibid ASC),
    fkatiid INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceTimeInterval(atiId),
    fkabrid INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceBreakTime(abrid),
    atibDis BIT NOT NULL DEFAULT(0),
    atibUsrIns INT NULL,
    atibTimIns DATETIME NULL DEFAULT(GETDATE()),
    atibUsrUpd INT NULL,
    atibTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAttendanceTimeIntervalBreak_TimeIntervalID ON dbo.tblAttendanceTimeIntervalBreak (fkatiid);
CREATE NONCLUSTERED INDEX IX_tblAttendanceTimeIntervalBreak_BreakTimeID ON dbo.tblAttendanceTimeIntervalBreak (fkabrid);
CREATE NONCLUSTERED INDEX IX_tblAttendanceTimeIntervalBreak_Interval_Break ON dbo.tblAttendanceTimeIntervalBreak (fkatiid, fkabrid);
-- ================================================================================================
-- 📄 Table: tblAttendanceTraining, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceTraining(
    atrnId INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (atrnId ASC),
    atrnstartTime DATETIME2(7) NOT NULL,
    atrnendTime DATETIME2(7) NOT NULL,
    atrnapplyTime DATETIME2(7) NOT NULL,
    atrnapplyReason NVARCHAR(max) NULL,
    atrnattachment NVARCHAR(100) NULL,
    fkacdid INT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceCode(acdid),
    atrnDis BIT NOT NULL DEFAULT(0),
    atrnUsrIns INT NULL,
    atrnTimIns DATETIME NULL DEFAULT(GETDATE()),
    atrnUsrUpd INT NULL,
    atrnTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAttendanceTraining_StartTime ON dbo.tblAttendanceTraining (atrnstartTime);
CREATE NONCLUSTERED INDEX IX_tblAttendanceTraining_EndTime  ON dbo.tblAttendanceTraining (atrnendTime);
CREATE NONCLUSTERED INDEX IX_tblAttendanceTraining_ApplyTime ON dbo.tblAttendanceTraining (atrnapplyTime);
CREATE NONCLUSTERED INDEX IX_tblAttendanceTraining_PayCodeID ON dbo.tblAttendanceTraining (fkacdid);
CREATE NONCLUSTERED INDEX IX_tblAttendanceTraining_Start_End ON dbo.tblAttendanceTraining (atrnstartTime, atrnendTime);
-- ================================================================================================
-- 📄 Table: tblAttendanceWebPunch, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceWebPunch(
    awpId INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (awpId ASC),
    awppunchTime DATETIME2(7) NOT NULL,
    awppunchState NVARCHAR(5) NOT NULL,
    fkacdid INT NULL FOREIGN KEY (fkacdid) REFERENCES dbo.tblAttendanceCode(acdid),
    awpapplyReason NVARCHAR(max) NULL,
    awpapplyTime DATETIME2(7) NOT NULL,
    awpverifyType INT NOT NULL,
    awpDis BIT NOT NULL DEFAULT(0),
    awpUsrIns INT NULL,
    awpTimIns DATETIME NULL DEFAULT(GETDATE()),
    awpUsrUpd INT NULL,
    awpTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAttendanceWebPunch_PunchTime ON dbo.tblAttendanceWebPunch (awppunchTime);
CREATE NONCLUSTERED INDEX IX_tblAttendanceWebPunch_PunchState ON dbo.tblAttendanceWebPunch (awppunchState);
CREATE NONCLUSTERED INDEX IX_tblAttendanceWebPunch_WorkCode ON dbo.tblAttendanceWebPunch (fkacdid);
CREATE NONCLUSTERED INDEX IX_tblAttendanceWebPunch_ApplyTime ON dbo.tblAttendanceWebPunch (awpapplyTime);
CREATE NONCLUSTERED INDEX IX_tblAttendanceWebPunch_VerifyType ON dbo.tblAttendanceWebPunch (awpverifyType);
CREATE NONCLUSTERED INDEX IX_tblAttendanceWebPunch_PunchTime_State ON dbo.tblAttendanceWebPunch (awppunchTime, awppunchState);
-- ================================================================================================
-- 📄 Table: tblEmployeeBiometric, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeBiometric(
    bioid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (bioid ASC),
    biocreateTime DATETIME2(7) NULL,
    biocreateUser NVARCHAR(150) NULL,
    biochangeTime DATETIME2(7) NULL,
    biochangeUser NVARCHAR(150) NULL,
    biostatus INT NOT NULL DEFAULT(0),
    biobioZtcCon NVARCHAR(max) NOT NULL,
    biobioNo INT NULL,
    biobioIndex INT NULL,
    biobioType INT NOT NULL,
    biomajorVer NVARCHAR(30) NOT NULL,
    biominorVer NVARCHAR(30) NOT NULL,
    biobioFormat INT NULL,
    biovalid INT NOT NULL,
    bioduress INT NOT NULL,
    bioupdateTime DATETIME2(7) NULL,
    biosn NVARCHAR(50) NULL,
    fkempID INT NOT NULL FOREIGN KEY(fkempID) REFERENCES dbo.tblEmployee(empID),
    bioDis BIT NOT NULL DEFAULT(0),
    bioUsrIns INT NULL,
    bioTimIns DATETIME NULL DEFAULT(GETDATE()),
    bioUsrUpd INT NULL,
    bioTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployeeBiometric_Employee ON dbo.tblEmployeeBiometric(fkempID);
-- ================================================================================================
-- 📄 Table: tblEmployeeBiometricPhoto, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeBiometricPhoto(
    bphid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (bphid ASC),
    bphcreateTime DATETIME2(7) NULL,
    bphcreateUser NVARCHAR(150) NULL,
    bphchangeTime DATETIME2(7) NULL,
    bphchangeUser NVARCHAR(150) NULL,
    bphstatus INT NOT NULL DEFAULT(0),
    bphfirstName NVARCHAR(100) NULL,
    bphlastName NVARCHAR(100) NULL,
    bphemail NVARCHAR(254) NULL,
    bphenrollSn NVARCHAR(50) NULL,
    bphregisterPhoto NVARCHAR(100) NOT NULL,
    bphregisterTime DATETIME2(7) NOT NULL,
    bphapprovalPhoto NVARCHAR(100) NULL,
    bphapprovalState INT NOT NULL,
    bphapprovalTime DATETIME2(7) NULL,
    bphremark NVARCHAR(100) NULL,
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    bphDis BIT NOT NULL DEFAULT(0),
    bphUsrIns INT NULL,
    bphTimIns DATETIME NULL DEFAULT(GETDATE()),
    bphUsrUpd INT NULL,
    bphTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployeeBiometricPhoto_Employee ON dbo.tblEmployeeBiometricPhoto(fkempID);
-- ================================================================================================
-- 📄 Table: tblDeviceModuleConfig, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDeviceModuleConfig(
    dmcid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (dmcid ASC),
    dmccreateTime DATETIME2(7) NULL,
    dmccreateUser NVARCHAR(150) NULL,
    dmcchangeTime DATETIME2(7) NULL,
    dmcchangeUser NVARCHAR(150) NULL,
    dmcstatus INT NOT NULL DEFAULT(0),
    dmcenableRegistration bit NOT NULL,
    dmcenableResignedFilter bit NOT NULL,
    dmcenableAutoAdd bit NOT NULL,
    dmcenableNameUpload bit NOT NULL,
    dmcenableNameDownload bit NOT NULL,
    dmcenableCardUpload bit NOT NULL,
    dmcencryption bit NOT NULL,
    dmctimezone INT NOT NULL,
    dmcglobalSetup bit NOT NULL,
    dmcheartbeat INT NOT NULL,
    dmctransferMode INT NOT NULL,
    dmctransferInterval INT NOT NULL,
    dmctransferTime NVARCHAR(100) NOT NULL,
    dmcsyncMode INT NOT NULL,
    dmcsyncTime NVARCHAR(100) NOT NULL,
    dmctransactionRetention INT NOT NULL,
    dmccommandRetention INT NOT NULL,
    dmcdevLogRetention INT NOT NULL,
    dmcuploadLogRetention INT NOT NULL,
    dmcuserNotificationLogRetention INT NOT NULL,
    dmcreportLogRetention INT NOT NULL,
    dmceditPolicy INT NOT NULL,
    dmcimportPolicy INT NOT NULL,
    dmcmobilePolicy INT NOT NULL,
    dmcdevicePolicy INT NOT NULL,
    dmcapiPolicy INT NOT NULL,
    dmcvisitorPolicy INT NOT NULL,
    dmcDis BIT NOT NULL DEFAULT(0),
    dmcUsrIns INT NULL,
    dmcTimIns DATETIME NULL DEFAULT(GETDATE()),
    dmcUsrUpd INT NULL,
    dmcTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblDeviceModuleConfig_Status ON dbo.tblDeviceModuleConfig (dmcstatus);
CREATE NONCLUSTERED INDEX IX_tblDeviceModuleConfig_CreateTime ON dbo.tblDeviceModuleConfig (dmccreateTime);
CREATE NONCLUSTERED INDEX IX_tblDeviceModuleConfig_ChangeTime ON dbo.tblDeviceModuleConfig (dmcchangeTime);
CREATE NONCLUSTERED INDEX IX_tblDeviceModuleConfig_Timezone ON dbo.tblDeviceModuleConfig (dmctimezone);
CREATE NONCLUSTERED INDEX IX_tblDeviceModuleConfig_TransferMode ON dbo.tblDeviceModuleConfig (dmctransferMode);
CREATE NONCLUSTERED INDEX IX_tblDeviceModuleConfig_SyncMode ON dbo.tblDeviceModuleConfig (dmcsyncMode);
CREATE NONCLUSTERED INDEX IX_tblDeviceModuleConfig_GlobalSetup ON dbo.tblDeviceModuleConfig (dmcglobalSetup);
-- ================================================================================================
-- 📄 Table: tblDeviceErrorCommandLog, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDeviceErrorCommandLog(
    eclid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (eclid ASC),
    eclerrorCode NVARCHAR(16) NULL,
    eclerrorMsg NVARCHAR(50) NULL,
    ecldataOrigin NVARCHAR(max) NULL,
    eclcmd NVARCHAR(50) NULL,
    ecladditional NVARCHAR(max) NULL,
    ecluploadTime DATETIME2(7) NOT NULL,
    fkdevID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceDevice(devID),
    eclDis BIT NOT NULL DEFAULT(0),
    eclUsrIns INT NULL,
    eclTimIns DATETIME NULL DEFAULT(GETDATE()),
    eclUsrUpd INT NULL,
    eclTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblDeviceErrorCommandLog_Device ON dbo.tblDeviceErrorCommandLog(fkdevID);
-- ================================================================================================
-- 📄 Table: tblDeviceShortMessage, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDeviceShortMessage(
    sumid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (sumid ASC),
    summessage NVARCHAR(max) NOT NULL,
    sumstartTime DATETIME2(7) NOT NULL,
    sumduration INT NOT NULL,
    summsgType NVARCHAR(5) NOT NULL,
    sumDis BIT NOT NULL DEFAULT(0),
    sumUsrIns INT NULL,
    sumTimIns DATETIME NULL DEFAULT(GETDATE()),
    sumUsrUpd INT NULL,
    sumTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblDeviceShortMessage_StartTime ON dbo.tblDeviceShortMessage (sumstartTime);
CREATE NONCLUSTERED INDEX IX_tblDeviceShortMessage_MsgType ON dbo.tblDeviceShortMessage (summsgType);
CREATE NONCLUSTERED INDEX IX_tblDeviceShortMessage_StartTime_Type ON dbo.tblDeviceShortMessage (sumstartTime, summsgType);
-- ================================================================================================
-- 📄 Table: tblDevicePrivateMessage, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDevicePrivateMessage(
    pvmid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (pvmid ASC),
    pvmcreateTime DATETIME2(7) NULL,
    pvmcreateUser NVARCHAR(150) NULL,
    pvmchangeTime DATETIME2(7) NULL,
    pvmchangeUser NVARCHAR(150) NULL,
    pvmstatus INT NOT NULL DEFAULT(0),
    pvmlastSend DATETIME2(7) NULL,
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fksumid INT NULL FOREIGN KEY REFERENCES dbo.tblDeviceShortMessage(sumid),
    pvmDis BIT NOT NULL DEFAULT(0),
    pvmUsrIns INT NULL,
    pvmTimIns DATETIME NULL DEFAULT(GETDATE()),
    pvmUsrUpd INT NULL,
    pvmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblDevicePrivateMessage_Employee ON dbo.tblDevicePrivateMessage(fkempID);
-- ================================================================================================
-- 📄 Table: tblDevicePublicMessage, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDevicePublicMessage(
    pumid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (pumid ASC),
    pumcreateTime DATETIME2(7) NULL,
    pumcreateUser NVARCHAR(150) NULL,
    pumchangeTime DATETIME2(7) NULL,
    pumchangeUser NVARCHAR(150) NULL,
    pumstatus INT NOT NULL DEFAULT(0),
    pumlastSend DATETIME2(7) NULL,
    fksumid INT NULL FOREIGN KEY REFERENCES dbo.tblDeviceShortMessage(sumid),
    fkdevID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceDevice(devID),
    pumDis BIT NOT NULL DEFAULT(0),
    pumUsrIns INT NULL,
    pumTimIns DATETIME NULL DEFAULT(GETDATE()),
    pumUsrUpd INT NULL,
    pumTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblDevicePublicMessage_Device ON dbo.tblDevicePublicMessage(fkdevID);
-- ================================================================================================
-- 📄 Table: tblDeviceCommand, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDeviceCommand(
    tcmid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (tcmid ASC),
    tcmcontent NVARCHAR(max) NOT NULL,
    tcmcommitTime DATETIME2(7) NOT NULL,
    tcmtransferTime DATETIME2(7) NULL,
    tcmreturnTime DATETIME2(7) NULL,
    tcmreturnValue INT NULL,
    tcmpackage INT NULL,
    fkdevID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceDevice(devID),
    tcmDis BIT NOT NULL DEFAULT(0),
    tcmUsrIns INT NULL,
    tcmTimIns DATETIME NULL DEFAULT(GETDATE()),
    tcmUsrUpd INT NULL,
    tcmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblDeviceCommand_Device ON dbo.tblDeviceCommand(fkdevID);
-- ================================================================================================
-- 📄 Table: tblDeviceCommandLog, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDeviceCommandLog(
    tclid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (tclid ASC),
    tclcontent NVARCHAR(max) NOT NULL,
    tclcommitTime DATETIME2(7) NOT NULL,
    tcltransferTime DATETIME2(7) NULL,
    tclreturnTime DATETIME2(7) NULL,
    tclreturnValue INT NULL,
    tclpackage INT NULL,
    fkdevID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceDevice(devID),
    tclDis BIT NOT NULL DEFAULT(0),
    tclUsrIns INT NULL,
    tclTimIns DATETIME NULL DEFAULT(GETDATE()),
    tclUsrUpd INT NULL,
    tclTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblDeviceCommandLog_Device ON dbo.tblDeviceCommandLog(fkdevID);
-- ================================================================================================
-- 📄 Table: tblEmployeeDevice, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeDevice(
    temid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (temid ASC),
    temterminalSn NVARCHAR(50) NOT NULL,
    temempCode NVARCHAR(20) NOT NULL,
    temprivilege INT NOT NULL,
    temDis BIT NOT NULL DEFAULT(0),
    temUsrIns INT NULL,
    temTimIns DATETIME NULL DEFAULT(GETDATE()),
    temUsrUpd INT NULL,
    temTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployeeDevice_empCode ON dbo.tblEmployeeDevice(temempCode);
-- ================================================================================================
-- 📄 Table: tblDeviceLog, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDeviceLog(
    tlgid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (tlgid ASC),
    tlgterminalTz INT NULL,
    tlgadmin NVARCHAR(50) NULL,
    tlgactionName INT NULL,
    tlgactionTime DATETIME2(7) NULL,
    tlgobject NVARCHAR(50) NULL,
    tlgparam1 INT NULL,
    tlgparam2 INT NULL,
    tlgparam3 INT NULL,
    tlguploadTime DATETIME2(7) NULL,
    fkDevId INT NOT NULL FOREIGN KEY(fkdevID) REFERENCES dbo.tblAttendanceDevice(devID),
    tlgDis BIT NOT NULL DEFAULT(0),
    tlgUsrIns INT NULL,
    tlgTimIns DATETIME NULL DEFAULT(GETDATE()),
    tlgUsrUpd INT NULL,
    tlgTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblDeviceLog_Device ON dbo.tblDeviceLog(fkDevId);
-- ================================================================================================
-- 📄 Table: tblDeviceParameter, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDeviceParameter(
    tpmid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (tpmid ASC),
    tpmparamType NVARCHAR(10) NULL,
    tpmparamName NVARCHAR(30) NOT NULL,
    tpmparamValue NVARCHAR(100) NOT NULL,
    fkDevId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceDevice(devID),
    tpmDis BIT NOT NULL DEFAULT(0),
    tpmUsrIns INT NULL,
    tpmTimIns DATETIME NULL DEFAULT(GETDATE()),
    tpmUsrUpd INT NULL,
    tpmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblDeviceParameter_Device ON dbo.tblDeviceParameter(fkdevID);
-- ================================================================================================
-- 📄 Table: tblDeviceUploadLog, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDeviceUploadLog(
    tulid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (tulid ASC),
    tulevent NVARCHAR(80) NOT NULL,
    tulcontent NVARCHAR(80) NOT NULL,
    tuluploadCount INT NOT NULL,
    tulerrorCount INT NOT NULL,
    tuluploadTime DATETIME2(7) NOT NULL,
    fkDevId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceDevice(devID),
    tulDis BIT NOT NULL DEFAULT(0),
    tulUsrIns INT NULL,
    tulTimIns DATETIME NULL DEFAULT(GETDATE()),
    tulUsrUpd INT NULL,
    tulTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblDeviceUploadLog_Device ON dbo.tblDeviceUploadLog(fkDevId);
-- ================================================================================================
-- 📄 Table: tblDeviceWorkCode, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDeviceWorkCode(
    twcid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (twcid ASC),
    twccreateTime DATETIME2(7) NULL,
    twccreateUser NVARCHAR(150) NULL,
    twcchangeTime DATETIME2(7) NULL,
    twcchangeUser NVARCHAR(150) NULL,
    twcstatus INT NOT NULL DEFAULT(0),
    twccode NVARCHAR(8) NOT NULL,
    twcalias NVARCHAR(24) NOT NULL,
    twclastActivity DATETIME2(7) NULL,
    fkComId INT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    twcDis BIT NOT NULL DEFAULT(0),
    twcUsrIns INT NULL,
    twcTimIns DATETIME NULL DEFAULT(GETDATE()),
    twcUsrUpd INT NULL,
    twcTimUpd DATETIME NULL DEFAULT(GETDATE()) 
);
CREATE INDEX IX_tblDeviceWorkCode_code ON dbo.tblDeviceWorkCode(twccode);
CREATE INDEX IX_tblDeviceWorkCode_alias ON dbo.tblDeviceWorkCode(twcalias);
-- ================================================================================================
-- 📄 Table: tblEmployeeStoreAssignment, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeStoreAssignment(
    estrid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (estrid ASC),
    estrassignedTime DATETIME2(7) NOT NULL,
    fkStrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkEmpId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    estrDis BIT NOT NULL DEFAULT(0),
    estrUsrIns INT NULL,
    estrTimIns DATETIME NULL DEFAULT(GETDATE()),
    estrUsrUpd INT NULL,
    estrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployeeStoreAssignment_Employee ON dbo.tblEmployeeStoreAssignment(fkEmpId);
CREATE INDEX IX_tblEmployeeStoreAssignment_Store ON dbo.tblEmployeeStoreAssignment(fkStrId);
-- ================================================================================================
-- 📄 Table: tblEmployeeCertificationType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeCertificationType(
    ecrtid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ecrtid ASC),
    ecrtcertCode NVARCHAR(20) NOT NULL,
    ecrtcertName NVARCHAR(100) NOT NULL,
    ecrtDis BIT NOT NULL DEFAULT(0),
    ecrtUsrIns INT NULL,
    ecrtTimIns DATETIME NULL DEFAULT(GETDATE()),
    ecrtUsrUpd INT NULL,
    ecrtTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblEmployeeCertificationType_CertCode ON dbo.tblEmployeeCertificationType (ecrtcertCode);
CREATE NONCLUSTERED INDEX IX_tblEmployeeCertificationType_CertName ON dbo.tblEmployeeCertificationType (ecrtcertName);
-- ================================================================================================
-- 📄 Table: tblEmployeeStore, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeStore(
    empsid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (empsid ASC),
    fkempId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkStrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    empsDis BIT NOT NULL DEFAULT(0),
    empsUsrIns INT NULL,
    empsTimIns DATETIME NULL DEFAULT(GETDATE()),
    empsUsrUpd INT NULL,
    empsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployeeStore_Employee ON dbo.tblEmployeeStore(fkempId);
CREATE INDEX IX_tblEmployeeStore_Store ON dbo.tblEmployeeStore(fkStrId);
-- ================================================================================================
-- 📄 Table: tblWorkflowRole, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblWorkflowRole(
    wfrId INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (wfrId ASC),
    wfrCode NVARCHAR(50) NULL,
    wfrName NVARCHAR(150) NOT NULL,
    wfrDescription NVARCHAR(500) NULL,
    wfrDis BIT NOT NULL DEFAULT(0),
    wfrUsrIns INT NULL,
    wfrTimIns DATETIME NULL CONSTRAINT DF_tblWorkflowRole_wfrTimIns DEFAULT(GETDATE()),
    wfrUsrUpd INT NULL,
    wfrTimUpd DATETIME NULL CONSTRAINT DF_tblWorkflowRole_wfrTimUpd DEFAULT(GETDATE())
);

CREATE UNIQUE INDEX UX_tblWorkflowRole_Code ON dbo.tblWorkflowRole(wfrCode) WHERE wfrCode IS NOT NULL;
CREATE INDEX IX_tblWorkflowRole_Name ON dbo.tblWorkflowRole(wfrName);
-- ================================================================================================
-- 📄 Table: tblEmployeeWorkflowRole, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeWorkflowRole(
    srflid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (srflid ASC),
    fkempId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkwfrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblWorkflowRole(wfrId),
    srflDis BIT NOT NULL DEFAULT(0),
    srflUsrIns INT NULL,
    srflTimIns DATETIME NULL DEFAULT(GETDATE()),
    srflUsrUpd INT NULL,
    srflTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployeeWorkflowRole_Employee ON dbo.tblEmployeeWorkflowRole(fkempId);
-- ================================================================================================
-- 📄 Table: tblEmployeeCalendar, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeCalendar(
    srclid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (srclid ASC),
    srclcreateTime DATETIME2(7) NULL,
    srclcreateUser NVARCHAR(150) NULL,
    srclchangeTime DATETIME2(7) NULL,
    srclchangeUser NVARCHAR(150) NULL,
    srclstatus INT NOT NULL DEFAULT(0),
    srclcalendar NVARCHAR(100) NULL,
    fkempId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    srclDis BIT NOT NULL DEFAULT(0),
    srclUsrIns INT NULL,
    srclTimIns DATETIME NULL DEFAULT(GETDATE()),
    srclUsrUpd INT NULL,
    srclTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployeeCalendar_Employee ON dbo.tblEmployeeCalendar(fkempId);
-- ================================================================================================
-- 📄 Table: tblEmployeeCertification, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeCertification(
    srcrid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (srcrid ASC),
    srcrexpireOn date NULL,
    srcremailAlert bit NOT NULL,
    srcrbefore INT NULL,
    srcrcertificationCode NVARCHAR(20) NULL,
    srcrfileName NVARCHAR(200) NULL,
    srcrfile NVARCHAR(200) NULL,
    srcrcertificationId INT NOT NULL,
    fkempId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    srcrDis BIT NOT NULL DEFAULT(0),
    srcrUsrIns INT NULL,
    srcrTimIns DATETIME NULL DEFAULT(GETDATE()),
    srcrUsrUpd INT NULL,
    srcrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployeeCertification_Employee ON dbo.tblEmployeeCertification(fkempId);
-- ================================================================================================
-- 📄 Table: tblEmployeeCustomAttribute, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeCustomAttribute(
    srcaid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (srcaid ASC),
    srcaattrName NVARCHAR(50) NOT NULL,
    srcaattrType INT NOT NULL,
    srcaattrValue NVARCHAR(999) NULL,
    srcaisUnique bit NOT NULL,
    srcaenable bit NOT NULL,
    srcaDis BIT NOT NULL DEFAULT(0),
    srcaUsrIns INT NULL,
    srcaTimIns DATETIME NULL DEFAULT(GETDATE()),
    srcaUsrUpd INT NULL,
    srcaTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblEmployeeCustomAttribute_AttrName ON dbo.tblEmployeeCustomAttribute (srcaattrName);
CREATE NONCLUSTERED INDEX IX_tblEmployeeCustomAttribute_AttrType ON dbo.tblEmployeeCustomAttribute (srcaattrType);
CREATE NONCLUSTERED INDEX IX_tblEmployeeCustomAttribute_IsUnique ON dbo.tblEmployeeCustomAttribute (srcaisUnique);
CREATE NONCLUSTERED INDEX IX_tblEmployeeCustomAttribute_Enable ON dbo.tblEmployeeCustomAttribute (srcaenable);
CREATE NONCLUSTERED INDEX IX_tblEmployeeCustomAttribute_Name_Type ON dbo.tblEmployeeCustomAttribute (srcaattrName, srcaattrType);
-- ================================================================================================
-- 📄 Table: tblEmployeeExtraInfo, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeExtraInfo(
    srcxid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (srcxid ASC),
    srcxvalue NVARCHAR(max) NOT NULL,
    fkempId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    srcxDis BIT NOT NULL DEFAULT(0),
    srcxUsrIns INT NULL,
    srcxTimIns DATETIME NULL DEFAULT(GETDATE()),
    srcxUsrUpd INT NULL,
    srcxTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployeeExtraInfo_Employee ON dbo.tblEmployeeExtraInfo(fkempId);
-- ================================================================================================
-- 📄 Table: tblEmployeeProfile, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeProfile(
    srcpid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (srcpid ASC),
    srcpcolumnOrder NVARCHAR(max) NOT NULL,
    srcpdisabledFields NVARCHAR(max) NOT NULL,
    srcppreferences NVARCHAR(max) NOT NULL,
    srcppwdUpdateTime DATETIME2(7) NULL,
    fkempId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    srcpDis BIT NOT NULL DEFAULT(0),
    srcpUsrIns INT NULL,
    srcpTimIns DATETIME NULL DEFAULT(GETDATE()),
    srcpUsrUpd INT NULL,
    srcpTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployeeProfile_Employee ON dbo.tblEmployeeProfile(fkempId);
-- ================================================================================================
-- 📄 Table: tblEmploymentHistory, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmploymentHistory(
    srchid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (srchid ASC),
    srchemploymentType INT NOT NULL,
    srchstartDate date NOT NULL,
    srchendDate date NOT NULL,
    srchactiveTime DATETIME2(7) NULL,
    srchinactiveTime DATETIME2(7) NULL,
    fkempId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    srchDis BIT NOT NULL DEFAULT(0),
    srchUsrIns INT NULL,
    srchTimIns DATETIME NULL DEFAULT(GETDATE()),
    srchUsrUpd INT NULL,
    srchTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmploymentHistory_Employee ON dbo.tblEmploymentHistory(fkempId);
-- ================================================================================================
-- 📄 Table: tblEmployeeResignation, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeResignation(
    srcid INT IDENTITY(1,1) NOT NULL  PRIMARY KEY CLUSTERED (srcid),
    srcresignDate date NOT NULL,
    srcresignType INT NULL,
    srcdisableatt bit NOT NULL,
    srcreason NVARCHAR(200) NULL,
    fkempId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    srcDis BIT NOT NULL DEFAULT(0),
    srcUsrIns INT NULL,
    srcTimIns DATETIME NULL DEFAULT(GETDATE()),
    srcUsrUpd INT NULL,
    srcTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblEmployeeResignation_Employee ON dbo.tblEmployeeResignation(fkempId);
-- ================================================================================================
-- 📄 Table: tblEmployeeImport, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEmployeeImport(
    impID BIGINT IDENTITY(1,1) NOT NULL  PRIMARY KEY CLUSTERED (impID ASC),
    impBatchNo UNIQUEIDENTIFIER NOT NULL DEFAULT(NEWID()),
    impEmpCode NVARCHAR(20) NOT NULL,
    impEmpNo INT NOT NULL,
    impNameAr NVARCHAR(200) NULL,
    impNameEn NVARCHAR(200) NULL,
    fkdptID INT NULL FOREIGN KEY REFERENCES dbo.tblDepartment(dptID),
    fkStrId INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    impFingerprintCode NVARCHAR(20) NULL,
    impCardNo NVARCHAR(50) NULL,
    impVerifyMode INT NULL,
    impMobile NVARCHAR(50) NULL,
    impEmail NVARCHAR(200) NULL,
    impProcessed BIT NOT NULL DEFAULT(0),
    impProcessMessage NVARCHAR(1000) NULL,
    fkempID INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    impCreatedAt DATETIME2(7) NOT NULL DEFAULT(GETDATE()),
    impDis BIT NOT NULL DEFAULT(0),
    impUsrIns INT NULL,
    impTimIns DATETIME NULL DEFAULT(GETDATE()),
    impUsrUpd INT NULL,
    impTimUpd DATETIME NULL DEFAULT(GETDATE()) 
);
CREATE INDEX IX_tblEmployeeImport_Batch ON dbo.tblEmployeeImport(impBatchNo,impProcessed);
-- ================================================================================================
-- 📄 TABLE: tblAttendanceImportBuffer, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAttendanceImportBuffer(
    aibID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (aibID ASC),
    aibBatchNo UNIQUEIDENTIFIER NOT NULL DEFAULT(NEWID()),
    aibEmpCode NVARCHAR(20) NOT NULL,
    aibPunchTime DATETIME2(7) NOT NULL,
    aibPunchState NVARCHAR(5) NULL,
    aibVerifyType INT NULL,
    aibWorkCode NVARCHAR(20) NULL,
    aibTerminalSerial NVARCHAR(50) NULL,
    aibTerminalAlias NVARCHAR(50) NULL,
    aibAreaAlias NVARCHAR(100) NULL,
    aibCompanyCode NVARCHAR(50) NULL,
    aibLongitude FLOAT NULL,
    aibLatitude FLOAT NULL,
    fkStrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkDevID INT NULL FOREIGN KEY REFERENCES dbo.tblAttendanceDevice(devID),
    fktwcid INT NULL FOREIGN KEY REFERENCES dbo.tblDeviceWorkCode(twcid),
    fkimpID BIGINT NULL FOREIGN KEY REFERENCES dbo.tblEmployeeImport(impID),
    fkempId INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkComID INT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    aibGPSLocation NVARCHAR(MAX) NULL,
    aibMobile NVARCHAR(50) NULL,
    aibSource INT NULL,
    aibPurpose INT NULL,
    aibCRC NVARCHAR(100) NULL,
    aibIsAttendance INT NULL,
    aibReserved NVARCHAR(100) NULL,
    aibUploadTime DATETIME2(7) NULL,
    aibSyncStatus INT NULL DEFAULT(0),
    aibSyncTime DATETIME2(7) NULL,
    aibIsMask INT NULL,
    aibTemperature NUMERIC(4,1) NULL,
    aibSourceRecordID INT NULL,
    aibProcessed BIT NOT NULL DEFAULT(0),
    aibProcessMessage NVARCHAR(1000) NULL,
    aibCreatedAt DATETIME2(7) NOT NULL DEFAULT(GETDATE()),
    aibDis BIT NOT NULL DEFAULT(0),
    aibUsrIns INT NULL,
    aibTimIns DATETIME NULL DEFAULT(GETDATE()),
    aibUsrUpd INT NULL,
    aibTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAttendanceImportBuffer_Batch ON dbo.tblAttendanceImportBuffer(aibBatchNo, aibProcessed);
CREATE INDEX IX_tblAttendanceImportBuffer_EmpDate ON dbo.tblAttendanceImportBuffer(aibEmpCode, aibPunchTime);
CREATE INDEX IX_tblAttendanceImportBuffer_TerminalSerial ON dbo.tblAttendanceImportBuffer(aibTerminalSerial);
CREATE INDEX IX_tblAttendanceImportBuffer_ProcessStatus ON dbo.tblAttendanceImportBuffer(aibProcessed);
-- ================================================================================================
-- 📂 USERS & PERMISSIONS MODULE
-- Author:		<Eng.Moamen Khedr>
-- Create date: <18/10/2026>
-- Description:	AYSERDB is the central database for the Ayser INTegrated Business Management System, designed to support an INTegrated ERP + HIS + CRM platform.
-- The database provides the core data architecture for managing:
-- System Administration & Security
-- Users, Roles and Permissions
-- Description:	AYSERDB is INTended to be the master/core database architecture of the Ayser platform. 
-- The database structure will be developed in a modular manner, maINTaining clear relationships between master data, 
-- transactional data, accounting data, healthcare data, and system/security data.
-- The initial database design will prioritize data INTegrity, scalability, maINTainability, security, auditability, 
-- and modular expansion, while preserving the logical clarity of the existing SQL Server architecture during the transition
-- and redesign toward Oracle Database.
-- Database Name: AYSERDB
-- System: Ayser
-- Architecture: ERP + HIS + CRM
-- Database Role: Core / Master Database
-- ================================================================================================
-- 📄 Table: tblAction, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAction
(
    actnID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (actnID ASC),
    actnCode NVARCHAR(50) NOT NULL UNIQUE,
    actnNameAr NVARCHAR(150) NOT NULL,
    actnNameEn NVARCHAR(150) NULL,
    actnIsActive BIT NOT NULL DEFAULT(1),
    actnDis BIT NOT NULL DEFAULT(0),
    actnUsrIns INT NULL,
    actnTimIns DATETIME NULL DEFAULT(GETDATE()),
    actnUsrUpd INT NULL,
    actnTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAction_IsActive ON dbo.tblAction (actnIsActive);
CREATE NONCLUSTERED INDEX IX_tblAction_NameAr ON dbo.tblAction (actnNameAr);
CREATE NONCLUSTERED INDEX IX_tblAction_NameEn ON dbo.tblAction (actnNameEn);
-- ================================================================================================
-- 📄 Table: tblForm, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblForm(
    frmID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (frmID ASC),
    frmCode NVARCHAR(50) NOT NULL UNIQUE,
    frmNameAr NVARCHAR(150) NOT NULL,
    frmNameEn NVARCHAR(150) NULL,
    frmIsActive BIT NOT NULL DEFAULT(1),
    frmProgramType BIT NULL DEFAULT(1),
	frmInventory BIT NULL DEFAULT(1),
	frmMedical BIT NULL DEFAULT(1),
	frmResturant BIT NULL DEFAULT(1),
	frmAccountance BIT NULL DEFAULT(1),
    frmDis BIT NOT NULL DEFAULT(0),
    frmUsrIns INT NULL,
    frmTimIns DATETIME NULL DEFAULT(GETDATE()),
    frmUsrUpd INT NULL,
    frmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblForm_IsActive ON dbo.tblForm (frmIsActive);
CREATE NONCLUSTERED INDEX IX_tblForm_NameAr ON dbo.tblForm (frmNameAr);
-- ================================================================================================
-- 📄 Table: tblFormTabs, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblFormTabs(
	FrmTbId int IDENTITY(1,1) NOT NULL  PRIMARY KEY CLUSTERED (FrmTbId ASC),
    fkFrmID INT NULL FOREIGN KEY REFERENCES dbo.tblForm(frmID),
	FrmTbName nvarchar(50) NULL,
	FrmTbNameAr nvarchar(50) NULL,
	FrmTbNameEN nvarchar(50) NULL,
    frmTbDis BIT NOT NULL DEFAULT(0),
    frmTbUsrIns INT NULL,
    frmTbTimIns DATETIME NULL DEFAULT(GETDATE()),
    frmTbUsrUpd INT NULL,
    frmTbTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 Table: tblFormTabsAuthentication, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblFormTabsAuthentication(
	FrmTbAuthID int IDENTITY(1,1) NOT NULL  PRIMARY KEY CLUSTERED (FrmTbAuthID ASC),
    fkUsrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblUser(usrId),
	fkFrmTbId int NOT NULL FOREIGN KEY REFERENCES dbo.tblFormTabs(FrmTbId),
	FrmTbAuthAuthenticationLogin bit NULL,
    FrmTbAuthDis BIT NOT NULL DEFAULT(0),
    FrmTbAuthUsrIns INT NULL,
    FrmTbAuthTimIns DATETIME NULL DEFAULT(GETDATE()),
    FrmTbAuthbUsrUpd INT NULL,
    FrmTbAuthTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblAuditLog, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAuditLog
(
    audID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (audID ASC),
    fkFrmID INT NULL FOREIGN KEY REFERENCES dbo.tblForm(frmID),
    audTableName        SYSNAME NOT NULL,
    audRecordID         NVARCHAR(100) NOT NULL,
    audDetails NVARCHAR(max) NULL,
    fkactnID INT NULL FOREIGN KEY REFERENCES dbo.tblAction(actnID),
    audAction           NVARCHAR(20) NOT NULL CHECK(audAction IN ('INSERT','UPDATE','DELETE','POST','CANCEL','SIGN','VOID')),
    audOldValues        NVARCHAR(MAX) NULL,
    audNewValues        NVARCHAR(MAX) NULL,
    fkUsrID INT NULL FOREIGN KEY REFERENCES dbo.tblUser(usrId) DEFAULT (ORIGINAL_LOGIN()),
    audApplication      NVARCHAR(128) NULL DEFAULT (APP_NAME()),
    audHost             NVARCHAR(128) NULL DEFAULT (HOST_NAME()),
    audCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    audDis BIT NOT NULL DEFAULT(0),
    audUsrIns INT NULL,
    audTimIns DATETIME NULL DEFAULT(GETDATE()),
    audUsrUpd INT NULL,
    audTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblAuditLog_TableRecord ON dbo.tblAuditLog(audTableName, audRecordID, audCreatedAt DESC);
CREATE INDEX IX_tblAuditLog_CreatedAt ON dbo.tblAuditLog(audCreatedAt DESC);
CREATE INDEX IX_tblAuditLog_LoginID ON dbo.tblAuditLog(fkUsrID);
CREATE INDEX IX_tblAuditLog_FormID ON dbo.tblAuditLog(fkFrmID);
CREATE INDEX IX_tblAuditLog_ActionID ON dbo.tblAuditLog(fkactnID);
CREATE INDEX IX_tblAuditLog_TimIns ON dbo.tblAuditLog(audTimUpd);
CREATE INDEX IX_tblAuditLog_LoginID_TimIns ON dbo.tblAuditLog(fkUsrID, audTimUpd);
-- ================================================================================================
-- 📄 Table: tblRole, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRole(
    RolId INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (RolId ASC),
    RolName NVARCHAR(50) NOT NULL UNIQUE,
    RolStatus TINYINT NULL DEFAULT(0) CHECK (RolStatus IS NULL OR RolStatus IN (0,1)),
    RolDis BIT NOT NULL DEFAULT(0),
    RolUsrIns INT NULL,
    RolTimIns DATETIME NULL DEFAULT(GETDATE()),
    RolUsrUpd INT NULL,
    RolTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblRole_Status ON dbo.tblRole(RolStatus);
-- ================================================================================================
-- 📄 Table: tblUserRole, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblUserRole(
    uRolId INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (uRolId ASC),
    fkUsrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblUser(usrId),
    fkRolId INT NOT NULL  FOREIGN KEY REFERENCES dbo.tblRole(rolId),
    uRolDis BIT NOT NULL DEFAULT(0),
    uRolUsrIns INT NULL,
    uRolTimIns DATETIME NULL DEFAULT(GETDATE()),
    uRolUsrUpd INT NULL,
    uRolTimUpd DATETIME NULL DEFAULT(GETDATE())
)
CREATE UNIQUE INDEX UX_tblUserRole_User_Role ON dbo.tblUserRole(fkUsrId,fkRolId);
CREATE INDEX IX_tblUserRole_fkUserId ON dbo.tblUserRole(fkUsrId);
CREATE INDEX IX_tblUserRole_fkRoleId ON dbo.tblUserRole(fkRolId);
-- ================================================================================================
-- 📄 Table: tblUserBranch, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblUserBranch(
    uBrnId INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (uBrnId ASC),
    fkusrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblUser(UsrId),
    fkstrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    uBrnDis BIT NOT NULL DEFAULT(0),
    uBrnUsrIns INT NULL,
    uBrnTimIns DATETIME NULL DEFAULT(GETDATE()),
    uBrnUsrUpd INT NULL,
    uBrnTimUpd DATETIME NULL DEFAULT(GETDATE())
)
CREATE INDEX IX_tblUserBranch_usrId ON dbo.tblUserBranch(fkusrId);
CREATE INDEX IX_tblUserBranch_strId ON dbo.tblUserBranch(fkstrId);   
-- ================================================================================================
-- 📄 Table: tblUserSetting, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblUserSetting(
    usrId INT NOT NULL PRIMARY KEY CLUSTERED(usrId ASC) FOREIGN KEY REFERENCES dbo.tblUser(UsrId),
    usrsFontName NVARCHAR(50) NULL,
    usrsFontSize NVARCHAR(10) NULL,
    usrsFontStyle NVARCHAR(20) NULL,
    usrsFontColor INT NULL,
    usrsBackColor INT NULL,
    usrsActiveSett BIT NULL,
    usrsDis BIT NOT NULL DEFAULT(0),
    usrsUsrIns INT NULL,
    usrsTimIns DATETIME NULL DEFAULT(GETDATE()),
    usrsUsrUpd INT NULL,
    usrsTimUpd DATETIME NULL DEFAULT(GETDATE())
)
CREATE INDEX IX_tblUserSetting_user_id ON dbo.tblUserSetting(usrId);
-- ================================================================================================
-- 📄 Table: tblUserControl, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblUserControl(
    ucId INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED(ucId ASC),
    ucCode NVARCHAR(50) NOT NULL UNIQUE,            
    ucNameAr NVARCHAR(150) NOT NULL,         
    ucNameEn NVARCHAR(150) NULL,             
    fkFrmID INT NULL FOREIGN KEY REFERENCES dbo.tblForm(frmID),                       
    ucDis BIT NOT NULL DEFAULT(0),
    ucUsrIns INT NULL,
    ucTimIns DATETIME NULL DEFAULT(GETDATE()),
    ucUsrUpd INT NULL,
    ucTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT UX_tblUserControl_RoleControl UNIQUE (ucCode, fkFrmID)
);
CREATE NONCLUSTERED INDEX IX_tblUserControl_Code ON dbo.tblUserControl(ucCode);
CREATE NONCLUSTERED INDEX IX_tblUserControl_FormID ON dbo.tblUserControl(fkFrmID);
-- ================================================================================================
-- 📄 Table: tblControl, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblControl(
    cntId INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (cntId ASC),
    cntCode TINYINT NOT NULL UNIQUE,
    cntNameAr NVARCHAR(100) NOT NULL,
    cntNameEn NVARCHAR(100) NULL,
    cntCaptionAr NVARCHAR(100) NOT NULL,
    cntCaptionEn NVARCHAR(100) NULL,
    fkucId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblUserControl(ucId),
    cntDis BIT NOT NULL DEFAULT(0),
    cntUsrIns INT NULL,
    cntTimIns DATETIME NULL DEFAULT(GETDATE()),
    cntUsrUpd INT NULL,
    cntTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT UX_tblControl_RoleControl UNIQUE (cntCode, fkucId)
)
CREATE NONCLUSTERED INDEX IX_tblControl_fkucId ON dbo.tblControl(fkucId);
CREATE NONCLUSTERED INDEX IX_tblControl_Code ON dbo.tblControl(cntCode);
-- ================================================================================================
-- 📄 Table: tblRoleControl, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRoleControl(
    rcId INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rcId ASC),
    fkRolId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblRole(rolId),
    fkcntId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblControl(cntId),
    rcDis BIT NOT NULL DEFAULT(0),
    rcUsrIns INT NULL,
    rcTimIns DATETIME NULL CONSTRAINT DF_tblRoleControl_rcTimIns DEFAULT(GETDATE()),
    rcUsrUpd INT NULL,
    rcTimUpd DATETIME NULL CONSTRAINT DF_tblRoleControl_rcTimUpd DEFAULT(GETDATE()),
    CONSTRAINT UX_tblRoleControl_RoleControl UNIQUE (fkRolId, fkcntId)
);
CREATE NONCLUSTERED INDEX IX_tblRoleControl_fkRolId ON dbo.tblRoleControl(fkRolId);
CREATE NONCLUSTERED INDEX IX_tblRoleControl_fkcntId ON dbo.tblRoleControl(fkcntId);
-- ================================================================================================
-- 📄 Table: tblAuthentication, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAuthentication(
    AuthID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED(AuthID ASC),
    fkusrId INT NULL FOREIGN KEY REFERENCES dbo.tblUser(UsrId),                 
    AuthSellingUnderCost bit NULL,
    AuthSellingWithoutBalance bit NULL,
    AuthCostPrice bit NULL,
    AuthPrintingTimesNO INT NULL,
    AuthEditPrintdDocs bit NULL,
    AuthEditDate bit NULL,
    AuthMaxDiscPercentge decimal(18,0) NULL,
    AuthSellingBetweenPrices bit NULL,
    AuthMaxUnitDiscount float NULL,
    AuthDis BIT NOT NULL DEFAULT(0),
    AuthUsrIns INT NULL,
    AuthTimIns DATETIME NULL DEFAULT(GETDATE()),
    AuthUsrUpd INT NULL,
    AuthTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_Authentication_LoginID ON dbo.tblAuthentication(fkusrId);
-- ================================================================================================
-- 📄 Table: tblAuthenticationUserGroup, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAuthenticationUserGroup(
    AutUGID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (AutUGID ASC),
    fkUrGpId INT NULL,
    AutUGSellingUnderCost BIT NULL,
    AutUGSellingWithoutBalance BIT NULL,
    AutUGCostPrice BIT NULL,
    AutUGPrintingTimesNO INT NULL,
    AutUGEditPrintdDocs BIT NULL,
    AutUGEditDate BIT NULL,
    AutUGMaxDiscPercentge DECIMAL(18,2) NULL,
    AutUGSellingBetweenPrices BIT NULL,
    AutUGMaxDiscBill DECIMAL(18,2) NULL,
    AutUGDis BIT NOT NULL DEFAULT(0),
    AutUGUsrIns INT NULL,
    AutUGTimIns DATETIME NULL DEFAULT(GETDATE()),
    AutUGUsrUpd INT NULL,
    AutUGTimUpd DATETIME NULL DEFAULT(GETDATE())
)
CREATE INDEX IX_tblAuthenticationUserGroup_UserGroupId ON dbo.tblAuthenticationUserGroup(fkUrGpId);
CREATE INDEX IX_tblAuthenticationUserGroup_MaxDiscPercentge ON dbo.tblAuthenticationUserGroup(AutUGMaxDiscPercentge);
-- ================================================================================================
-- 📄 Table: tblFormAuthenticationUserGroup, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblFormAuthenticationUserGroup(
    faugID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED(faugID ASC),
    fkUrGpId INT NULL,
    fkFrmID INT NULL FOREIGN KEY REFERENCES dbo.tblForm(frmID),
    faugAuthenticationLogin bit NULL,
    faugUserGroupAdmin bit NULL,
    faugUserGroupAdd bit NULL,
    faugUserGroupEdit bit NULL,
    faugUserGroupBrowser bit NULL,
    faugUserGroupDelete bit NULL,
    faugUserGroupSearch bit NULL,
    faugUserGroupPrINT bit NULL,
    faugUserGroupApprove bit NULL,
    faugDis BIT NOT NULL DEFAULT(0),
    faugUsrIns INT NULL,
    faugTimIns DATETIME NULL DEFAULT(GETDATE()),
    faugUsrUpd INT NULL,
    faugTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_FormAuthenticationUserGroup_UserGroupsID ON dbo.tblFormAuthenticationUserGroup(fkUrGpId);
CREATE INDEX IX_FormAuthenticationUserGroup_FormID ON dbo.tblFormAuthenticationUserGroup(fkFrmID);
CREATE INDEX IX_FormAuthenticationUserGroup_GroupForm ON dbo.tblFormAuthenticationUserGroup(fkUrGpId, fkFrmID);
-- ================================================================================================
-- 📄 Table: tblFormControlAuthentication, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblFormControlAuthentication(
    fcaID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (fcaID ASC),
    fkUsrID INT NOT NULL FOREIGN KEY REFERENCES tblUser(UsrId),
    fkFrmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblForm(frmID),
    fkcntId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblControl(cntId),
    fcaAuthentication BIT NOT NULL DEFAULT(0),
    fcaDis BIT NOT NULL DEFAULT(0),
    fcaUsrIns INT NULL,
    fcaTimIns DATETIME NULL DEFAULT(GETDATE()),
    fcaUsrUpd INT NULL,
    fcaTimUpd DATETIME NULL DEFAULT(GETDATE())
)
CREATE INDEX IX_tblFormControlAuthentication_UserID ON dbo.tblFormControlAuthentication(fkUsrID);
CREATE INDEX IX_tblFormControlAuthentication_FormID ON dbo.tblFormControlAuthentication(fkFrmID);
CREATE INDEX IX_tblFormControlAuthentication_ControlID ON dbo.tblFormControlAuthentication(fkcntId);
CREATE UNIQUE INDEX UX_tblFormControlAuthentication_Composite ON dbo.tblFormControlAuthentication(fkUsrID,fkFrmID,fkcntId);
-- ================================================================================================
-- 📄 Table: tblPrintAuth, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPrintAuth(
    PnAuID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (PnAuID ASC),
    fkDOCTID INT NULL FOREIGN KEY REFERENCES dbo.tblDOCType(DOCTID),
    fkBllId INT NULL FOREIGN KEY REFERENCES tblSalesBillMain(BllId),
    fkUsrID INT NULL FOREIGN KEY REFERENCES tblUser(UsrId),
    PnAuNoOfPrinT INT NULL CHECK (PnAuNoOfPrinT IS NULL OR PnAuNoOfPrinT >= 0),
    PnAuDis BIT NOT NULL DEFAULT(0),
    PnAuUsrIns INT NULL,
    PnAuTimIns DATETIME NULL DEFAULT(GETDATE()),
    PnAuUsrUpd INT NULL,
    PnAuTimUpd DATETIME NULL DEFAULT(GETDATE())
)
CREATE INDEX IX_tblPrintAuth_UserID ON dbo.tblPrintAuth(fkUsrID) ;
CREATE INDEX IX_tblPrintAuth_DOCTypeBasicID ON dbo.tblPrINTAuth(fkDOCTID) ;
-- ================================================================================================
-- 📄 Table: tblSecurityPolicy, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSecurityPolicy
(
    secpID                    INT IDENTITY(1,1) NOT NULL   PRIMARY KEY CLUSTERED (secpID ASC),
    secpPolicyName            NVARCHAR(100) NOT NULL UNIQUE,
    secpMinimumPasswordLength INT NOT NULL DEFAULT(8) CHECK (secpMinimumPasswordLength >= 4),
    secpPasswordExpiryDays    INT NOT NULL DEFAULT(90) CHECK (secpPasswordExpiryDays >= 0),
    secpMaxFailedLoginAttempts INT NOT NULL DEFAULT(5) CHECK (secpMaxFailedLoginAttempts >= 0),
    secpLockoutMinutes        INT NOT NULL DEFAULT(15) CHECK (secpLockoutMinutes >= 0),
    secpSessionTimeoutMinutes INT NOT NULL DEFAULT(30) CHECK (secpSessionTimeoutMinutes > 0),
    secpRequirePasswordChange BIT NOT NULL DEFAULT(0),
    secpRequireTwoFactor      BIT NOT NULL DEFAULT(0),
    secpAllowConcurrentSessions BIT NOT NULL DEFAULT(1),
    secpIsActive               BIT NOT NULL DEFAULT(1),
    secpDis BIT NOT NULL DEFAULT(0),
    secpUsrIns INT NULL,
    secpTimIns DATETIME NULL DEFAULT(GETDATE()),
    secpUsrUpd INT NULL,
    secpTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblSecurityPolicy_IsActive ON dbo.tblSecurityPolicy(secpIsActive);
-- ================================================================================================
-- 📄 Table: tblUserSecurity, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblUserSecurity
(
    usrsecID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (usrsecID ASC),
    fkUsrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblUser(UsrId) UNIQUE,
    usrsecPasswordHash NVARCHAR(500) NULL,
    usrsecPasswordChanged DATETIME NULL,
    usrsecPasswordExpires DATETIME NULL,
    usrsecFailedCount INT NOT NULL DEFAULT(0),
    usrsecLockedUntil DATETIME NULL,
    usrsecLastLogin DATETIME NULL,
    usrsecLastLoginIP NVARCHAR(64) NULL,
    usrsecTwoFactor BIT NOT NULL DEFAULT(0),
    usrsecDis BIT NOT NULL DEFAULT(0),
    usrsecUsrIns INT NULL,
    usrsecTimIns DATETIME NULL DEFAULT(GETDATE()),
    usrsecUsrUpd INT NULL,
    usrsecTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblUserSecurity_PasswordExpires ON dbo.tblUserSecurity (usrsecPasswordExpires);
CREATE NONCLUSTERED INDEX IX_tblUserSecurity_LockedUntil ON dbo.tblUserSecurity (usrsecLockedUntil);
CREATE NONCLUSTERED INDEX IX_tblUserSecurity_LastLogin ON dbo.tblUserSecurity (usrsecLastLogin);
CREATE NONCLUSTERED INDEX IX_tblUserSecurity_TwoFactor ON dbo.tblUserSecurity (usrsecTwoFactor);
CREATE NONCLUSTERED INDEX IX_tblUserSecurity_FailedCount ON dbo.tblUserSecurity (usrsecFailedCount);
-- ================================================================================================
-- 📄 Table: tblUserSession, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblUserSession
(
    ussID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ussID ASC),
    fkUsrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblUser(UsrId),
    ussSessionKey NVARCHAR(200) NOT NULL UNIQUE,
    ussLoginDate DATETIME NOT NULL DEFAULT(GETDATE()),
    ussLogoutDate DATETIME NULL,
    ussIP NVARCHAR(64) NULL,
    ussMachine NVARCHAR(200) NULL,
    ussApplication NVARCHAR(100) NULL,
    ussStatus TINYINT NOT NULL DEFAULT(0),
    usseDis BIT NOT NULL DEFAULT(0),
    ussUsrIns INT NULL,
    ussTimIns DATETIME NULL DEFAULT(GETDATE()),
    ussUsrUpd INT NULL,
    ussTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblUserSession_UserID ON dbo.tblUserSession (fkUsrId);
CREATE NONCLUSTERED INDEX IX_tblUserSession_Status ON dbo.tblUserSession (ussStatus);
CREATE NONCLUSTERED INDEX IX_tblUserSession_LoginDate ON dbo.tblUserSession (ussLoginDate);
CREATE NONCLUSTERED INDEX IX_tblUserSession_LogoutDate ON dbo.tblUserSession (ussLogoutDate);
CREATE NONCLUSTERED INDEX IX_tblUserSession_User_Status ON dbo.tblUserSession (fkUsrId, ussStatus);
CREATE NONCLUSTERED INDEX IX_tblUserSession_User_LoginDate ON dbo.tblUserSession (fkUsrId, ussLoginDate);
-- ================================================================================================
-- 📄 Table: tblCompanyModule, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCompanyModule
(
    cmoID          BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (cmoID ASC),
    fkComID   INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    fkModID    INT NOT NULL FOREIGN KEY REFERENCES dbo.tblModule(modID),
    cmoIsEnabled   BIT NOT NULL DEFAULT(1),
    cmoDis BIT NOT NULL DEFAULT(0),
    cmoUsrIns INT NULL,
    cmoTimIns DATETIME NULL DEFAULT(GETDATE()),
    cmoUsrUpd INT NULL,
    cmoTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT UX_tblCompanyModule UNIQUE (fkComID, fkModID)
);
CREATE INDEX IX_tblCompanyModule_CompanyID ON dbo.tblCompanyModule(fkComID);
CREATE INDEX IX_tblCompanyModule_ModuleID ON dbo.tblCompanyModule(fkModID);
CREATE INDEX IX_tblCompanyModule_IsEnabled ON dbo.tblCompanyModule(cmoIsEnabled);
-- ================================================================================================
-- 📄 Table: tblRolePermission, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRolePermission
(
    rplID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rplID ASC),
    fkRolId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblRole(RolId),
    fkmodID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblModule(modID),
    fkactnID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAction(actnID),
    fkFrmID INT NULL FOREIGN KEY REFERENCES dbo.tblForm(frmID),
    fkcntId INT NULL FOREIGN KEY REFERENCES dbo.tblControl(cntId),
    rplAllowed BIT NOT NULL DEFAULT(1),
    rplDis BIT NOT NULL DEFAULT(0),
    rplUsrIns INT NULL,
    rplTimIns DATETIME NULL DEFAULT(GETDATE()),
    rplUsrUpd INT NULL,
    rplTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT UQ_tblRolePermission UNIQUE(fkRolId,fkmodID,fkactnID,fkFrmID,fkcntId)
)
CREATE INDEX IX_tblRolePermission_Role ON dbo.tblRolePermission(fkRolId);
CREATE INDEX IX_tblRolePermission_Module ON dbo.tblRolePermission(fkmodID);
CREATE INDEX IX_tblRolePermission_Action ON dbo.tblRolePermission(fkactnID);
CREATE INDEX IX_tblRolePermission_FormControl ON dbo.tblRolePermission(fkFrmID, fkcntId);
-- ================================================================================================
-- 📄 Table: tblUserPermission, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblUserPermission
(
    uplID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (uplID ASC),
    fkUsrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblUser(UsrId),
    fkmodID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblModule(modID),
    fkactnID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAction(actnID),
    uplAllowed BIT NOT NULL,
    fkFrmID INT NULL FOREIGN KEY REFERENCES dbo.tblForm(frmID),
    fkcntId INT NULL FOREIGN KEY REFERENCES dbo.tblControl(cntId),
    uplDis BIT NOT NULL DEFAULT(0),
    uplUsrIns INT NULL,
    uplTimIns DATETIME NULL DEFAULT(GETDATE()),
    uplUsrUpd INT NULL,
    uplTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT UQ_tblUserPermission UNIQUE(fkUsrID,fkmodID,fkactnID,fkFrmID,fkcntId)
)
CREATE INDEX IX_tblUserPermission_User ON dbo.tblUserPermission(fkUsrID)
CREATE INDEX IX_tblUserPermission_Module ON dbo.tblUserPermission(fkmodID)
CREATE INDEX IX_tblUserPermission_Action ON dbo.tblUserPermission(fkactnID)
CREATE INDEX IX_tblUserPermission_FormControl ON dbo.tblUserPermission(fkFrmID, fkcntId)
-- ================================================================================================
-- 📄 Table: tblApprovalWorkflow, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblApprovalWorkflow
(
    apwID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (apwID ASC),
    apwCode NVARCHAR(50) NOT NULL UNIQUE,
    apwNameAr NVARCHAR(150) NOT NULL,
    apwNameEn NVARCHAR(150) NULL,
    apwModuleCode NVARCHAR(50) NULL,
    apwDocumentType NVARCHAR(100) NULL,
    apwIsActive BIT NOT NULL DEFAULT(1),
    apwRuleDis BIT NOT NULL DEFAULT(0),
    apwUsrIns INT NULL,
    apwTimIns DATETIME NULL DEFAULT(GETDATE()),
    apwUsrUpd INT NULL,
    apwTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblApprovalWorkflow_IsActive ON dbo.tblApprovalWorkflow (apwIsActive);
CREATE NONCLUSTERED INDEX IX_tblApprovalWorkflow_ModuleCode ON dbo.tblApprovalWorkflow (apwModuleCode);
CREATE NONCLUSTERED INDEX IX_tblApprovalWorkflow_DocumentType ON dbo.tblApprovalWorkflow (apwDocumentType);
CREATE NONCLUSTERED INDEX IX_tblApprovalWorkflow_NameAr ON dbo.tblApprovalWorkflow (apwNameAr);
CREATE NONCLUSTERED INDEX IX_tblApprovalWorkflow_NameEn ON dbo.tblApprovalWorkflow (apwNameEn);
-- ================================================================================================
-- 📄 Table: tblApprovalRule, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblApprovalRule
(
    aprID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (aprID ASC),
    fkapwID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblApprovalWorkflow(apwID),
    aprMinAmount DECIMAL(18,4) NULL,
    aprMaxAmount DECIMAL(18,4) NULL,
    fkStrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkRolID INT NULL FOREIGN KEY REFERENCES dbo.tblRole(RolId),
    aprIsActive BIT NOT NULL DEFAULT(1),
    aprDis BIT NOT NULL DEFAULT(0),
    aprUsrIns INT NULL,
    aprTimIns DATETIME NULL DEFAULT(GETDATE()),
    aprUsrUpd INT NULL,
    aprTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblApprovalRule_Amount CHECK(aprMaxAmount IS NULL OR aprMinAmount IS NULL OR aprMaxAmount>=aprMinAmount)
);
CREATE NONCLUSTERED INDEX IX_tblApprovalRule_WorkflowID ON dbo.tblApprovalRule (fkapwID);
CREATE NONCLUSTERED INDEX IX_tblApprovalRule_StoreID ON dbo.tblApprovalRule (fkStrId);
CREATE NONCLUSTERED INDEX IX_tblApprovalRule_RoleID ON dbo.tblApprovalRule (fkRolId);
CREATE NONCLUSTERED INDEX IX_tblApprovalRule_IsActive ON dbo.tblApprovalRule (aprIsActive);
CREATE NONCLUSTERED INDEX IX_tblApprovalRule_AmountRange ON dbo.tblApprovalRule (aprMinAmount, aprMaxAmount);
CREATE NONCLUSTERED INDEX IX_tblApprovalRule_Workflow_Active ON dbo.tblApprovalRule (fkapwID, aprIsActive);
-- ================================================================================================
-- 📄 Table: tblApprovalStep, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblApprovalStep
(
    apsID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (apsID ASC),
    fkapwID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblApprovalWorkflow(apwID),
    apsStepNo INT NOT NULL,
    fkRolId INT NULL FOREIGN KEY REFERENCES dbo.tblRole(RolId),
    apsRequired BIT NOT NULL DEFAULT(1),
    apsIsActive BIT NOT NULL DEFAULT(1),
    apsDis BIT NOT NULL DEFAULT(0),
    apsUsrIns INT NULL,
    apsTimIns DATETIME NULL DEFAULT(GETDATE()),
    apsUsrUpd INT NULL,
    apsTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT UQ_tblApprovalStep UNIQUE(fkapwID,apsStepNo)
);
CREATE NONCLUSTERED INDEX IX_tblApprovalStep_RoleID ON dbo.tblApprovalStep (fkRolId);
CREATE NONCLUSTERED INDEX IX_tblApprovalStep_IsActive ON dbo.tblApprovalStep (apsIsActive);
CREATE NONCLUSTERED INDEX IX_tblApprovalStep_Required ON dbo.tblApprovalStep (apsRequired);
CREATE NONCLUSTERED INDEX IX_tblApprovalStep_Workflow_Active ON dbo.tblApprovalStep (fkapwID, apsIsActive);
-- ================================================================================================
-- 📄 Table: tblApprovalRequest, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblApprovalRequest
(
    aprqID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (aprqID ASC),
    fkapwID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblApprovalWorkflow(apwID),
    fkDOCTID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDOCType(DOCTID),
    fkDOCId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    aprqAmount DECIMAL(18,4) NULL,
    aprqRequestedBy INT NULL FOREIGN KEY REFERENCES dbo.tblUser(UsrId),
    aprqRequestedDate DATETIME NOT NULL DEFAULT(GETDATE()),
    aprqStatus TINYINT NOT NULL DEFAULT(0),
    aprqDis BIT NOT NULL DEFAULT(0),
    aprqUsrIns INT NULL,
    aprqTimIns DATETIME NULL DEFAULT(GETDATE()),
    aprqUsrUpd INT NULL,
    aprqTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblApprovalRequest_WorkflowID ON dbo.tblApprovalRequest (fkapwID);
CREATE NONCLUSTERED INDEX IX_tblApprovalRequest_Document ON dbo.tblApprovalRequest (fkDOCTID, fkDOCId);
CREATE NONCLUSTERED INDEX IX_tblApprovalRequest_RequestedBy ON dbo.tblApprovalRequest (aprqRequestedBy);
CREATE NONCLUSTERED INDEX IX_tblApprovalRequest_RequestedDate ON dbo.tblApprovalRequest (aprqRequestedDate);
CREATE NONCLUSTERED INDEX IX_tblApprovalRequest_Status ON dbo.tblApprovalRequest (aprqStatus);
CREATE NONCLUSTERED INDEX IX_tblApprovalRequest_Workflow_Status ON dbo.tblApprovalRequest (fkapwID, aprqStatus);
-- ================================================================================================
-- 📄 Table: tblApprovalAction, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblApprovalAction
(
    apaID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (apaID ASC),
    fkaprqID BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblApprovalRequest(aprqID),
    apaStepNo INT NOT NULL,
    fkUsrId INT NOT NULL  FOREIGN KEY REFERENCES dbo.tblUser(UsrId),
    apaAction TINYINT NOT NULL,
    apaDate DATETIME NOT NULL DEFAULT(GETDATE()),
    apaNotes NVARCHAR(1000) NULL,
    apaDis BIT NOT NULL DEFAULT(0),
    apaUsrIns INT NULL,
    apaTimIns DATETIME NULL DEFAULT(GETDATE()),
    apaUsrUpd INT NULL,
    apaTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblApprovalAction_RequestID ON dbo.tblApprovalAction (fkaprqID);
CREATE NONCLUSTERED INDEX IX_tblApprovalAction_UserID ON dbo.tblApprovalAction (fkUsrId);
CREATE NONCLUSTERED INDEX IX_tblApprovalAction_StepNo ON dbo.tblApprovalAction (apaStepNo);
CREATE NONCLUSTERED INDEX IX_tblApprovalAction_Action ON dbo.tblApprovalAction (apaAction);
CREATE NONCLUSTERED INDEX IX_tblApprovalAction_Date ON dbo.tblApprovalAction (apaDate);
CREATE NONCLUSTERED INDEX IX_tblApprovalAction_Request_Step ON dbo.tblApprovalAction (fkaprqID, apaStepNo);
-- ================================================================================================
-- 📄 Table: tblDscntPermission, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDscntPermission(
    Dscntid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED(Dscntid ASC),
    fkUsrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblUser(UsrId),
    DscntPercent tinyINT NOT NULL,
    DscntPermission bit NOT NULL,
    DscntDis BIT NOT NULL DEFAULT(0),
    DscntUsrIns INT NULL,
    DscntTimIns DATETIME NULL DEFAULT(GETDATE()),
    DscntUsrUpd INT NULL,
    DscntTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblDscntPermission_User ON dbo.tblDscntPermission(fkUsrId);
-- ================================================================================================
-- 📂 ACCOUNTINGS MODULE
-- Author:		<Eng.Moamen Khedr>
-- Create date: <18/10/2026>
-- Description:	AYSERDB is the central database for the Ayser INTegrated Business Management System, designed to support an INTegrated ERP + HIS + CRM platform.
-- The database provides the core data architecture for managing:
-- Accounting & Finance
-- Chart of Accounts and General Ledger
-- Description:	AYSERDB is INTended to be the master/core database architecture of the Ayser platform. 
-- The database structure will be developed in a modular manner, maINTaining clear relationships between master data, 
-- transactional data, accounting data, healthcare data, and system/security data.
-- The initial database design will prioritize data INTegrity, scalability, maINTainability, security, auditability, 
-- and modular expansion, while preserving the logical clarity of the existing SQL Server architecture during the transition
-- and redesign toward Oracle Database.
-- Database Name: AYSERDB
-- System: Ayser
-- Architecture: ERP + HIS + CRM
-- Database Role: Core / Master Database
-- ================================================================================================
-- 📄 Table: tblCashTransactionHeader, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCashTransactionHeader (
    CtrnsID      INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CtrnsID ASC),  
    CtrnsCode        NVARCHAR(50) NOT NULL,   
    CtrnsDate        DATETIME NOT NULL,       
    CtrnsType        TINYINT NOT NULL,       
    fkBoxID            INT NULL FOREIGN KEY REFERENCES dbo.tblAccountBox(BoxID),             
    fkTrsID       INT NULL FOREIGN KEY REFERENCES dbo.tblTreasury(TrsID),                  
    fkCurrID       INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),            
    fkStrID          INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),                 
    CtrnsTotalAmount      DECIMAL(18,2) NOT NULL,    
    CtrnsNotes            NVARCHAR(500) NULL,
    CtrnsIsPosted         BIT NOT NULL DEFAULT 0,     
    CtrnsIsActive         BIT NOT NULL DEFAULT 1,
    CtrnsDis BIT NOT NULL DEFAULT(0),
    CtrnsUsrIns INT NULL,
    CtrnsTimIns DATETIME NULL DEFAULT(GETDATE()),
    CtrnsUsrUpd INT NULL,
    CtrnsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE NONCLUSTERED INDEX UX_tblCashTransactionHeader_CashTransCode ON dbo.tblCashTransactionHeader (CtrnsCode);
CREATE NONCLUSTERED INDEX IX_tblCashTransactionHeader_CashTransDate ON dbo.tblCashTransactionHeader (CtrnsDate);
CREATE NONCLUSTERED INDEX IX_tblCashTransactionHeader_CashTransType ON dbo.tblCashTransactionHeader (CtrnsType);
CREATE NONCLUSTERED INDEX IX_tblCashTransactionHeader_BoxID ON dbo.tblCashTransactionHeader (fkBoxID);
CREATE NONCLUSTERED INDEX IX_tblCashTransactionHeader_TreasuryID ON dbo.tblCashTransactionHeader (fkTrsID);
CREATE NONCLUSTERED INDEX IX_tblCashTransactionHeader_CurrID ON dbo.tblCashTransactionHeader (fkCurrID);
CREATE NONCLUSTERED INDEX IX_tblCashTransactionHeader_StoreID ON dbo.tblCashTransactionHeader (fkStrID);
CREATE NONCLUSTERED INDEX IX_tblCashTransactionHeader_IsPosted ON dbo.tblCashTransactionHeader (CtrnsIsPosted);
CREATE NONCLUSTERED INDEX IX_tblCashTransactionHeader_IsActive ON dbo.tblCashTransactionHeader (CtrnsIsActive);
CREATE NONCLUSTERED INDEX IX_tblCashTransactionHeader_Date_Type ON dbo.tblCashTransactionHeader (CtrnsDate, CtrnsType);
CREATE NONCLUSTERED INDEX IX_tblCashTransactionHeader_Box_Date ON dbo.tblCashTransactionHeader (fkBoxID, CtrnsDate);
CREATE NONCLUSTERED INDEX IX_tblCashTransactionHeader_Treasury_Date ON dbo.tblCashTransactionHeader (fkTrsID, CtrnsDate);
CREATE NONCLUSTERED INDEX IX_tblCashTransactionHeader_Store_Date ON dbo.tblCashTransactionHeader (fkStrID, CtrnsDate);
CREATE NONCLUSTERED INDEX IX_tblCashTransactionHeader_Posted_Date ON dbo.tblCashTransactionHeader (CtrnsIsPosted, CtrnsDate);
-- ================================================================================================
-- 📄 Table: tblBudgetDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBudgetDetail
(
    BudtID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED(BudtID ASC),
    fkBudID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblBudget(BudID),
    BudtPeriodNo INT NULL,
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    fkccnID INT NULL  FOREIGN KEY REFERENCES dbo.tblCostcenter(ccnID),
    BudtAmount DECIMAL(18,2) NOT NULL DEFAULT(0),
    BudtNotes NVARCHAR(500) NULL,
    BudtDis BIT NOT NULL DEFAULT(0),
    BudtUsrIns INT NULL,
    BudtTimIns DATETIME NULL DEFAULT(GETDATE()),
    BudtUsrUpd INT NULL,
    BudtTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblBudgetDetail_BudgetID ON dbo.tblBudgetDetail(BudtID);
CREATE INDEX IX_tblBudgetDetail_AccountfkAcctID ON dbo.tblBudgetDetail(fkAcctID);
CREATE INDEX IX_tblBudgetDetail_CostcenterID ON dbo.tblBudgetDetail(fkccnID);
CREATE INDEX IX_tblBudgetDetail_BudgetPeriod ON dbo.tblBudgetDetail(BudtID, BudtPeriodNo);
CREATE INDEX IX_tblBudgetDetail_BudgetAccount ON dbo.tblBudgetDetail(BudtID,fkAcctID);
CREATE INDEX IX_tblBudgetDetail_BudgetAccountCostcenter ON dbo.tblBudgetDetail(BudtID, fkAcctID, fkccnID);
-- ================================================================================================
-- 📄 Table: tblDocEffect, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDocEffect(
    DcEfID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (DcEfID ASC),
    fkDocID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),            
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),               
    DcEfValue DECIMAL(18,2) NULL,     
    DcEfDate DATETIME NULL,
    DcEfDis BIT NOT NULL DEFAULT(0),
    DcEfUsrIns INT NULL,
    DcEfTimIns DATETIME NULL DEFAULT(GETDATE()),
    DcEfUsrUpd INT NULL,
    DcEfTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblDocEffect_DocID ON dbo.tblDocEffect (fkDocID);
CREATE NONCLUSTERED INDEX IX_tblDocEffect_fkAcctID ON dbo.tblDocEffect (fkAcctID);
CREATE NONCLUSTERED INDEX IX_tblDocEffect_EffectDate ON dbo.tblDocEffect (DcEfDate);
CREATE NONCLUSTERED INDEX IX_tblDocEffect_Doc_Date ON dbo.tblDocEffect (fkDocID, DcEfDate);
CREATE NONCLUSTERED INDEX IX_tblDocEffect_Tree_Date ON dbo.tblDocEffect (fkAcctID, DcEfDate);
CREATE NONCLUSTERED INDEX IX_tblDocEffect_Dis ON dbo.tblDocEffect (DcEfDis);
-- ================================================================================================
-- 📄 Table: tblDocEffectDetails, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDocEffectDetails(
    DEfDtID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (DEfDtID ASC),
    fkDcEfID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDocEffect(DcEfID),       
    DEfDtNameAr NVARCHAR(100) NULL,
    DEfDtNameEn NVARCHAR(100) NULL,
    DEfDtValue DECIMAL(18,2) NULL,
    DEfDtDis BIT NOT NULL DEFAULT(0),
    DEfDtUsrIns INT NULL,
    DEfDtTimIns DATETIME NULL DEFAULT(GETDATE()),
    DEfDtUsrUpd INT NULL,
    DEfDtTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblDocEffectDetails_DocEffectID ON dbo.tblDocEffectDetails (DEfDtID);
CREATE NONCLUSTERED INDEX IX_tblDocEffectDetails_DetailNameAr ON dbo.tblDocEffectDetails (DEfDtNameAr);
CREATE NONCLUSTERED INDEX IX_tblDocEffectDetails_DetailNameEn ON dbo.tblDocEffectDetails (DEfDtNameEn);
CREATE NONCLUSTERED INDEX IX_tblDocEffectDetails_Dis ON dbo.tblDocEffectDetails (DEfDtDis);
-- ================================================================================================
-- 📄 Table: tblDocEffectTYPE, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDocEffectTYPE(
    DcEfTyID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (DcEfTyID ASC),
    fkDcEfID INT NOT NULL FOREIGN KEY (fkDcEfID) REFERENCES dbo.tblDocEffect(DcEfID),            
    DcEfTyNameAr NVARCHAR(100) NULL,
    DcEfTyNameEn NVARCHAR(100) NULL,
    DcEfTyDis BIT NOT NULL DEFAULT(0),
    DcEfTyUsrIns INT NULL,
    DcEfTyTimIns DATETIME NULL DEFAULT(GETDATE()),
    DcEfTyUsrUpd INT NULL,
    DcEfTyTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblDocEffectTYPE_DocEffectID ON dbo.tblDocEffectTYPE (fkDcEfID);
CREATE NONCLUSTERED INDEX IX_tblDocEffectTYPE_NameAr ON dbo.tblDocEffectTYPE (DcEfTyNameAr);
CREATE NONCLUSTERED INDEX IX_tblDocEffectTYPE_NameEn ON dbo.tblDocEffectTYPE (DcEfTyNameEn);
CREATE NONCLUSTERED INDEX IX_tblDocEffectTYPE_Dis ON dbo.tblDocEffectTYPE (DcEfTyDis);
-- ================================================================================================
-- 📄 Table: tblCashTransactionDetails, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCashTransactionDetails (
    ctrdtID         INT IDENTITY(1,1) NOT NULL  PRIMARY KEY CLUSTERED (ctrdtID ASC),
    fkCtrnsID      INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCashTransactionHeader(CtrnsID),               
    fkAcctID    INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),            
    ctrdtAmount           DECIMAL(18,2) NOT NULL,
    ctrdtNotes            NVARCHAR(500) NULL,
    ctrdtDis BIT NOT NULL DEFAULT(0),
    ctrdtUsrIns INT NULL,
    ctrdtTimIns DATETIME NULL DEFAULT(GETDATE()),
    ctrdtUsrUpd INT NULL,
    ctrdtTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblCashTransactionDetails_CashTrans_Account ON dbo.tblCashTransactionDetails (fkCtrnsID, fkAcctID);
CREATE NONCLUSTERED INDEX IX_tblCashTransactionDetails_Account_CashTrans ON dbo.tblCashTransactionDetails (fkAcctID, fkCtrnsID);
-- ================================================================================================
-- 📄 Table: tblJournalEntryAttachment, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblJournalEntryAttachment(
    AtchID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (AtchID ASC),
    fkEntID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),
    AtchFileName NVARCHAR(200) NOT NULL,
    AtchFilePath NVARCHAR(500) NOT NULL,
    AtchDis BIT NOT NULL DEFAULT(0),
    AtchUsrIns INT NULL,
    AtchTimIns DATETIME NULL DEFAULT(GETDATE()),
    AtchUsrUpd INT NULL,
    AtchTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblJournalEntryAttachment_EntryID ON tblJournalEntryAttachment(fkEntID);
-- ================================================================================================
-- 📄 Table: tblJournalEntryLinking, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblJournalEntryLinking(
    LnkID INT IDENTITY(1,1) NOT NULL  PRIMARY KEY CLUSTERED (LnkID ASC),
    fkEntID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),
    fkDocID INT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    LnkfkEntID INT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),
    LnkType NVARCHAR(50) NULL,   -- Doc / Entry / Auto
    LnkDis BIT NOT NULL DEFAULT(0),
    LnkUsrIns INT NULL,
    LnkTimIns DATETIME NULL DEFAULT(GETDATE()),
    LnkUsrUpd INT NULL,
    LnkTimUpd DATETIME NULL DEFAULT(GETDATE()) 
);
CREATE INDEX IX_tblJournalEntryLinking_EntryID ON tblJournalEntryLinking(fkEntID);
CREATE INDEX IX_tblJournalEntryLinking_LinkedDocID ON tblJournalEntryLinking(fkDocID);
-- ================================================================================================
-- 📄 Table: tblJournalEntryStatusHistory, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblJournalEntryStatusHistory(
    StatID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (StatID ASC),
    fkEntID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),
    StatOldStatus INT NULL,
    StatNewStatus INT NULL,
    StatDate DATETIME NOT NULL,
    StatDis BIT NOT NULL DEFAULT(0),
    StatUsrIns INT NULL,
    StatTimIns DATETIME NULL DEFAULT(GETDATE()),
    StatUsrUpd INT NULL,
    StatTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblJournalEntryStatusHistory_EntryID ON tblJournalEntryStatusHistory(fkEntID);
-- ================================================================================================
-- 📄 Table: tblGeneralLedger, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblGeneralLedger(
    gLedID        INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (gLedID ASC),
    fkEntID         INT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),               
    fkJesID      INT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntrySub(JesID),              
    fkDocID           INT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),              
    fkdbtID        INT NULL FOREIGN KEY REFERENCES dbo.tblDebtor(dbtID),               
    fkCredID      INT NULL FOREIGN KEY REFERENCES dbo.tblCreditor(CredID),              
    fkbnfID          INT NULL FOREIGN KEY REFERENCES dbo.tblBankFile(bnfID),              
    fkccnID    INT NULL FOREIGN KEY REFERENCES dbo.tblCostcenter(ccnID),               
    fkAcctID   INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),           
    gLedTransDate       DATETIME NOT NULL,
    gLedDebit           DECIMAL(18,2) NULL,
    gLedCredit          DECIMAL(18,2) NULL,
    fkCurrID      INT NULL  FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    gLedAmountForeign   DECIMAL(18,2) NULL,
    gLedBalanceAfter    DECIMAL(18,2) NULL,
    gLedDescription     NVARCHAR(500) NULL,
    gLedDis BIT NOT NULL DEFAULT(0),
    gLedUsrIns INT NULL,
    gLedTimIns DATETIME NULL DEFAULT(GETDATE()),
    gLedUsrUpd INT NULL,
    gLedTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblGeneralLedger_Account ON dbo.tblGeneralLedger(fkAcctID);
CREATE INDEX IX_tblGeneralLedger_TransDate ON dbo.tblGeneralLedger(gLedTransDate);
CREATE INDEX IX_tblGeneralLedger_DocID ON dbo.tblGeneralLedger(fkDocID);
CREATE INDEX IX_tblGeneralLedger_EntryID ON dbo.tblGeneralLedger(fkEntID);
CREATE INDEX IX_tblGeneralLedger_DebtorID ON dbo.tblGeneralLedger(fkdbtID);
CREATE INDEX IX_tblGeneralLedger_BankID ON dbo.tblGeneralLedger(fkbnfID);
CREATE INDEX IX_tblGeneralLedger_CostcenterID ON dbo.tblGeneralLedger(fkccnID);
CREATE INDEX IX_tblGeneralLedger_CurrID ON dbo.tblGeneralLedger(fkCurrID);
-- ================================================================================================
-- 📄 Table: tblLedgerAccountSummary, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblLedgerAccountSummary(
    LaSmID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (LaSmID ASC),
    fkAcctID INT NOT NULL  FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    LaSmOpeningDebit DECIMAL(18,2) NOT NULL DEFAULT(0),
    LaSmOpeningCredit DECIMAL(18,2) NOT NULL DEFAULT(0),
    LaSmPeriodDebit DECIMAL(18,2) NOT NULL DEFAULT(0),
    LaSmPeriodCredit DECIMAL(18,2) NOT NULL DEFAULT(0),
    LaSmClosingDebit DECIMAL(18,2) NOT NULL DEFAULT(0),
    LaSmClosingCredit DECIMAL(18,2) NOT NULL DEFAULT(0),
    fkCurrID INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    LaSmDis BIT NOT NULL DEFAULT(0),
    LaSmUsrIns INT NULL,
    LaSmTimIns DATETIME NULL DEFAULT(GETDATE()),
    LaSmUsrUpd INT NULL,
    LaSmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblLedgerAccountSummary_Account  ON tblLedgerAccountSummary(fkAcctID);
-- ================================================================================================
-- 📄 Table: tblLedgerYearlySummary, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblLedgerYearlySummary(
    YrlySID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (YrlySID ASC),
    fkAcctID INT NOT NULL FOREIGN KEY (fkAcctID) REFERENCES dbo.tblAccountsTree(AcctID),
    YrlySYear INT NOT NULL,
    YrlySDebitTotal DECIMAL(18,2) NOT NULL DEFAULT(0),
    YrlySCreditTotal DECIMAL(18,2) NOT NULL DEFAULT(0),
    YrlySBalance DECIMAL(18,2) NOT NULL DEFAULT(0),
    fkCurrID INT NULL FOREIGN KEY (fkCurrID) REFERENCES dbo.tblCurrency(CurrID),
    fkccnID INT NULL FOREIGN KEY (fkccnID) REFERENCES dbo.tblCostcenter(ccnID),
    fkdbtID INT NULL FOREIGN KEY (fkdbtID) REFERENCES dbo.tblDebtor(dbtID),
    fkbnfID INT NULL FOREIGN KEY (fkbnfID) REFERENCES dbo.tblBankFile(bnfID),
    YrlySDis BIT NOT NULL DEFAULT(0),
    YrlySUsrIns INT NULL,
    YrlySTimIns DATETIME NULL DEFAULT(GETDATE()),
    YrlySUsrUpd INT NULL,
    YrlySTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblLedgerYearlySummary_AccountYear ON tblLedgerYearlySummary(fkAcctID, YrlySYear);
-- ================================================================================================
-- 📄 Table: tblLedgerMonthlySummary, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblLedgerMonthlySummary(
    MonsID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (MonsID ASC),
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    MonsYear INT NOT NULL,
    MonsMonth INT NOT NULL,
    MonsDebitTotal DECIMAL(18,2) NOT NULL DEFAULT(0),
    MonsCreditTotal DECIMAL(18,2) NOT NULL DEFAULT(0),
    MonsBalance DECIMAL(18,2) NOT NULL DEFAULT(0),
    fkCurrID INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    fkccnID INT NULL FOREIGN KEY REFERENCES dbo.tblCostcenter(ccnID),
    fkdbtID INT NULL FOREIGN KEY REFERENCES dbo.tblDebtor(dbtID),
    fkbnfID INT NULL FOREIGN KEY REFERENCES dbo.tblBankFile(bnfID),
    MonsDis BIT NOT NULL DEFAULT(0),
    MonsUsrIns INT NULL,
    MonsTimIns DATETIME NULL DEFAULT(GETDATE()),
    MonsUsrUpd INT NULL,
    MonsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblLedgerMonthlySummary_AccountYM ON tblLedgerMonthlySummary(fkAcctID, MonsYear, MonsMonth);
CREATE INDEX IX_tblLedgerMonthlySummary_Costcenter ON tblLedgerMonthlySummary(fkccnID);
-- ================================================================================================
-- 📄 Table: tblLedgerDailySummary, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblLedgerDailySummary(
    DlSmID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (DlSmID ASC),
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    DlSmDate DATE NOT NULL,
    DlSmDebitTotal DECIMAL(18,2) NOT NULL DEFAULT(0),
    DlSmCreditTotal DECIMAL(18,2) NOT NULL DEFAULT(0),
    DlSmBalance DECIMAL(18,2) NOT NULL DEFAULT(0),
    fkCurrID INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    fkccnID INT NULL FOREIGN KEY REFERENCES dbo.tblCostcenter(ccnID),
    fkdbtID INT NULL FOREIGN KEY REFERENCES dbo.tblDebtor(dbtID),
    fkbnfID INT NULL FOREIGN KEY REFERENCES dbo.tblBankFile(bnfID),
    DlSmDis BIT NOT NULL DEFAULT(0),
    DlSmUsrIns INT NULL,
    DlSmTimIns DATETIME NULL DEFAULT(GETDATE()),
    DlSmUsrUpd INT NULL,
    DlSmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblLedgerDailySummary_AccountDate ON tblLedgerDailySummary(fkAcctID, DlSmDate);
CREATE INDEX IX_tblLedgerDailySummary_Costcenter ON tblLedgerDailySummary(fkccnID);
CREATE INDEX IX_tblLedgerDailySummary_Debtor ON tblLedgerDailySummary(fkdbtID);
-- ================================================================================================
-- 📄 Table: tblBankLedger, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBankLedger(
    bnLdID       INT IDENTITY(1,1) NOT NULL  PRIMARY KEY CLUSTERED (bnLdID ASC),
    fkbnfID         INT NOT NULL FOREIGN KEY REFERENCES dbo.tblBankFile(bnfID),          
    bnLdTransType      NVARCHAR(50) NOT NULL,
    bnLdDocType        NVARCHAR(50) NULL,     
    fkDocID          INT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),              
    bnLdDebit          DECIMAL(18,2) NOT NULL DEFAULT(0),
    bnLdCredit         DECIMAL(18,2) NOT NULL DEFAULT(0),
    bnLdBalanceAfter   DECIMAL(18,2) NOT NULL,   
    bnLdTransDate      DATETIME NOT NULL,
    bnLdNotes          NVARCHAR(500) NULL,
    fkEntID        INT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),              
    bnLdDis BIT NOT NULL DEFAULT(0),
    bnLdUsrIns INT NULL,
    bnLdTimIns DATETIME NULL DEFAULT(GETDATE()),
    bnLdUsrUpd INT NULL,
    bnLdTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblBankLedger_BankID ON dbo.tblBankLedger(fkbnfID);
CREATE INDEX IX_tblBankLedger_TransDate ON dbo.tblBankLedger(bnLdTransDate);
CREATE INDEX IX_tblBankLedger_Doc ON dbo.tblBankLedger(bnLdDocType, fkDocID);
CREATE INDEX IX_tblBankLedger_TransType ON dbo.tblBankLedger(bnLdTransType);
CREATE INDEX IX_tblBankLedger_EntryID ON dbo.tblBankLedger(fkEntID);
-- ================================================================================================
-- 📄 Table: tblBankDeposit, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBankDeposit(
    DepsID      INT IDENTITY(1,1) NOT NULL  PRIMARY KEY CLUSTERED (DepsID ASC),
    fkbnfID         INT NOT NULL FOREIGN KEY REFERENCES dbo.tblBankFile(bnfID),              
    fkBoxID      INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountBox(BoxID),              
    DepsAmount         DECIMAL(18,2) NOT NULL,
    DepsDate    DATETIME NOT NULL,
    DepsReferenceNumber NVARCHAR(50) NULL,
    DepsNotes           NVARCHAR(500) NULL,
    fkbnLdID       INT NULL  FOREIGN KEY REFERENCES dbo.tblBankLedger(bnLdID),                  
    fkEntID        INT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),                  
    DepsDis BIT NOT NULL DEFAULT(0),
    DepsUsrIns INT NULL,
    DepsTimIns DATETIME NULL DEFAULT(GETDATE()),
    DepsUsrUpd INT NULL,
    DepsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblBankDeposit_BankID ON dbo.tblBankDeposit(fkbnfID);
CREATE INDEX IX_tblBankDeposit_CashBoxID ON dbo.tblBankDeposit(fkBoxID);
CREATE INDEX IX_tblBankDeposit_DepositDate ON dbo.tblBankDeposit(DepsDate);
CREATE INDEX IX_tblBankDeposit_ReferenceNumber ON dbo.tblBankDeposit(DepsReferenceNumber);
CREATE INDEX IX_tblBankDeposit_LedgerID ON dbo.tblBankDeposit(fkbnLdID);
-- ================================================================================================
-- 📄 Table: tblBankWithdrawal, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBankWithdrawal(
    bnwdID   INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (bnwdID ASC),
    fkbnfID         INT NOT NULL FOREIGN KEY REFERENCES dbo.tblBankFile(bnfID),              
    fkBoxID      INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountBox(BoxID),              
    Amount         DECIMAL(18,2) NOT NULL,
    bnwdDate DATETIME NOT NULL,
    bnwdReferenceNumber NVARCHAR(50) NULL,
    bnwdNotes           NVARCHAR(500) NULL,
    fkbnLdID       INT NULL FOREIGN KEY REFERENCES dbo.tblBankLedger(bnLdID),                  
    fkEntID        INT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),                  
    bnwdDis BIT NOT NULL DEFAULT(0),
    bnwdUsrIns INT NULL,
    bnwdTimIns DATETIME NULL DEFAULT(GETDATE()),
    bnwdUsrUpd INT NULL,
    bnwdTimUpd DATETIME NULL DEFAULT(GETDATE()) 
);
CREATE INDEX IX_tblBankWithdrawal_BankID ON dbo.tblBankWithdrawal(fkbnfID);
CREATE INDEX IX_tblBankWithdrawal_CashBoxID ON dbo.tblBankWithdrawal(fkBoxID);
CREATE INDEX IX_tblBankWithdrawal_WithdrawalDate ON dbo.tblBankWithdrawal(bnwdDate);
CREATE INDEX IX_tblBankWithdrawal_ReferenceNumber ON dbo.tblBankWithdrawal(bnwdReferenceNumber);
CREATE INDEX IX_tblBankWithdrawal_LedgerID ON dbo.tblBankWithdrawal(fkbnLdID);
-- ================================================================================================
-- 📄 Table: tblBankTransfer, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBankTransfer(
    TransID      INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (TransID ASC),
    fkFromBankID      INT NOT NULL FOREIGN KEY REFERENCES dbo.tblBankFile(bnfID),
    fkToBankID        INT NOT NULL FOREIGN KEY REFERENCES dbo.tblBankFile(bnfID),
    Amount          DECIMAL(18,2) NOT NULL,
    TransDate    DATETIME NOT NULL,
    TransReferenceNumber NVARCHAR(50) NULL,
    TransNotes           NVARCHAR(500) NULL,
    fkFromLedgerID    INT NULL FOREIGN KEY REFERENCES dbo.tblBankLedger(bnLdID),
    fkToLedgerID      INT NULL FOREIGN KEY REFERENCES dbo.tblBankLedger(bnLdID),
    fkEntID         INT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),
    TransDis BIT NOT NULL DEFAULT(0),
    TransUsrIns INT NULL,
    TransTimIns DATETIME NULL DEFAULT(GETDATE()),
    TransUsrUpd INT NULL,
    TransTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblBankTransfer_FromBankID ON dbo.tblBankTransfer(fkFromBankID);
CREATE INDEX IX_tblBankTransfer_ToBankID ON dbo.tblBankTransfer(fkToBankID);
CREATE INDEX IX_tblBankTransfer_TransferDate ON dbo.tblBankTransfer(TransDate);
CREATE INDEX IX_tblBankTransfer_ReferenceNumber ON dbo.tblBankTransfer(TransReferenceNumber);
CREATE INDEX IX_tblBankTransfer_Ledgers ON dbo.tblBankTransfer(fkFromLedgerID,fkToLedgerID);
-- ================================================================================================
-- 📄 Table: tblDailyEntryType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDailyEntryType(
	DlyEntTyId int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (DlyEntTyId ASC),
	DlyEntTyName nvarchar(50) NULL,
	DlyEntTyDis BIT NOT NULL DEFAULT(0),
	DlyEntTyUsrIns int NULL,
	DlyEntTyTimIns DATETIME NULL DEFAULT(GETDATE()),
	DlyEntTyUsrUpd int NULL,
	DlyEntTyTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 Table: tblDailyEntry, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDailyEntry(
	DlyEntId int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (DlyEntId ASC),
    fkDlyEntTyId INT NOT NULL  FOREIGN KEY REFERENCES dbo.tblDailyEntryType(DlyEntTyId), 
	DlyEntDis BIT NOT NULL DEFAULT(0),
	DlyEntUsrIns int NULL,
	DlyEntTimIns DATETIME NULL DEFAULT(GETDATE()),
	DlyEntUsrUpd int NULL,
	DlyEntTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 Table: tblDailyEntryDetails, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDailyEntryDetails(
	DlyEntdtId int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (DlyEntdtId ASC),
	DlyEntdtDescription nvarchar(50) NULL,
    fkDlyEntdtTyId INT NOT NULL  FOREIGN KEY REFERENCES dbo.tblDailyEntryType(DlyEntTyId),
    fkDlyEntdtId INT NOT NULL  FOREIGN KEY REFERENCES dbo.tblDailyEntry(DlyEntId),
	DlyEntdtDis BIT NOT NULL DEFAULT(0),
	DlyEntdtUsrIns int NULL,
	DlyEntdtTimIns DATETIME NULL DEFAULT(GETDATE()),
	DlyEntdtUsrUpd int NULL,
	DlyEntdtTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 Table: tblDailyCostCenter, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDailyCostCenter(
	DlyCstCntrID int IDENTITY(1,1) NOT NULL  PRIMARY KEY CLUSTERED (DlyCstCntrID ASC),
	fkccnID INT NULL FOREIGN KEY REFERENCES dbo.tblCostCenter(ccnID),
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
	fkDlyEntdtId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDailyEntryDetails(DlyEntdtId),
	DlyCstCntrAmount float NULL,
	DlyCstCntrDis BIT NOT NULL DEFAULT(0),
	DlyCstCntrUsrIns int NULL,
	DlyCstCntrTimIns DATETIME NULL DEFAULT(GETDATE()),
	DlyCstCntrUsrUpd int NULL,
	DlyCstCntrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 Table: tblDailyEntryDocImage, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDailyEntryDocImage(
	DlyEntDocImgID int IDENTITY(1,1) NOT NULL  PRIMARY KEY CLUSTERED (DlyEntDocImgID ASC),
    fkDlyEntdtId INT NOT NULL  FOREIGN KEY REFERENCES dbo.tblDailyEntry(DlyEntId),
    fkDocTID INT NOT NULL  FOREIGN KEY REFERENCES dbo.tblDocType(DocTID),
    fkDocID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    DlyEntDocImgDescription nvarchar(50) NULL,
	DlyEntDocImgImage varbinary(max) NULL,
    DlyEntDocImgFileIcon varbinary(max) NULL,
	DlyEntDocImgFileName nvarchar(50) NULL,
	DlyEntDocImgFileExtension nvarchar(50) NULL,
	DlyEntDocImgDis BIT NOT NULL DEFAULT(0),
	DlyEntDocImgUsrIns int NULL,
	DlyEntDocImgTimIns DATETIME NULL DEFAULT(GETDATE()),
	DlyEntDocImgUsrUpd int NULL,
	DlyEntDocImgTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblPatientTypes, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPatientTypes(
    PatTID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (PatTID ASC),
    PatTNameAr NVARCHAR(100) NOT NULL,
    PatTNameEn NVARCHAR(100) NOT NULL,
    PatTCodeAr nvarchar(50) NULL,
    PatTCodeEn nvarchar(50) NULL,
    PatTDescription NVARCHAR(255) NULL,
    PatTIsActive BIT DEFAULT 1 ,
    PatTDis BIT NOT NULL DEFAULT(0),
    PatTUsrIns INT NULL,
    PatTTimIns DATETIME NULL DEFAULT(GETDATE()),
    PatTUsrUpd INT NULL,
    PatTTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblPatientTypes_PatientTypeName ON dbo.tblPatientTypes (PatTNameAr);
CREATE NONCLUSTERED INDEX IX_tblPatientTypes_IsActive ON dbo.tblPatientTypes (PatTIsActive);
CREATE NONCLUSTERED INDEX IX_tblPatientTypes_IsActive_Name ON dbo.tblPatientTypes (PatTIsActive,PatTNameAr);
-- ================================================================================================
-- 📄 TABLE: tblPatients, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPatients(
    PatID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (PatID ASC),
    PatMRN INT NOT NULL UNIQUE,                 
    PatParentMRN INT NULL,                      
    PatNationality VARCHAR(20) NOT NULL,
    PatPassportNo NVARCHAR(50) NULL,
    PatFullName NVARCHAR(200) NOT NULL,        
    PatDateOfBirth DATE NOT NULL,
	PatAgeDay int NULL,
	PatAgeMonth int NULL,
	PatAgeYear int NULL,
    PatGender CHAR(1) NOT NULL CHECK (patGender IN ('M','F','U')),
    PatBloodGroup NVARCHAR(3) NULL CHECK ( PatBloodGroup IS NULL OR PatBloodGroup IN ('A+','A-','B+','B-','AB+','AB-','O+','O-')), 
    PatJobName NVARCHAR(200) NULL,             
    PatPlaceOfWork NVARCHAR(200) NULL,
    PatMaritalStatus    NVARCHAR(20) NULL CHECK ( PatMaritalStatus IS NULL OR PatMaritalStatus IN ('SINGLE','MARRIED','DIVORCED','WIDOWED','OTHER')),
    PatMobile           NVARCHAR(30) NULL,
    PatEmail            NVARCHAR(254) NULL,
    PatAddress          NVARCHAR(500) NULL,
    PatEmergencyContact NVARCHAR(200) NULL,
    PatEmergencyPhone   NVARCHAR(30) NULL,
    PatRegistrationDate  DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    PatFileType NVARCHAR(50) NOT NULL CHECK (PatFileType IN (N'شخصي', N'عائلة')),
    fkinsPID INT NULL FOREIGN KEY REFERENCES dbo.tblInsurancePolicies(insPID),
    fkClssID INT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceClasses(ClssID),
    fkConComID INT FOREIGN KEY REFERENCES dbo.tblContractCompanies(ConComID),
    fkEmpID INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkpayID   INT NOT NULL FOREIGN KEY REFERENCES dbo.tblRCMPayer(payID),
    fkTrmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPolicyTerms(TrmID),
    fkCtyID INT NULL FOREIGN KEY REFERENCES dbo.tblCity(CtyID),
	fkGvnID INT NOT NULL FOREIGN KEY REFERENCES tblGovernorate(GvnID),
    fkPatTID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatientTypes(PatTID),
    fkNatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblNationality(NatID),
    fkstrParentStoreId  INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkinsID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceProvider(insID),
    fkccnID INT NULL FOREIGN KEY REFERENCES dbo.tblCostCenter(ccnID),
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
 	PatInsuranceCardNO nvarchar(50) NULL,
	PatPostalCode nvarchar(50) NULL,
	PatFax nvarchar(50) NULL,
    NationalID INT NOT NULL,
    PatNphiesMemberID NVARCHAR(50) NULL,
    PatNphiesEligibilityStatus NVARCHAR(50) NULL,
    PatNphiesLastSync DATETIME NULL,
    PatDis BIT NOT NULL DEFAULT(0),
    PatUsrIns INT NULL,
    PatTimIns DATETIME NULL DEFAULT(GETDATE()),
    PatUsrUpd INT NULL,
    PatTimUpd DATETIME NULL DEFAULT(GETDATE()),
    PatIsDeceased BIT NOT NULL CONSTRAINT DF_tblHISPatient_IsDeceased DEFAULT (0),
    PatIsActive   BIT NOT NULL CONSTRAINT DF_tblHISPatient_IsActive DEFAULT (1),
    PatCreatedAt  DATETIME2(0) NOT NULL CONSTRAINT DF_tblHISPatient_CreatedAt DEFAULT (SYSDATETIME()),
    PatUpdatedAt  DATETIME2(0) NULL,
    PatRowVersion ROWVERSION NOT NULL,
	PatReligion nvarchar(50) NULL,
    PatAmount float NULL,
	PatDebtLimit float NULL,
	PatDiscount int NULL,
	PatNots nvarchar(50) NULL,
	PatWeight int NULL,
	PatLenght int NULL,
	PatBloodType int NULL,
	PatAccount int NULL,
	PatopenningBalance float NULL,
	PatcurrentBalance float NULL,
	PatRegisterationDate datetime NULL,
	PatDateLastSeen datetime NULL,
	PatStress bit NULL,
	PatDiabetes bit NULL,
	PatSmoking bit NULL,
	PatOpeningBalance float NULL,
	PatIsCreditable bit NULL,
	DiscountPercentage float NULL,
	PatFixedDiscount int NULL,
	PatBankAccount nvarchar(50) NULL
);
CREATE UNIQUE INDEX UX_tblPatient_NationalID ON dbo.tblPatients(fkNatID) WHERE fkNatID IS NOT NULL;
CREATE UNIQUE INDEX UX_tblPatients_PassportNo ON dbo.tblPatients(patPassportNo) WHERE patPassportNo IS NOT NULL;
-- ================================================================================================
-- 📄 TABLE: tblPatientAccounts, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPatientAccounts(
    PatAccID INT IDENTITY(1,1) PRIMARY KEY,
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    PatAccNo NVARCHAR(50) NULL,
    PatAccBalance DECIMAL(18,2) NOT NULL DEFAULT 0,
    PatAccDis BIT NOT NULL DEFAULT(0),
    PatAccUsrIns INT NULL,
    PatAccTimIns DATETIME NULL DEFAULT(GETDATE()),
    PatAccUsrUpd INT NULL,
    PatAccTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 Table: tblClaims, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblClaims (
    ClmID INT IDENTITY(1,1) PRIMARY KEY,
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkinsPID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsurancePolicies(insPID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    ClmAmount DECIMAL(18,2) NOT NULL,
    NphiesClaimID NVARCHAR(50) NULL, -- رقم المطالبة عند نفيس
    NphiesStatus NVARCHAR(50) NULL,  -- الحالة (Submitted / Approved / Rejected)
    SubmissionDate DATETIME NULL,
    ResponseDate DATETIME NULL,
    ClmDis BIT NOT NULL DEFAULT(0),
    ClmUsrIns INT NULL,
    ClmTimIns DATETIME NULL DEFAULT(GETDATE()),
    ClmUsrUpd INT NULL,
    ClmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblSupplierType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSupplierType(
    SupTID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (SupTID ASC),
    SupTName NVARCHAR(100) NOT NULL,
    SupTNotes NVARCHAR(250) NULL,
    SupTDis BIT NOT NULL DEFAULT(0),
    SupTUsrIns INT NULL,
    SupTTimIns DATETIME NULL DEFAULT(GETDATE()),
    SupTUsrUpd INT NULL,
    SupTTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblSupplierType_Name ON dbo.tblSupplierType (SupTName);
-- ================================================================================================
-- 📄 TABLE: tblSupplier, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSupplier(
    SupID INT IDENTITY(1,1) NOT NULL  PRIMARY KEY CLUSTERED (SupID ASC),
    SupNo INT NOT NULL,
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    SupName NVARCHAR(150) NOT NULL,
    fkSupTID INT NULL FOREIGN KEY REFERENCES dbo.tblSupplierType(SupTID),
    SupPhone NVARCHAR(20) NULL,
    fkCnrID INT NULL FOREIGN KEY REFERENCES dbo.tblCountry(CnrID),
    fkCtyID INT NULL FOREIGN KEY REFERENCES dbo.tblCity(CtyID),
    SupAddress NVARCHAR(200) NULL,
    SupEmail NVARCHAR(100) NULL,
    SupTaxNo NVARCHAR(50) NULL,
    fkpmthID INT NULL FOREIGN KEY REFERENCES dbo.tblPaymentMethods(pmthID),
    fkCurrID INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    fkStrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),
    SupStatus INT NULL DEFAULT(0),
    SupDis BIT NOT NULL DEFAULT(0),
    SupUsrIns INT NULL,
    SupTimIns DATETIME NULL DEFAULT(GETDATE()),
    SupUsrUpd INT NULL,
    SupTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblSupplier_SupplierNo ON dbo.tblSupplier (SupNo);
CREATE NONCLUSTERED INDEX IX_tblSupplier_AccountTree ON dbo.tblSupplier (fkAcctID);
CREATE NONCLUSTERED INDEX IX_tblSupplier_Name ON dbo.tblSupplier (SupName);
CREATE NONCLUSTERED INDEX IX_tblSupplier_SupplierType ON dbo.tblSupplier (fkSupTID);
CREATE NONCLUSTERED INDEX IX_tblSupplier_Country ON dbo.tblSupplier (fkCnrID);
CREATE NONCLUSTERED INDEX IX_tblSupplier_City ON dbo.tblSupplier (fkCtyID);
CREATE NONCLUSTERED INDEX IX_tblSupplier_PaymentMethod ON dbo.tblSupplier (fkpmthID);
CREATE NONCLUSTERED INDEX IX_tblSupplier_Currency ON dbo.tblSupplier (fkCurrID);
CREATE NONCLUSTERED INDEX IX_tblSupplier_Branch ON dbo.tblSupplier (fkStrID);
CREATE NONCLUSTERED INDEX IX_tblSupplier_Status ON dbo.tblSupplier (SupStatus);
CREATE NONCLUSTERED INDEX IX_tblSupplier_TaxNo ON dbo.tblSupplier (SupTaxNo);
CREATE NONCLUSTERED INDEX IX_tblSupplier_Name_Status ON dbo.tblSupplier (SupName, SupStatus);
CREATE NONCLUSTERED INDEX IX_tblSupplier_Country_City ON dbo.tblSupplier (fkCnrID, fkCtyID);
-- ================================================================================================
-- 📄 TABLE: tblSupplierContacts, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
CREATE TABLE dbo.tblSupplierContacts(
    ContID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ContID ASC),
    fkSupID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSupplier(SupID),
    ContName NVARCHAR(100) NOT NULL,
    ContMobile NVARCHAR(20) NULL,
    ContTel NVARCHAR(20) NULL,
    ContJob NVARCHAR(100) NULL,
    ContNotes NVARCHAR(500) NULL,
    ContDis BIT NOT NULL DEFAULT(0),
    ContUsrIns INT NULL,
    ContTimIns DATETIME NULL DEFAULT(GETDATE()),
    ContUsrUpd INT NULL,
    ContTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblSupplierContacts_SupplierID ON dbo.tblSupplierContacts (fkSupID);
CREATE NONCLUSTERED INDEX IX_tblSupplierContacts_Name ON dbo.tblSupplierContacts (ContName);
CREATE NONCLUSTERED INDEX IX_tblSupplierContacts_Mobile ON dbo.tblSupplierContacts (ContMobile);
-- ================================================================================================
-- 📄 TABLE: tblSupplierBankAccount, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
CREATE TABLE dbo.tblSupplierBankAccount(
    SupbnAcID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (SupbnAcID ASC),
    fkSupID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSupplier(SupID),
    SupbnAcName NVARCHAR(200) NOT NULL,
    SupbnAcNo NVARCHAR(100) NOT NULL,
    SupbnAcIBAN NVARCHAR(100) NULL,
    SupbnAcNotes NVARCHAR(250) NULL,
    SupbnAcDis BIT NOT NULL DEFAULT(0),
    SupbnAcUsrIns INT NULL,
    SupbnAcTimIns DATETIME NULL DEFAULT(GETDATE()),
    SupbnAcUsrUpd INT NULL,
    SupbnAcTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblSupplierBankAccount_SupplierID ON dbo.tblSupplierBankAccount (fkSupID);
CREATE NONCLUSTERED INDEX IX_tblSupplierBankAccount_BankName ON dbo.tblSupplierBankAccount (SupbnAcName);
CREATE NONCLUSTERED INDEX IX_tblSupplierBankAccount_AccountNo ON dbo.tblSupplierBankAccount (SupbnAcNo);
CREATE NONCLUSTERED INDEX IX_tblSupplierBankAccount_IBAN ON dbo.tblSupplierBankAccount (SupbnAcIBAN);
-- ================================================================================================
-- 📄 TABLE: tblItemExpiredate, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemExpiredate(
    expId INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (expId ASC),
    fkSupID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSupplier(SupID),
    fkContID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSupplierContacts(ContID),
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkItmUID INT NULL FOREIGN KEY REFERENCES dbo.tblItemUnits(ItmUID),
    expPrdMsurStatus TINYINT NOT NULL,
    expQuan DECIMAL(18,4) NOT NULL,
    expPrdDate DATE NOT NULL,
    expDate DATE NOT NULL,
    fkStrId INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    expStatus TINYINT NOT NULL DEFAULT(0),
    expDis BIT NOT NULL DEFAULT(0),
    expUsrIns INT NULL,
    expTimIns DATETIME NULL DEFAULT(GETDATE()),
    expUsrUpd INT NULL,
    expTimUpd DATETIME NULL DEFAULT(GETDATE())
);

CREATE NONCLUSTERED INDEX IX_tblItemExpiredate_Supplier ON dbo.tblItemExpiredate (fkSupID);
CREATE NONCLUSTERED INDEX IX_tblItemExpiredate_Item ON dbo.tblItemExpiredate (fkItmID);
CREATE NONCLUSTERED INDEX IX_tblItemExpiredate_ExpiryDate ON dbo.tblItemExpiredate (expDate);
CREATE NONCLUSTERED INDEX IX_tblItemExpiredate_Store ON dbo.tblItemExpiredate (fkStrId);
-- ================================================================================================
-- 📄 Table: tblCheck, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCheck(
    ChckID        INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ChckID ASC),
    fkbnfID         INT NOT NULL FOREIGN KEY REFERENCES dbo.tblBankFile(bnfID),
    fkDocTID        INT NOT NULL  FOREIGN KEY REFERENCES dbo.tblDocType(DocTID),
    fkDocID          INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    ChckNumber    NVARCHAR(50) NOT NULL,
    ChckAmount         DECIMAL(18,2) NOT NULL,
    ChckIssueDate      DATETIME NOT NULL,
    ChckDueDate        DATETIME NOT NULL,
    ChckStatus         NVARCHAR(50) NOT NULL DEFAULT('Issued'),
    ChckPayee          NVARCHAR(200) NULL,
    ChckDetails        NVARCHAR(MAX) NULL,
    fkPatID      INT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkComID      INT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    fkSupID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSupplier(SupID),
    fkbnLdID       INT NULL FOREIGN KEY REFERENCES dbo.tblBankLedger(bnLdID),
    fkEntID        INT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),
    ChckDis BIT NOT NULL DEFAULT(0),
    ChckUsrIns INT NULL,
    ChckTimIns DATETIME NULL DEFAULT(GETDATE()),
    ChckUsrUpd INT NULL,
    ChckTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblCheck_BankID ON dbo.tblCheck(fkbnfID);
CREATE INDEX IX_tblCheck_CheckNumber ON dbo.tblCheck(ChckNumber);
CREATE INDEX IX_tblCheck_Dates ON dbo.tblCheck(ChckIssueDate, ChckDueDate);
CREATE INDEX IX_tblCheck_Doc ON dbo.tblCheck(fkDocTID, fkDocID);
CREATE INDEX IX_tblCheck_Patient ON dbo.tblCheck(fkPatID);
CREATE INDEX IX_tblCheck_Company ON dbo.tblCheck(fkComID);
CREATE INDEX IX_tblCheck_Vendor ON dbo.tblCheck(fkSupID);
CREATE INDEX IX_tblCheck_LedgerID ON dbo.tblCheck(fkbnLdID);
-- ================================================================================================
-- 📄 Table: tblBankReconciliation, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBankReconciliation(
    BnkReID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (BnkReID ASC),
    fkbnfID           INT NOT NULL FOREIGN KEY (fkbnfID) REFERENCES dbo.tblBankFile(bnfID),
    BnkReStatementDate    DATETIME NOT NULL,
    BnkReSystemBalance    DECIMAL(18,2) NOT NULL,
    BnkReStatementBalance DECIMAL(18,2) NOT NULL,
    BnkReDifference       DECIMAL(18,2) NOT NULL,
    BnkReNotes            NVARCHAR(500) NULL,
    BnkReDis BIT NOT NULL DEFAULT(0),
    BnkReUsrIns INT NULL,
    BnkReTimIns DATETIME NULL DEFAULT(GETDATE()),
    BnkReUsrUpd INT NULL,
    BnkReTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblBankReconciliation_BankID ON dbo.tblBankReconciliation(fkbnfID);
CREATE INDEX IX_tblBankReconciliation_StatementDate ON dbo.tblBankReconciliation(BnkReStatementBalance);
-- ================================================================================================
-- 📄 Table: tblBankCharges, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBankCharges(
    ChrgID        INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ChrgID ASC),
    fkbnfID          INT NOT NULL FOREIGN KEY (fkbnfID) REFERENCES dbo.tblBankFile(bnfID),              
    ChrgType      NVARCHAR(100) NOT NULL,    -- TransferFee / ServiceFee / StatementFee / CheckFee / Other
    ChrgAmount          DECIMAL(18,2) NOT NULL,
    ChrgDate      DATETIME NOT NULL,
    ChrgReferenceNumber NVARCHAR(50) NULL,
    ChrgNotes           NVARCHAR(500) NULL,
    fkbnLdID        INT NULL FOREIGN KEY REFERENCES dbo.tblBankLedger(bnLdID),                  
    fkEntID         INT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),                  
    ChrgDis BIT NOT NULL DEFAULT(0),
    ChrgUsrIns INT NULL,
    ChrgTimIns DATETIME NULL DEFAULT(GETDATE()),
    ChrgUsrUpd INT NULL,
    ChrgTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblBankCharges_BankID ON dbo.tblBankCharges(fkbnfID);
CREATE INDEX IX_tblBankCharges_ChargeType ON dbo.tblBankCharges(ChrgType);
CREATE INDEX IX_tblBankCharges_ChargeDate ON dbo.tblBankCharges(ChrgDate);
CREATE INDEX IX_tblBankCharges_ReferenceNumber ON dbo.tblBankCharges(ChrgReferenceNumber);
CREATE INDEX IX_tblBankCharges_LedgerID ON dbo.tblBankCharges(fkbnLdID);
-- ================================================================================================
-- 📄 Table: tblBankINTerest, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBankInterest(
    IntrID      INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (IntrID ASC),
    fkbnfID          INT NOT NULL FOREIGN KEY (fkbnfID) REFERENCES dbo.tblBankFile(bnfID),              
    IntrType    NVARCHAR(100) NOT NULL,    -- CreditINTerest / DebitINTerest / Overdraft / DepositINTerest / Other
    IntrAmount          DECIMAL(18,2) NOT NULL,
    IntrDate    DATETIME NOT NULL,
    IntrReferenceNumber NVARCHAR(50) NULL,
    IntrNotes           NVARCHAR(500) NULL,
    fkbnLdID        INT NULL FOREIGN KEY REFERENCES dbo.tblBankLedger(bnLdID),                  
    fkEntID         INT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),                  
    IntrDis BIT NOT NULL DEFAULT(0),
    IntrUsrIns INT NULL,
    IntrTimIns DATETIME NULL DEFAULT(GETDATE()),
    IntrUsrUpd INT NULL,
    IntrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblBankINTerest_BankID ON dbo.tblBankINTerest(fkbnfID);
CREATE INDEX IX_tblBankINTerest_INTerestType ON dbo.tblBankINTerest(IntrType);
CREATE INDEX IX_tblBankINTerest_INTerestDate ON dbo.tblBankINTerest(IntrDate);
CREATE INDEX IX_tblBankINTerest_ReferenceNumber ON dbo.tblBankINTerest(IntrReferenceNumber);
CREATE INDEX IX_tblBankINTerest_LedgerID ON dbo.tblBankINTerest(fkbnLdID);
-- ================================================================================================
-- 📄 Table: tblCatchReceipt, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCatchReceipt(
    CatRID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CatRID ASC),
    fkDocTID        INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDOCType(DocTID),
    fkDocID          INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDOC(DocID),
    CatRAmount         DECIMAL(18,2) NOT NULL,
    CatRDate    DATETIME NOT NULL,
    CatRReferenceNumber NVARCHAR(50) NULL,
    CatRNotes           NVARCHAR(500) NULL,
    fkbnfID          INT NOT NULL FOREIGN KEY (fkbnfID) REFERENCES dbo.tblBankFile(bnfID),              
    fkPatID      INT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkComID      INT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    fkSupID       INT NULL FOREIGN KEY REFERENCES dbo.tblSupplier(SupID),
    CatRCheckNumber    NVARCHAR(50) NULL,
    CatRCheckBankName  NVARCHAR(100) NULL,
    CatRPayee          NVARCHAR(200) NULL,
    CatRDueDate        DATETIME NULL,
    fkbnLdID        INT NULL FOREIGN KEY REFERENCES dbo.tblBankLedger(bnLdID),                  
    fkEntID         INT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID), 
    CatRApproved       BIT NOT NULL DEFAULT(0),
    fkCollectorID    INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(EmpID),
    fkCashierID      INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(EmpID),
    CatRDis BIT NOT NULL DEFAULT(0),
    CatRUsrIns INT NULL,
    CatRTimIns DATETIME NULL DEFAULT(GETDATE()),
    CatRUsrUpd INT NULL,
    CatRTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblCatchReceipt_BankID ON dbo.tblCatchReceipt(fkbnfID);
CREATE INDEX IX_tblCatchReceipt_ReceiptDate ON dbo.tblCatchReceipt(CatRDate);
CREATE INDEX IX_tblCatchReceipt_Doc ON dbo.tblCatchReceipt(fkDocTID, fkDocID);
CREATE INDEX IX_tblCatchReceipt_Patient ON dbo.tblCatchReceipt(fkPatID);
CREATE INDEX IX_tblCatchReceipt_Company ON dbo.tblCatchReceipt(fkComID);
CREATE INDEX IX_tblCatchReceipt_Vendor ON dbo.tblCatchReceipt(fkSupID);
CREATE INDEX IX_tblCatchReceipt_CheckNumber ON dbo.tblCatchReceipt(CatRCheckNumber);
CREATE INDEX IX_tblCatchReceipt_LedgerID ON dbo.tblCatchReceipt(fkbnLdID);
-- ================================================================================================
-- 📄 Table: tblInstallmentPlans, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblInstallmentPlans(
    InstPlID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (InstPlID ASC),
    InstPlCode NVARCHAR(50) NOT NULL UNIQUE,
    InstPlName NVARCHAR(150) NOT NULL,
    InstPlNumberOfInstallments INT NOT NULL,
    InstPlIntervalType NVARCHAR(20) NOT NULL,
    InstPlIntervalValue INT NOT NULL,
    InstPlInterestRate DECIMAL(18,4) NULL,
    InstPlAdministrativeFee DECIMAL(18,2) NULL,
    InstPlDownPaymentPercent DECIMAL(18,4) NULL,
    InstPlStatus BIT NOT NULL DEFAULT(0),
    InstPlNotes NVARCHAR(500) NULL,
    InstPlDis BIT NOT NULL DEFAULT(0),
    InstPlUsrIns INT NULL,
    InstPlTimIns DATETIME NULL DEFAULT(GETDATE()),
    InstPlUsrUpd INT NULL,
    InstPlTimUpd DATETIME NULL DEFAULT(GETDATE())        
);
CREATE UNIQUE NONCLUSTERED INDEX IX_tblInstallmentPlans_PlanCode ON dbo.tblInstallmentPlans (InstPlCode);
CREATE NONCLUSTERED INDEX IX_tblInstallmentPlans_Status ON dbo.tblInstallmentPlans (InstPlStatus);
-- ================================================================================================
-- 📄 TABLE: tblInstallmentCompanies, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblInstallmentCompanies(
    InstcmID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (InstcmID ASC),
    InstcmName NVARCHAR(150) NOT NULL,
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    InstcmPhone NVARCHAR(20) NULL,
    InstcmEmail NVARCHAR(100) NULL,
    InstcmAddress NVARCHAR(200) NULL,
    InstcmContractType NVARCHAR(50) NULL,
    InstcmContractValue DECIMAL(18,2) NULL,
    InstcmStatus BIT DEFAULT(0),
    InstcmNotes NVARCHAR(255) NULL,
    InstcmDis BIT NOT NULL DEFAULT(0),
    InstcmUsrIns INT NULL,
    InstcmTimIns DATETIME NULL DEFAULT(GETDATE()),
    InstcmUsrUpd INT NULL,
    InstcmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblInstallmentCompanies_CompanyName ON dbo.tblInstallmentCompanies (InstcmName);
CREATE NONCLUSTERED INDEX IX_tblInstallmentCompanies_CompanyAccNo ON dbo.tblInstallmentCompanies (fkAcctID);
CREATE NONCLUSTERED INDEX IX_tblInstallmentCompanies_Status ON dbo.tblInstallmentCompanies (InstcmStatus);
CREATE NONCLUSTERED INDEX IX_tblInstallmentCompanies_ContractType ON dbo.tblInstallmentCompanies (InstcmContractType);
CREATE NONCLUSTERED INDEX IX_tblInstallmentCompanies_Dis ON dbo.tblInstallmentCompanies (InstcmDis);
-- ================================================================================================
-- 📄 TABLE: tblVoucher, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblVoucher(
    VouID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (VouID ASC),
    fkDocID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    fkBoxID INT NULL FOREIGN KEY REFERENCES dbo.tblAccountBox(BoxID),
    fkTrsID INT NULL FOREIGN KEY REFERENCES dbo.tblTreasury(TrsID),
    VouType INT NOT NULL,        -- نوع السند (توريد/صرف)
    VouDate DATETIME NOT NULL,
    VouRefNo NVARCHAR(50) NULL,
    VouNotes NVARCHAR(MAX) NULL,
    fkCurrID INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    VouIsDeleted BIT NULL,       -- is_deleted (حالة الحذف)
    VouDis BIT NOT NULL DEFAULT(0),
    VouUsrIns INT NULL,
    VouTimIns DATETIME NULL DEFAULT(GETDATE()),
    VouUsrUpd INT NULL,
    VouTimUpd DATETIME NULL DEFAULT(GETDATE()) 
);
CREATE NONCLUSTERED INDEX IX_tblVoucher_DocID ON dbo.tblVoucher (fkDocID);
CREATE NONCLUSTERED INDEX IX_tblVoucher_BoxID ON dbo.tblVoucher (fkBoxID);
CREATE NONCLUSTERED INDEX IX_tblVoucher_TreasuryID ON dbo.tblVoucher (fkTrsID);
CREATE NONCLUSTERED INDEX IX_tblVoucher_VoucherType ON dbo.tblVoucher (VouType);
CREATE NONCLUSTERED INDEX IX_tblVoucher_VoucherDate ON dbo.tblVoucher (VouDate);
CREATE NONCLUSTERED INDEX IX_tblVoucher_RefNo ON dbo.tblVoucher (VouRefNo);
CREATE NONCLUSTERED INDEX IX_tblVoucher_Date_Type ON dbo.tblVoucher (VouDate, VouType);
CREATE NONCLUSTERED INDEX IX_tblVoucher_Box_Date ON dbo.tblVoucher (fkBoxID, VouDate);
CREATE NONCLUSTERED INDEX IX_tblVoucher_Treasury_Date ON dbo.tblVoucher (fkTrsID, VouDate);
CREATE NONCLUSTERED INDEX IX_tblVoucher_IsDeleted ON dbo.tblVoucher (VouIsDeleted);
-- ================================================================================================
-- 📄 TABLE: tblVoucherDetails, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblVoucherDetails(
    VDetID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (VDetID ASC),
    fkVouID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblVoucher(VouID),
    fkItmID INT NULL FOREIGN KEY REFERENCES dbo.tblItems(itmID),
    fkItmUID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItemUnits(ItmUID),
    VDetQuantity DECIMAL(18,2) NULL,
    VDetPrice DECIMAL(18,2) NULL,
    VDetTotal DECIMAL(18,2) NULL,
    VDetTotalQuantity DECIMAL(18,2) NULL,  -- totquan (إجمالي الكمية)
    fkAcctID INT NOT NULL  FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    VDetDebit DECIMAL(18,2) NULL,     -- مدين
    VDetCredit DECIMAL(18,2) NULL,    -- دائن
    fkccnID INT NULL FOREIGN KEY REFERENCES dbo.tblCostCenter(ccnID),
    VDetNotes NVARCHAR(500) NULL,
    fkCurrID INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    VDetAmountForeign DECIMAL(18,2) NULL,
    VDetDis BIT NOT NULL DEFAULT(0),
    VDetUsrIns INT NULL,
    VDetTimIns DATETIME NULL DEFAULT(GETDATE()),
    VDetUsrUpd INT NULL,
    VDetTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblVoucherDetails_VoucherID ON dbo.tblVoucherDetails (fkVouID);
CREATE NONCLUSTERED INDEX IX_tblVoucherDetails_ItemID ON dbo.tblVoucherDetails (fkItmID);
CREATE NONCLUSTERED INDEX IX_tblVoucherDetails_UnitID ON dbo.tblVoucherDetails (fkItmUID);
CREATE NONCLUSTERED INDEX IX_tblVoucherDetails_AccountfkAcctID ON dbo.tblVoucherDetails (fkAcctID);
CREATE NONCLUSTERED INDEX IX_tblVoucherDetails_CenterID ON dbo.tblVoucherDetails (fkccnID);
CREATE NONCLUSTERED INDEX IX_tblVoucherDetails_CurrID ON dbo.tblVoucherDetails (fkCurrID);
CREATE NONCLUSTERED INDEX IX_tblVoucherDetails_Voucher_Account ON dbo.tblVoucherDetails (fkVouID, fkAcctID);
CREATE NONCLUSTERED INDEX IX_tblVoucherDetails_Account_Center ON dbo.tblVoucherDetails (fkAcctID, fkccnID);
-- ================================================================================================
-- 📄 TABLE: tblReceiptVoucher, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblReceiptVoucher(
    RecVoucID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (RecVoucID ASC),
    RecVoucDate DATETIME NOT NULL,       -- تاريخ القبض
    RecVoucAmount DECIMAL(18,2) NOT NULL,       -- قيمة السند
    RecVoucReferenceNumber NVARCHAR(50) NULL,   -- رقم مرجعي
    RecVoucNotes NVARCHAR(MAX) NULL,
    fkDocID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    fkBoxID INT NULL FOREIGN KEY REFERENCES dbo.tblAccountBox(BoxID),
    fkTrsID INT NULL FOREIGN KEY REFERENCES dbo.tblTreasury(TrsID),
    fkbnfID          INT NOT NULL FOREIGN KEY (fkbnfID) REFERENCES dbo.tblBankFile(bnfID),              
    fkPatID      INT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkComID      INT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    fkSupID       INT NULL FOREIGN KEY REFERENCES dbo.tblSupplier(SupID),
    fkCusID INT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkCollectorID    INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(EmpID),
    fkCashierID      INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(EmpID),
    fkCurrID INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    RecVoucCash DECIMAL(18,2) NULL,             -- قيمة نقدية
    RecVoucCheckNo NVARCHAR(50) NULL,           -- رقم شيك
    RecVoucPayee NVARCHAR(200) NULL,            -- المستفيد
    RecVoucApproved INT NULL,                   -- حالة الموافقة
    RecVoucDis BIT NOT NULL DEFAULT(0),
    RecVoucUsrIns INT NULL,
    RecVoucTimIns DATETIME NULL DEFAULT(GETDATE()),
    RecVoucUsrUpd INT NULL,
    RecVoucTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucher_DocID ON dbo.tblReceiptVoucher (fkDocID);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucher_BankID ON dbo.tblReceiptVoucher (fkbnfID);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucher_BoxID ON dbo.tblReceiptVoucher (fkBoxID);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucher_TreasuryID ON dbo.tblReceiptVoucher (fkTrsID);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucher_ReceiptDate ON dbo.tblReceiptVoucher (RecVoucDate);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucher_ReferenceNumber ON dbo.tblReceiptVoucher (RecVoucReferenceNumber);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucher_CustomerID ON dbo.tblReceiptVoucher (fkCusID);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucher_PatientID ON dbo.tblReceiptVoucher (fkPatID);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucher_CompanyID ON dbo.tblReceiptVoucher (fkComID);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucher_VendorID ON dbo.tblReceiptVoucher (fkSupID);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucher_CurrID ON dbo.tblReceiptVoucher (fkCurrID);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucher_Approved ON dbo.tblReceiptVoucher (RecVoucApproved);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucher_CollecterID ON dbo.tblReceiptVoucher (fkCollectorID);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucher_CashierID ON dbo.tblReceiptVoucher (fkCashierID);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucher_Date_Approved ON dbo.tblReceiptVoucher (RecVoucDate, RecVoucApproved);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucher_Customer_Date ON dbo.tblReceiptVoucher (fkCusID, RecVoucDate);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucher_Patient_Date  ON dbo.tblReceiptVoucher (fkPatID, RecVoucDate);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucher_Company_Date  ON dbo.tblReceiptVoucher (fkComID, RecVoucDate);
-- ================================================================================================
-- 📄 TABLE: tblReceiptVoucherDetails, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblReceiptVoucherDetails(
    RecVoucDetID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (RecVoucDetID ASC),
    fkRecVoucID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblReceiptVoucher(RecVoucID),
    fkAcctID INT NOT NULL  FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    RecVoucDetDebit DECIMAL(18,2) NULL,            -- مدين
    RecVoucDetCredit DECIMAL(18,2) NULL,           -- دائن
    RecVoucDetNotes NVARCHAR(500) NULL,
    fkCurrID INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    RecVoucDetAmountForeign DECIMAL(18,2) NULL,
    RecVoucDetDis BIT NOT NULL DEFAULT(0),
    RecVoucDetUsrIns INT NULL,
    RecVoucDetTimIns DATETIME NULL DEFAULT(GETDATE()),
    RecVoucDetUsrUpd INT NULL,
    RecVoucDetTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucherDetails_ReceiptVoucherID ON dbo.tblReceiptVoucherDetails (fkRecVoucID);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucherDetails_AccountfkAcctID ON dbo.tblReceiptVoucherDetails (fkAcctID);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucherDetails_CurrID ON dbo.tblReceiptVoucherDetails (fkCurrID);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucherDetails_Receipt_Account ON dbo.tblReceiptVoucherDetails (fkRecVoucID, fkAcctID);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucherDetails_Account_Currency ON dbo.tblReceiptVoucherDetails (fkAcctID, fkCurrID);
CREATE NONCLUSTERED INDEX IX_tblReceiptVoucherDetails_Dis ON dbo.tblReceiptVoucherDetails (RecVoucDetDis);
-- ================================================================================================
-- 📄 TABLE: tblPaymentVoucher, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPaymentVoucher(
    PayVID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (PayVID ASC),
    fkExTID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblExchangeType(ExTID),
    fkDocID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    fkBoxID INT NULL FOREIGN KEY REFERENCES dbo.tblAccountBox(BoxID),
    fkTrsID INT NULL FOREIGN KEY REFERENCES dbo.tblTreasury(TrsID),
    fkbnfID INT NOT NULL FOREIGN KEY (fkbnfID) REFERENCES dbo.tblBankFile(bnfID),              
    fkSupID INT NULL FOREIGN KEY REFERENCES dbo.tblSupplier(SupID),
    fkempID INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(EmpID),
    fkCurrID INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    fkitmID INT NULL FOREIGN KEY REFERENCES dbo.tblItems(itmID),
    fkCashierID INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(EmpID),
    PayVDate DATETIME NOT NULL,       -- تاريخ الصرف
    PayVAmount DECIMAL(18,2) NOT NULL,       -- قيمة السند
    PayVReferenceNumber NVARCHAR(50) NULL,   -- رقم مرجعي
    PayVNotes NVARCHAR(MAX) NULL,
    PayVCash DECIMAL(18,2) NULL,             -- قيمة نقدية
    PayVCheckNo NVARCHAR(50) NULL,           -- رقم شيك
    PayVPayee NVARCHAR(200) NULL,            -- المستفيد
    PayVApproved INT NULL,                   -- حالة الموافقة
    PayVDis BIT NOT NULL DEFAULT(0),
    PayVUsrIns INT NULL,
    PayVTimIns DATETIME NULL DEFAULT(GETDATE()),
    PayVUsrUpd INT NULL,
    PayVTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblPaymentVoucher_ExchangeTypeID ON dbo.tblPaymentVoucher(fkExTID);
-- ================================================================================================
-- 📄 TABLE: tblPaymentVoucherDetails, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPaymentVoucherDetails(
    PayDetID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (PayDetID ASC),
    fkPayVID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPaymentVoucher(PayVID),
    fkAcctID INT NOT NULL  FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    PayDetDebit DECIMAL(18,2) NULL,            -- مدين
    PayDetCredit DECIMAL(18,2) NULL,           -- دائن
    fkccnID INT NULL FOREIGN KEY REFERENCES dbo.tblCostCenter(ccnID),
    PayDetNotes NVARCHAR(500) NULL,
    fkCurrID INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    PayDetAmountForeign DECIMAL(18,2) NULL,
    PayDetDis BIT NOT NULL DEFAULT(0),
    PayDetUsrIns INT NULL,
    PayDetTimIns DATETIME NULL DEFAULT(GETDATE()),
    PayDetUsrUpd INT NULL,
    PayDetTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblPaymentVoucherDetails_PaymentVoucherID ON dbo.tblPaymentVoucherDetails (fkPayVID);
CREATE NONCLUSTERED INDEX IX_tblPaymentVoucherDetails_AccountfkAcctID ON dbo.tblPaymentVoucherDetails (fkAcctID);
CREATE NONCLUSTERED INDEX IX_tblPaymentVoucherDetails_CenterID ON dbo.tblPaymentVoucherDetails (fkccnID);
CREATE NONCLUSTERED INDEX IX_tblPaymentVoucherDetails_CurrID ON dbo.tblPaymentVoucherDetails (fkCurrID);
CREATE NONCLUSTERED INDEX IX_tblPaymentVoucherDetails_Voucher_Account ON dbo.tblPaymentVoucherDetails (fkPayVID, fkAcctID);
CREATE NONCLUSTERED INDEX IX_tblPaymentVoucherDetails_Account_Center ON dbo.tblPaymentVoucherDetails (fkAcctID, fkccnID);
CREATE NONCLUSTERED INDEX IX_tblPaymentVoucherDetails_Dis ON dbo.tblPaymentVoucherDetails (PayDetDis);
-- ================================================================================================
-- 📄 TABLE: tblExpensesType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblExpensesType(
    ExpTID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ExpTID ASC),
    ExpTNameAr NVARCHAR(50) NULL,
    ExpTNameEn NVARCHAR(50) NULL,
    ExpTCodeAr NVARCHAR(50) NULL,
    ExpTCodeEn NVARCHAR(50) NULL,
    ExpTDis BIT NOT NULL DEFAULT(0),
    ExpTUsrIns INT NULL,
    ExpTTimIns DATETIME NULL DEFAULT(GETDATE()),
    ExpTUsrUpd INT NULL,
    ExpTTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblExpensesType_NameAr ON dbo.tblExpensesType (ExpTNameAr);
CREATE NONCLUSTERED INDEX IX_tblExpensesType_NameEn ON dbo.tblExpensesType (ExpTNameEn);
CREATE NONCLUSTERED INDEX IX_tblExpensesType_CodeAr ON dbo.tblExpensesType (ExpTCodeAr);
CREATE NONCLUSTERED INDEX IX_tblExpensesType_CodeEn ON dbo.tblExpensesType (ExpTCodeEn);
CREATE NONCLUSTERED INDEX IX_tblExpensesType_Dis ON dbo.tblExpensesType (ExpTDis);
-- ================================================================================================
-- 📄 TABLE: tblExpenses, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblExpenses(
    ExpID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ExpID ASC),
    fkExpTID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblExpensesType(ExpTID),
    ExpNameAr NVARCHAR(200) NOT NULL,
    ExpNameEn NVARCHAR(200) NULL,
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    fkccnID INT NULL FOREIGN KEY REFERENCES dbo.tblCostCenter(ccnID),
    ExpAmount DECIMAL(18,2) NULL,
    ExpDate DATETIME NULL,
    ExpNotes NVARCHAR(200) NULL,
    ExpDis BIT NOT NULL DEFAULT(0),
    ExpUsrIns INT NULL,
    ExpTimIns DATETIME NULL DEFAULT(GETDATE()),
    ExpUsrUpd INT NULL,
    ExpTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblExpenses_ExpensesTypeID ON dbo.tblExpenses (fkExpTID);
CREATE NONCLUSTERED INDEX IX_tblExpenses_AccountfkAcctID ON dbo.tblExpenses (fkAcctID);
CREATE NONCLUSTERED INDEX IX_tblExpenses_CostcenterfkAcctID ON dbo.tblExpenses (fkccnID);
CREATE NONCLUSTERED INDEX IX_tblExpenses_ExpenseDate ON dbo.tblExpenses (ExpDate);
CREATE NONCLUSTERED INDEX IX_tblExpenses_NameAr ON dbo.tblExpenses (ExpNameAr);
CREATE NONCLUSTERED INDEX IX_tblExpenses_NameEn ON dbo.tblExpenses (ExpNameEn);
CREATE NONCLUSTERED INDEX IX_tblExpenses_Type_Date ON dbo.tblExpenses (fkExpTID, ExpDate);
CREATE NONCLUSTERED INDEX IX_tblExpenses_Account_Date ON dbo.tblExpenses (fkAcctID, ExpDate);
CREATE NONCLUSTERED INDEX IX_tblExpenses_Costcenter_Date ON dbo.tblExpenses (fkAcctID, ExpDate);
-- ================================================================================================
-- 📄 TABLE: tblFixedAsset, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblFixedAsset(
    AssetID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (AssetID ASC),
    AssetNameAr NVARCHAR(200) NOT NULL,
    AssetNameEn NVARCHAR(200) NULL,
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    AssetPurchaseDate DATETIME NULL,
    AssetPurchaseValue DECIMAL(18,2) NULL,
    AssetDepreciationRate DECIMAL(5,2) NULL, -- نسبة الإهلاك
    AssetCurrentValue DECIMAL(18,2) NULL,
    AssetNotes NVARCHAR(200) NULL,
    AssetDis BIT NOT NULL DEFAULT(0),
    AssetUsrIns INT NULL,
    AssetTimIns DATETIME NULL DEFAULT(GETDATE()),
    AssetUsrUpd INT NULL,
    AssetTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblFixedAsset_AccountfkAcctID ON dbo.tblFixedAsset (fkAcctID);
CREATE NONCLUSTERED INDEX IX_tblFixedAsset_PurchaseDate ON dbo.tblFixedAsset (AssetPurchaseDate);
CREATE NONCLUSTERED INDEX IX_tblFixedAsset_NameAr ON dbo.tblFixedAsset (AssetNameAr);
CREATE NONCLUSTERED INDEX IX_tblFixedAsset_NameEn ON dbo.tblFixedAsset (AssetNameEn);
CREATE NONCLUSTERED INDEX IX_tblFixedAsset_Account_PurchaseDate ON dbo.tblFixedAsset (fkAcctID, AssetPurchaseDate);
CREATE NONCLUSTERED INDEX IX_tblFixedAsset_Dis ON dbo.tblFixedAsset (AssetDis);
-- ================================================================================================
-- 📄 TABLE: tblDepreciation, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDepreciation(
    DeprID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (DeprID ASC),
    fkAssetID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblFixedAsset(AssetID),      
    DeprDate DATETIME NOT NULL,
    DeprValue DECIMAL(18,2) NOT NULL,
    DeprNotes NVARCHAR(200) NULL,
    DeprDis BIT NOT NULL DEFAULT(0),
    DeprUsrIns INT NULL,
    DeprTimIns DATETIME NULL DEFAULT(GETDATE()),
    DeprUsrUpd INT NULL,
    DeprTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblDepreciation_AssetID ON dbo.tblDepreciation (fkAssetID);
CREATE NONCLUSTERED INDEX IX_tblDepreciation_DepreciationDate ON dbo.tblDepreciation (DeprDate);
CREATE NONCLUSTERED INDEX IX_tblDepreciation_Asset_Date ON dbo.tblDepreciation (fkAssetID, DeprDate);
CREATE NONCLUSTERED INDEX IX_tblDepreciation_Dis ON dbo.tblDepreciation (DeprDis);
-- ================================================================================================
-- 📂 CUSTOMERS MODULE
-- Author:		<Eng.Moamen Khedr>
-- Create date: <18/10/2026>
-- Description:	AYSERDB is the central database for the Ayser INTegrated Business Management System, 
-- designed to support an INTegrated ERP + HIS + CRM platform.
-- The database provides the core data architecture for managing:
-- Customers, Suppliers and CRM
-- Patients, Visits, Clinical and Medical Information
-- Description:	AYSERDB is INTended to be the master/core database architecture of the Ayser platform. 
-- The database structure will be developed in a modular manner, maINTaining clear relationships between master data, 
-- transactional data, accounting data, healthcare data, and system/security data.
-- The initial database design will prioritize data INTegrity, scalability, maINTainability, security, auditability, 
-- and modular expansion, while preserving the logical clarity of the existing SQL Server architecture during the transition
-- and redesign toward Oracle Database.
-- Database Name: AYSERDB
-- System: Ayser
-- Architecture: ERP + HIS + CRM
-- Database Role: Core / Master Database
-- ================================================================================================
-- 📄 TABLE: tblCustomerContacts, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCustomerContacts(
    CusConID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (CusConID ASC),
    fkCusID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    CusConName NVARCHAR(100) NOT NULL,
    CusConMobile NVARCHAR(20) NULL,
    CusConTel NVARCHAR(20) NULL,
    CusConJob NVARCHAR(100) NULL,
    CusConNotes NVARCHAR(500) NULL,
    CusConDis BIT NOT NULL DEFAULT(0),
    CusConUsrIns INT NULL,
    CusConTimIns DATETIME NULL DEFAULT(GETDATE()),
    CusConUsrUpd INT NULL,
    CusConTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblCustomerContacts_CustomerID ON dbo.tblCustomerContacts(fkCusID);
-- ================================================================================================
-- 📄 TABLE: tblCustomerCategory, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCustomerCategory(
    CusCatID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (CusCatID ASC),
    CusCatName NVARCHAR(100) NOT NULL,
    CusCatDescription NVARCHAR(255) NULL,
    fkCusID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    CusCatIsActive BIT NOT NULL DEFAULT 1,
    CusCatDis BIT NOT NULL DEFAULT(0),
    CusCatUsrIns INT NULL,
    CusCatTimIns DATETIME NULL DEFAULT(GETDATE()),
    CusCatUsrUpd INT NULL,
    CusCatTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX IX_tblCustomerCategory_Name ON dbo.tblCustomerCategory(CusCatName);
-- ================================================================================================
-- 📄 TABLE: tblCustomerCategoryMap, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCustomerCategoryMap(
    MapID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (MapID ASC),
    fkCusID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkCusCatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCustomerCategory(CusCatID),
    MapDis BIT NOT NULL DEFAULT(0),
    MapUsrIns INT NULL,
    MapTimIns DATETIME NULL DEFAULT(GETDATE()),
    MapUsrUpd INT NULL,
    MapTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblCustomerCategoryMap_CustomerID ON dbo.tblCustomerCategoryMap(fkCusID);
-- ================================================================================================
-- 📄 TABLE: tblCustomerAccounts, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCustomerAccounts(
    CusAccID INT IDENTITY(1,1) PRIMARY KEY  CLUSTERED (CusAccID ASC),
    fkCusID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    CusAccOpeningBalance DECIMAL(18,2) NOT NULL DEFAULT 0,
    CusAccCurrentBalance DECIMAL(18,2) NOT NULL DEFAULT 0,
    CusAccCreditLimit DECIMAL(18,2) NULL,
    CusAccNotes NVARCHAR(255) NULL,
    CusAccDis BIT NOT NULL DEFAULT(0),
    CusAccUsrIns INT NULL,
    CusAccTimIns DATETIME NULL DEFAULT(GETDATE()),
    CusAccUsrUpd INT NULL,
    CusAccTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblCustomerAccounts_CustomerID ON dbo.tblCustomerAccounts(fkCusID);
-- ================================================================================================
-- 📄 TABLE: tblMedicalAccount, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblMedicalAccount(
    MedAccID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (MedAccID ASC),
    fkBoxID       INT NULL FOREIGN KEY REFERENCES dbo.tblAccountBox(BoxID),             
    fkbnfID INT NULL FOREIGN KEY REFERENCES dbo.tblBankFile(bnfID),
    fkTrsID       INT NULL FOREIGN KEY REFERENCES dbo.tblTreasury(TrsID),                  
    fkDOCTID      INT NULL FOREIGN KEY REFERENCES dbo.tblDOCType(DOCTID),
    fkDocID       INT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID), 
    fkTaxAccID INT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    MedAccDis BIT NOT NULL DEFAULT(0),
    MedAccUsrIns INT NULL,
    MedAccTimIns DATETIME NULL DEFAULT(GETDATE()),
    MedAccUsrUpd INT NULL,
    MedAccTimUpd DATETIME NULL DEFAULT(GETDATE()),
    fkDocIDCredit INT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    fkDOCTIDCredit INT NULL FOREIGN KEY REFERENCES dbo.tblDOCType(DOCTID),
    fkNetAccID INT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    NetIndexType INT NULL,
    fkAllowedDisAccID INT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID)
);
CREATE NONCLUSTERED INDEX IX_tblMedicalAccount_fkBoxID ON dbo.tblMedicalAccount(fkBoxID); 
CREATE NONCLUSTERED INDEX IX_tblMedicalAccount_fkbnfID ON dbo.tblMedicalAccount(fkbnfID); 
CREATE NONCLUSTERED INDEX IX_tblMedicalAccount_fkTrsID ON dbo.tblMedicalAccount(fkTrsID); 
CREATE NONCLUSTERED INDEX IX_tblMedicalAccount_fkDocID ON dbo.tblMedicalAccount(fkDocID); 
CREATE NONCLUSTERED INDEX IX_tblMedicalAccount_fkDOCTID ON dbo.tblMedicalAccount(fkDOCTID); 
CREATE NONCLUSTERED INDEX IX_tblMedicalAccount_fkTaxAccID ON dbo.tblMedicalAccount(fkTaxAccID); 
CREATE NONCLUSTERED INDEX IX_tblMedicalAccount_fkDocIDCredit ON dbo.tblMedicalAccount(fkDocIDCredit); 
CREATE NONCLUSTERED INDEX IX_tblMedicalAccount_fkDOCTIDCredit ON dbo.tblMedicalAccount(fkDOCTIDCredit); 
CREATE NONCLUSTERED INDEX IX_tblMedicalAccount_fkNetAccID ON dbo.tblMedicalAccount(fkNetAccID); 
CREATE NONCLUSTERED INDEX IX_tblMedicalAccount_NetIndexType ON dbo.tblMedicalAccount(NetIndexType); 
CREATE NONCLUSTERED INDEX IX_tblMedicalAccount_fkAllowedDisAccID ON dbo.tblMedicalAccount(fkAllowedDisAccID); 
CREATE NONCLUSTERED INDEX IX_tblMedicalAccount_MedAccDis ON dbo.tblMedicalAccount(MedAccDis);
-- ================================================================================================
-- 📂 INVENTORY MODULE
-- Author:		<Eng.Moamen Khedr>
-- Create date: <18/10/2026>
-- Description:	-- AYSERDB is the central database for the Ayser INTegrated Business Management System, designed to support an INTegrated ERP + HIS + CRM platform.
-- The database provides the core data architecture for managing:
-- Products, Items, Warehouses and Stock Transactions
-- Description:	AYSERDB is INTended to be the master/core database architecture of the Ayser platform. 
-- The database structure will be developed in a modular manner, maINTaining clear relationships between master data, 
-- transactional data, accounting data, healthcare data, and system/security data.
-- The initial database design will prioritize data INTegrity, scalability, maINTainability, security, auditability, 
-- and modular expansion, while preserving the logical clarity of the existing SQL Server architecture during the transition
-- and redesign toward Oracle Database.
-- Database Name: AYSERDB
-- System: Ayser
-- Architecture: ERP + HIS + CRM
-- Database Role: Core / Master Database
-- ================================================================================================
-- 📄 TABLE: tblWarehouse, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblWarehouse(
    WarhID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (WarhID ASC),
    WarhCode NVARCHAR(50) NOT NULL UNIQUE,
    WarhNameAr NVARCHAR(200) NOT NULL,
    WarhNameEn NVARCHAR(200) NULL,
    fkStrID INT NOT NULL  FOREIGN KEY REFERENCES dbo.tblStores(StrID),
    WarhType TINYINT NOT NULL DEFAULT(1),
    WarhIsMain BIT NOT NULL DEFAULT(0),
    WarhIsActive BIT NOT NULL DEFAULT(1),
    WarhDis BIT NOT NULL DEFAULT(0),
    WarhUsrIns INT NULL,
    WarhTimIns DATETIME NULL DEFAULT(GETDATE()),
    WarhUsrUpd INT NULL,
    WarhTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblWarehouse_StoreID ON dbo.tblWarehouse (fkStrID);
CREATE NONCLUSTERED INDEX IX_tblWarehouse_NameAr ON dbo.tblWarehouse (WarhNameAr);
CREATE NONCLUSTERED INDEX IX_tblWarehouse_NameEn ON dbo.tblWarehouse (WarhNameEn);
CREATE NONCLUSTERED INDEX IX_tblWarehouse_Type ON dbo.tblWarehouse (WarhType);
CREATE NONCLUSTERED INDEX IX_tblWarehouse_IsMain ON dbo.tblWarehouse (WarhIsMain);
CREATE NONCLUSTERED INDEX IX_tblWarehouse_IsActive ON dbo.tblWarehouse (WarhIsActive);
CREATE NONCLUSTERED INDEX IX_tblWarehouse_Store_Active ON dbo.tblWarehouse (fkStrID, WarhIsActive);
-- ================================================================================================
-- 📄 TABLE: tblWarehouseLocation, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblWarehouseLocation(
    WarLocID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (WarLocID ASC),
    fkWarhID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblWarehouse(WarhID),
    WarLocCode NVARCHAR(50) NOT NULL UNIQUE,
    WarLocNameAr NVARCHAR(200) NOT NULL,
    WarLocNameEn NVARCHAR(200) NULL,
    WarLocType TINYINT NOT NULL DEFAULT(1),
    WarLocIsActive BIT NOT NULL DEFAULT(1),
    WarLocDis BIT NOT NULL DEFAULT(0),
    WarLocUsrIns INT NULL,
    WarLocTimIns DATETIME NULL DEFAULT(GETDATE()),
    WarLocUsrUpd INT NULL,
    WarLocTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblWarehouseLocation_WarehouseID ON dbo.tblWarehouseLocation (fkWarhID);
CREATE NONCLUSTERED INDEX IX_tblWarehouseLocation_NameAr ON dbo.tblWarehouseLocation (WarLocNameAr);
CREATE NONCLUSTERED INDEX IX_tblWarehouseLocation_NameEn ON dbo.tblWarehouseLocation (WarLocNameEn);
CREATE NONCLUSTERED INDEX IX_tblWarehouseLocation_Type ON dbo.tblWarehouseLocation (WarLocType);
CREATE NONCLUSTERED INDEX IX_tblWarehouseLocation_IsActive ON dbo.tblWarehouseLocation (WarLocIsActive);
CREATE NONCLUSTERED INDEX IX_tblWarehouseLocation_Warehouse_Active ON dbo.tblWarehouseLocation (fkWarhID, WarLocIsActive);
-- ================================================================================================
-- 📄 TABLE: tblItemStock, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblItemStock(
    ItmStckID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (ItmStckID ASC),
    fkItmID INT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkWarhID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblWarehouse(WarhID),
    fkItmUID INT NULL FOREIGN KEY REFERENCES tblItemUnits(ItmUID),
    ItmStckQuantity FLOAT NOT NULL DEFAULT 0,
    ItmStckOpeningBalance FLOAT NULL,
    ItmStckLastUpdate DATETIME NULL,
    ItmStckDis BIT NOT NULL DEFAULT(0),
    ItmStckUsrIns INT NULL,
    ItmStckTimIns DATETIME NULL DEFAULT(GETDATE()),
    ItmStckUsrUpd INT NULL,
    ItmStckTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblItemStock_ItemID ON dbo.tblItemStock(fkItmID);
CREATE INDEX IX_tblItemStock_StockID ON dbo.tblItemStock(fkWarhID);
CREATE INDEX IX_tblItemStock_UnitID ON dbo.tblItemStock(fkItmUID);
-- ================================================================================================
-- 📄 TABLE: tblStockCount, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblStockCount(
    stcID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (stcID ASC),
    stcNo NVARCHAR(50) NOT NULL UNIQUE,
    stcDate DATETIME NOT NULL DEFAULT(GETDATE()),
    fkstrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),
    stcStatus TINYINT NOT NULL DEFAULT(0),
    stcNotes NVARCHAR(1000) NULL,
    stcDis BIT NOT NULL DEFAULT(0),
    stcUsrIns INT NULL,
    stcTimIns DATETIME NULL DEFAULT(GETDATE()),
    stcUsrUpd INT NULL,
    stcTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblStockCount_StoreID ON dbo.tblStockCount (fkstrID);
CREATE NONCLUSTERED INDEX IX_tblStockCount_Date ON dbo.tblStockCount (stcDate);
CREATE NONCLUSTERED INDEX IX_tblStockCount_Status ON dbo.tblStockCount (stcStatus);
CREATE NONCLUSTERED INDEX IX_tblStockCount_Store_Date ON dbo.tblStockCount (fkstrID, stcDate);
CREATE NONCLUSTERED INDEX IX_tblStockCount_Status_Date ON dbo.tblStockCount (stcStatus, stcDate);
-- ================================================================================================
-- 📄 TABLE: tblStockCountDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblStockCountDetail(
    stcdID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (stcdID ASC),
    fkstcID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStockCount(stcID),
    fkItmID INT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkitmvrID INT NULL FOREIGN KEY REFERENCES dbo.tblItemVariant(itmvrID),
    fkbatID INT NULL FOREIGN KEY REFERENCES dbo.tblItemBatch(batID),
    stcdBookQty DECIMAL(18,6) NOT NULL DEFAULT(0),
    stcdCountQty DECIMAL(18,6) NOT NULL DEFAULT(0),
    stcdDifference AS (stcdCountQty - stcdBookQty),
    stcdNotes NVARCHAR(500) NULL,
    stcdDis BIT NOT NULL DEFAULT(0),
    stcdUsrIns INT NULL,
    stcdTimIns DATETIME NULL DEFAULT(GETDATE()),
    stcdUsrUpd INT NULL,
    stcdTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblStockCountDetail_CountID ON dbo.tblStockCountDetail (fkstcID);
CREATE NONCLUSTERED INDEX IX_tblStockCountDetail_ItemID ON dbo.tblStockCountDetail (fkItmID);
CREATE NONCLUSTERED INDEX IX_tblStockCountDetail_VariantID ON dbo.tblStockCountDetail (fkitmvrID);
CREATE NONCLUSTERED INDEX IX_tblStockCountDetail_BatchID ON dbo.tblStockCountDetail (fkbatID);
CREATE NONCLUSTERED INDEX IX_tblStockCountDetail_Count_Item ON dbo.tblStockCountDetail (fkstcID, fkItmID);
-- ================================================================================================
-- 📄 TABLE: tblStockTransaction, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblStockTransaction(
    stxID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (stxID ASC),
    stxNo NVARCHAR(50) NOT NULL UNIQUE,
    stxDate DATETIME NOT NULL DEFAULT(GETDATE()),
    stxType TINYINT NOT NULL CHECK (stxType BETWEEN 1 AND 12),
    fkstrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),
    fkFromstrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),
    fkTostrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),
    fkDOCTID  INT NULL FOREIGN KEY REFERENCES dbo.tblDOCType(DOCTID),
    fkDocID   INT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    stxStatus TINYINT NOT NULL DEFAULT(0),
    stxNotes NVARCHAR(1000) NULL,
    stxDis BIT NOT NULL DEFAULT(0),
    stxUsrIns INT NULL,
    stxTimIns DATETIME NULL DEFAULT(GETDATE()),
    stxUsrUpd INT NULL,
    stxTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblStockTransaction_Date ON dbo.tblStockTransaction (stxDate);
CREATE NONCLUSTERED INDEX IX_tblStockTransaction_Type ON dbo.tblStockTransaction (stxType);
CREATE NONCLUSTERED INDEX IX_tblStockTransaction_StoreID ON dbo.tblStockTransaction (fkstrID);
CREATE NONCLUSTERED INDEX IX_tblStockTransaction_FromStoreID ON dbo.tblStockTransaction (fkFromstrID);
CREATE NONCLUSTERED INDEX IX_tblStockTransaction_ToStoreID ON dbo.tblStockTransaction (fkTostrID);
CREATE NONCLUSTERED INDEX IX_tblStockTransaction_DocType ON dbo.tblStockTransaction (fkDOCTID);
CREATE NONCLUSTERED INDEX IX_tblStockTransaction_DocID ON dbo.tblStockTransaction (fkDocID);
CREATE NONCLUSTERED INDEX IX_tblStockTransaction_Status ON dbo.tblStockTransaction (stxStatus);
CREATE NONCLUSTERED INDEX IX_tblStockTransaction_Store_Date ON dbo.tblStockTransaction (fkstrID, stxDate);
CREATE NONCLUSTERED INDEX IX_tblStockTransaction_Type_Date ON dbo.tblStockTransaction (stxType, stxDate);
CREATE NONCLUSTERED INDEX IX_tblStockTransaction_Status_Date ON dbo.tblStockTransaction (stxStatus, stxDate);
-- ================================================================================================
-- 📄 TABLE: tblStockTransactionDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblStockTransactionDetail(
    stxdID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (stxdID ASC),
    fkstxID BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblStockTransaction(stxID),
    fkItmID INT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkitmvrID INT NULL FOREIGN KEY REFERENCES dbo.tblItemVariant(itmvrID),
    fkbatID INT NULL FOREIGN KEY REFERENCES dbo.tblItemBatch(batID),
    fkserID BIGINT NULL FOREIGN KEY REFERENCES dbo.tblItemSerial(serID),
    fkitmUID INT NULL FOREIGN KEY REFERENCES dbo.tblItemUnits(ItmUID),
    stxdQuantity DECIMAL(18,6) NOT NULL CHECK (stxdQuantity <> 0),
    stxdUnitCost DECIMAL(18,6) NULL,
    fkFromWarhID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblWarehouse(WarhID),
    fkToWarhID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblWarehouse(WarhID),
    stxdNotes NVARCHAR(500) NULL,
    stxdDis BIT NOT NULL DEFAULT(0),
    stxdUsrIns INT NULL,
    stxdTimIns DATETIME NULL DEFAULT(GETDATE()),
    stxdUsrUpd INT NULL,
    stxdTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblStockTransactionDetail_TransactionID ON dbo.tblStockTransactionDetail (fkstxID);
CREATE NONCLUSTERED INDEX IX_tblStockTransactionDetail_ItemID ON dbo.tblStockTransactionDetail (fkItmID);
CREATE NONCLUSTERED INDEX IX_tblStockTransactionDetail_VariantID ON dbo.tblStockTransactionDetail (fkitmvrID);
CREATE NONCLUSTERED INDEX IX_tblStockTransactionDetail_BatchID ON dbo.tblStockTransactionDetail (fkbatID);
CREATE NONCLUSTERED INDEX IX_tblStockTransactionDetail_SerialID ON dbo.tblStockTransactionDetail (fkserID);
CREATE NONCLUSTERED INDEX IX_tblStockTransactionDetail_UnitID ON dbo.tblStockTransactionDetail (fkitmUID);
CREATE NONCLUSTERED INDEX IX_tblStockTransactionDetail_FromStockID ON dbo.tblStockTransactionDetail (fkFromWarhID);
CREATE NONCLUSTERED INDEX IX_tblStockTransactionDetail_ToStockID ON dbo.tblStockTransactionDetail (fkToWarhID);
CREATE NONCLUSTERED INDEX IX_tblStockTransactionDetail_Transaction_Item ON dbo.tblStockTransactionDetail (fkstxID, fkItmID);
-- ================================================================================================
-- 📄 TABLE: tblInventoryBalanceing, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblInventoryBalanceing(
    invBlcID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (invBlcID asc),
    invBlcName NVARCHAR(150) NULL,
    invBlcDate DATETIME NOT NULL,
    fkstrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),
    fkempID INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(EmpID),
    invBlcTotalShortageQty FLOAT NOT NULL,
    invBlcTotalSurplusQty FLOAT NOT NULL,
    invBlcTotalShortageValue FLOAT NOT NULL,
    invBlcTotalSurplusValue FLOAT NOT NULL,
    invBlcNetProfitOrLoses FLOAT NOT NULL,
    invBlcNotes NVARCHAR(MAX) NULL,
    invBlcIsPosted BIT NOT NULL,
    invBlcTotalShortageValueSale FLOAT NOT NULL,
    invBlcTotalSurplusValueSale FLOAT NOT NULL,
    invBlcNetProfitOrLosesSale FLOAT NOT NULL,
    invBlcDis BIT NOT NULL DEFAULT(0),
    invBlcUsrIns INT NULL,
    invBlcTimIns DATETIME NULL DEFAULT(GETDATE()),
    invBlcUsrUpd INT NULL,
    invBlcTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_InventoryBalanceing_Date ON dbo.tblInventoryBalanceing (invBlcDate);
CREATE NONCLUSTERED INDEX IX_InventoryBalanceing_BranchID ON dbo.tblInventoryBalanceing (fkstrID);
CREATE NONCLUSTERED INDEX IX_InventoryBalanceing_IsPosted ON dbo.tblInventoryBalanceing (invBlcIsPosted);
CREATE NONCLUSTERED INDEX IX_InventoryBalanceing_Branch_Date ON dbo.tblInventoryBalanceing (fkstrID, invBlcDate);
CREATE NONCLUSTERED INDEX IX_InventoryBalanceing_Posted_Date ON dbo.tblInventoryBalanceing (invBlcIsPosted, invBlcDate);
-- ================================================================================================
-- 📄 TABLE: tblInventoryBalancingDetails, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblInventoryBalancingDetails(
    ibdetID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ibdetID ASC),
    fkinvBlcID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInventoryBalanceing(invBlcID),
    fkItmID INT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkitmUID INT NULL FOREIGN KEY REFERENCES tblItemUnits(itmUID),
    ibdetQty FLOAT NOT NULL,
    ibdetRealQty FLOAT NOT NULL,
    ibdetShotage FLOAT NOT NULL,
    ibdetSurplus FLOAT NOT NULL,
    ibdetPrice FLOAT NOT NULL,
    ibdetTotalCost FLOAT NOT NULL,
    ibdetCost FLOAT NOT NULL,
    ibdetTotalPrice FLOAT NOT NULL,
    ibdetTotalNet AS (ibdetTotalPrice - ibdetTotalCost) PERSISTED NOT NULL,
    ibdetDis BIT NOT NULL DEFAULT(0),
    ibdetUsrIns INT NULL,
    ibdetTimIns DATETIME NULL DEFAULT(GETDATE()),
    ibdetUsrUpd INT NULL,
    ibdetTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_InventoryBalancingDetails_MainID ON dbo.tblInventoryBalancingDetails (fkinvBlcID);
CREATE NONCLUSTERED INDEX IX_InventoryBalancingDetails_ProductID ON dbo.tblInventoryBalancingDetails (fkItmID);
CREATE NONCLUSTERED INDEX IX_InventoryBalancingDetails_UnitID ON dbo.tblInventoryBalancingDetails (fkitmUID);
CREATE NONCLUSTERED INDEX IX_InventoryBalancingDetails_Main_Product ON dbo.tblInventoryBalancingDetails (fkinvBlcID, fkItmID);
-- ================================================================================================
-- 📄 TABLE: InventoryDoc, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblInventoryDoc(
    InvDocID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (InvDocID ASC),
    fkWarhID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblWarehouse(WarhID),
    InvDocFileName NVARCHAR(MAX) NULL,
    InvDocOperation INT NULL,
    InvDocQuantityType INT NULL,
    InvDocEntryDate DATETIME NULL,
    InvDocFieldsSeparator NVARCHAR(MAX) NULL,
    InvDocRepeater BIT NULL,
    InvDocDis BIT NOT NULL DEFAULT(0),
    InvDocUsrIns INT NULL,
    InvDocTimIns DATETIME NULL DEFAULT(GETDATE()),
    InvDocUsrUpd INT NULL,
    InvDocTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_InventoryDoc_StockID ON dbo.tblInventoryDoc (fkWarhID);
CREATE NONCLUSTERED INDEX IX_InventoryDoc_Operation ON dbo.tblInventoryDoc (InvDocOperation);
CREATE NONCLUSTERED INDEX IX_InventoryDoc_QuantityType ON dbo.tblInventoryDoc (InvDocQuantityType);
CREATE NONCLUSTERED INDEX IX_InventoryDoc_EntryDate ON dbo.tblInventoryDoc (InvDocEntryDate);
CREATE NONCLUSTERED INDEX IX_InventoryDoc_Repeater ON dbo.tblInventoryDoc (InvDocRepeater);
CREATE NONCLUSTERED INDEX IX_InventoryDoc_Stock_Date ON dbo.tblInventoryDoc (fkWarhID, InvDocEntryDate);
-- ================================================================================================
-- 📄 TABLE: tblInventoryDocDetails, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblInventoryDocDetails(
    InvDcDetID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (InvDcDetID ASC),
    fkstxID BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblStockTransaction(stxID),
    fkItmID INT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkitmUID INT NULL FOREIGN KEY REFERENCES tblItemUnits(itmUID),
    InvDcDetAmountValue FLOAT NULL,
    InvDcDetPriceValue FLOAT NULL,
    InvDcDetQuantity INT NULL,
    InvDcDetNotes NVARCHAR(50) NULL,
    InvDcDetCode NVARCHAR(50) NULL,
    InvDcDetExpiryDate DATETIME NULL,
    fkWarhID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblWarehouse(WarhID),
    InvDcDetItemType INT NULL,
    InvDcDetDis BIT NOT NULL DEFAULT(0),
    InvDcDetUsrIns INT NULL,
    InvDcDetTimIns DATETIME NULL DEFAULT(GETDATE()),
    InvDcDetUsrUpd INT NULL,
    InvDcDetTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_InventoryDocDetails_TransactionID ON dbo.tblInventoryDocDetails (fkstxID);
CREATE NONCLUSTERED INDEX IX_InventoryDocDetails_ItemID ON dbo.tblInventoryDocDetails (fkItmID);
CREATE NONCLUSTERED INDEX IX_InventoryDocDetails_MeasureUnitID ON dbo.tblInventoryDocDetails (fkitmUID);
CREATE NONCLUSTERED INDEX IX_InventoryDocDetails_Code ON dbo.tblInventoryDocDetails (InvDcDetCode);
CREATE NONCLUSTERED INDEX IX_InventoryDocDetails_ExpiryDate ON dbo.tblInventoryDocDetails (InvDcDetExpiryDate);
CREATE NONCLUSTERED INDEX IX_InventoryDocDetails_StockID ON dbo.tblInventoryDocDetails (fkWarhID);
CREATE NONCLUSTERED INDEX IX_InventoryDocDetails_ItemType ON dbo.tblInventoryDocDetails (InvDcDetItemType);
CREATE NONCLUSTERED INDEX IX_InventoryDocDetails_Transaction_Item ON dbo.tblInventoryDocDetails (fkstxID, fkItmID);
CREATE NONCLUSTERED INDEX IX_InventoryDocDetails_Stock_Item ON dbo.tblInventoryDocDetails (fkWarhID, fkItmID);
-- ================================================================================================
-- 📄 TABLE: tblBalanceBarcode, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBalanceBarcode (
    BalBarID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (BalBarID ASC),
    BalBarDigitNo INT NOT NULL CHECK (BalBarDigitNo > 0),
    BalBarFirstDigit NVARCHAR(5) NOT NULL,
    BalBarQuantityFactor FLOAT NULL,
    fkItmID INT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    BalBarDis BIT NOT NULL DEFAULT(0),
    BalBarUsrIns INT NULL,
    BalBarTimIns DATETIME NULL DEFAULT(GETDATE()),
    BalBarUsrUpd INT NULL,
    BalBarTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblBalanceBarcode_ItemID ON dbo.tblBalanceBarcode(fkItmID);
-- ================================================================================================
-- 📂 PURCHASING MODULE
-- Author:		<Eng.Moamen Khedr>
-- Create date: <18/10/2026>
-- Description:	AYSERDB is the central database for the Ayser INTegrated Business Management System, designed to support an INTegrated ERP + HIS + CRM platform.
-- The database provides the core data architecture for managing:
-- Sales, Purchasing and Inventory
-- Description:	AYSERDB is INTended to be the master/core database architecture of the Ayser platform. 
-- The database structure will be developed in a modular manner, maINTaining clear relationships between master data, 
-- transactional data, accounting data, healthcare data, and system/security data.
-- The initial database design will prioritize data INTegrity, scalability, maINTainability, security, auditability, 
-- and modular expansion, while preserving the logical clarity of the existing SQL Server architecture during the transition
-- and redesign toward Oracle Database.
-- Database Name: AYSERDB
-- System: Ayser
-- Architecture: ERP + HIS + CRM
-- Database Role: Core / Master Database
-- ================================================================================================
-- 📄 TABLE: tblSupplierImage, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
CREATE TABLE dbo.tblSupplierImage(
    ImgID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ImgID ASC),
    fkSupID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSupplier(SupID),
    ImgPath NVARCHAR(250) NOT NULL,
    ImgType NVARCHAR(100) NULL,
    ImgNotes NVARCHAR(250) NULL,
    ImgDis BIT NOT NULL DEFAULT(0),
    ImgUsrIns INT NULL,
    ImgTimIns DATETIME NULL DEFAULT(GETDATE()),
    ImgUsrUpd INT NULL,
    ImgTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblSupplierImage_SupplierID ON dbo.tblSupplierImage (fkSupID);
CREATE NONCLUSTERED INDEX IX_tblSupplierImage_Type ON dbo.tblSupplierImage (ImgType);
-- ================================================================================================
-- 📄 TABLE: tblSupplierCar, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
CREATE TABLE dbo.tblSupplierCar(
    CarID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CarID ASC),
    fkSupID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSupplier(SupID),
    CarNo NVARCHAR(50) NOT NULL,
    CarType NVARCHAR(100) NULL,
    CarNotes NVARCHAR(250) NULL,
    CarDis BIT NOT NULL DEFAULT(0),
    CarUsrIns INT NULL,
    CarTimIns DATETIME NULL DEFAULT(GETDATE()),
    CarUsrUpd INT NULL,
    CarTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblSupplierCar_SupplierID ON dbo.tblSupplierCar (fkSupID);
CREATE NONCLUSTERED INDEX IX_tblSupplierCar_CarNo ON dbo.tblSupplierCar (CarNo);
CREATE NONCLUSTERED INDEX IX_tblSupplierCar_CarType ON dbo.tblSupplierCar (CarType);
-- ================================================================================================
-- 📄 TABLE: tblPurchaseInvoice, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPurchaseInvoice
(
    PurInvID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (PurInvID ASC),
    fkDocID   INT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    fkSupID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSupplier(SupID),
    fkRepID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblRepresentative(RepID),
    PurInvType INT NOT NULL CHECK(PurInvType BETWEEN 1 AND 8),                 
    PurInvNo      NVARCHAR(50) NULL UNIQUE,
    PurInvDate    DATETIME NOT NULL,
    fkCurrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    PurInvTotalAmount    DECIMAL(18,2) NOT NULL DEFAULT(0),
    PurInvVatAmount      DECIMAL(18,2) NOT NULL DEFAULT(0),
    PurInvDiscountAmount DECIMAL(18,4) NOT NULL DEFAULT(0),
    PurInvNetAmount      AS (PurInvTotalAmount + PurInvVatAmount - PurInvDiscountAmount),
    PurInvNotes          NVARCHAR(MAX) NULL,
    PurInvNature TINYINT NOT NULL DEFAULT(1) CHECK(PurInvNature BETWEEN 1 AND 5),
    PurInvDiscountAmountTotalDebit DECIMAL(18,2) NULL,
    PurInvDiscountAmountTotalCredit DECIMAL(18,2) NULL,
    fkEntID         INT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID), 
    PurInvStatus INT NULL DEFAULT(0),
    PurInvReason NVARCHAR(500) NULL,
    fkStrID  INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkDeptID INT NULL FOREIGN KEY REFERENCES dbo.tblDepartment(dptID),
    fkPurInvID INT NULL FOREIGN KEY REFERENCES dbo.tblPurchaseInvoice(PurInvID),
    PaymentAgreementID INT NULL,
    PurInvRequiredDate DATE NULL,
    PurInvValidUntil DATE NULL,
    PurInvExpectedDate DATE NULL,
    PurInvContractStartDate DATE NULL,
    PurInvContractEndDate DATE NULL,
    PurInvDis BIT NOT NULL DEFAULT(0),
    PurInvUsrIns INT NULL,
    PurInvTimIns DATETIME NULL DEFAULT(GETDATE()),
    PurInvUsrUpd INT NULL,
    PurInvTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblPurchase_Dates CHECK(PurInvContractEndDate IS NULL OR PurInvContractStartDate IS NULL OR PurInvContractEndDate>=PurInvContractStartDate)
);
CREATE INDEX IX_tblPurchaseInvoice_InvoiceDate ON dbo.tblPurchaseInvoice(PurInvDate);
CREATE NONCLUSTERED INDEX IX_tblPurchaseInvoice_DocID ON dbo.tblPurchaseInvoice (fkDocID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseInvoice_SupplierID ON dbo.tblPurchaseInvoice (fkSupID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseInvoice_RepresentativeID ON dbo.tblPurchaseInvoice (fkRepID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseInvoice_Type ON dbo.tblPurchaseInvoice (PurInvType);
CREATE NONCLUSTERED INDEX IX_tblPurchaseInvoice_InvoiceNo ON dbo.tblPurchaseInvoice (PurInvNo);
CREATE NONCLUSTERED INDEX IX_tblPurchaseInvoice_CurrID ON dbo.tblPurchaseInvoice (fkCurrID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseInvoice_EntryID ON dbo.tblPurchaseInvoice (fkEntID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseInvoice_Status ON dbo.tblPurchaseInvoice (PurInvStatus);
CREATE NONCLUSTERED INDEX IX_tblPurchaseInvoice_Supplier_Date ON dbo.tblPurchaseInvoice (fkSupID, PurInvDate);
CREATE NONCLUSTERED INDEX IX_tblPurchaseInvoice_Date_Status ON dbo.tblPurchaseInvoice (PurInvDate, PurInvStatus);
CREATE INDEX IX_tblPurchase_Date ON dbo.tblPurchaseInvoice(PurInvDate);
CREATE INDEX IX_tblPurchase_Type ON dbo.tblPurchaseInvoice(PurInvType,PurInvStatus);
CREATE INDEX IX_tblPurchase_Nature ON dbo.tblPurchaseInvoice(PurInvNature);
CREATE INDEX IX_tblPurchase_Supplier ON dbo.tblPurchaseInvoice(fkSupID,PurInvDate);
CREATE INDEX IX_tblPurchase_Store ON dbo.tblPurchaseInvoice(fkStrID,PurInvDate);
CREATE INDEX IX_tblPurchase_Source ON dbo.tblPurchaseInvoice(fkPurInvID);
CREATE INDEX IX_tblPurchase_Agreement ON dbo.tblPurchaseInvoice(PaymentAgreementID);
-- ================================================================================================
-- 📄 TABLE: tblPurchaseInvoiceDetails, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPurchaseInvoiceDetails
(
    PurInvDetID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED(PurInvDetID),
    fkPurInvID INT NULL FOREIGN KEY REFERENCES dbo.tblPurchaseInvoice(PurInvID),
    fkItmID INT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    PurInvDetItmName          NVARCHAR(200) NULL,
    PurInvDetQuantity          DECIMAL(18,3) NOT NULL DEFAULT(1) CHECK(PurInvDetQuantity>0),
    PurInvDetReceivedQty DECIMAL(18,6) NOT NULL DEFAULT(0),
    PurInvDetInvoicedQty DECIMAL(18,6) NOT NULL DEFAULT(0),
    fkitmUID INT NULL FOREIGN KEY REFERENCES tblItemUnits(itmUID),
    fkitmvrID INT NULL FOREIGN KEY REFERENCES dbo.tblItemVariant(itmvrID),
    fkbatID INT NULL FOREIGN KEY REFERENCES dbo.tblItemBatch(batID),
    fkserID BIGINT NULL FOREIGN KEY REFERENCES dbo.tblItemSerial(serID),
    PurInvDetUnitPrice DECIMAL(18,4) NOT NULL DEFAULT(0),
    PurInvDetUnitCost DECIMAL(18,6) NULL,
    PurInvDetDiscountAmount DECIMAL(18,6) NOT NULL DEFAULT(0),
    PurInvDetTaxAmount DECIMAL(18,6) NOT NULL DEFAULT(0),
    PurInvDetLineTotal AS (PurInvDetQuantity * PurInvDetUnitPrice),
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    PurInvDetDebit DECIMAL(18,2) NULL,
    PurInvDetCredit DECIMAL(18,2) NULL,
    fkccnID INT NULL FOREIGN KEY REFERENCES dbo.tblCostCenter(ccnID),
    PurInvDetDescription NVARCHAR(500) NULL,
    PurInvDetNotes NVARCHAR(500) NULL,
    PurInvDetDis BIT NOT NULL DEFAULT(0),
    PurInvDetUsrIns INT NULL,
    PurInvDetTimIns DATETIME NULL DEFAULT(GETDATE()),
    PurInvDetUsrUpd INT NULL,
    PurInvDetTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblPurchaseInvoiceDetails_Main ON dbo.tblPurchaseInvoiceDetails(fkPurInvID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseInvoiceDetails_Item ON dbo.tblPurchaseInvoiceDetails (fkItmID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseInvoiceDetails_Unit ON dbo.tblPurchaseInvoiceDetails (fkitmUID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseInvoiceDetails_Account ON dbo.tblPurchaseInvoiceDetails (fkAcctID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseInvoiceDetails_Center ON dbo.tblPurchaseInvoiceDetails (fkccnID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseInvoiceDetails_Main_Item ON dbo.tblPurchaseInvoiceDetails (fkPurInvID, fkItmID);
CREATE INDEX IX_tblPurchaseDetail_Item ON dbo.tblPurchaseInvoiceDetails(fkItmID,fkPurInvID);
CREATE INDEX IX_tblPurchaseDetail_Variant ON dbo.tblPurchaseInvoiceDetails(fkitmvrID);
CREATE INDEX IX_tblPurchaseDetail_Batch ON dbo.tblPurchaseInvoiceDetails(fkbatID);
CREATE INDEX IX_tblPurchaseDetail_Serial ON dbo.tblPurchaseInvoiceDetails(fkserID);
-- ================================================================================================
-- 📄 TABLE: tblPurchaseRequisition, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPurchaseRequisition(
    prqID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (prqID ASC),
    prqNo NVARCHAR(50) NOT NULL UNIQUE,
    prqDate DATETIME NOT NULL DEFAULT(GETDATE()),
    fkStrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkdptID INT NULL FOREIGN KEY REFERENCES dbo.tblDepartment(dptID),
    prqStatus TINYINT NOT NULL DEFAULT(0),
    prqRequiredDate DATE NULL,
    prqNotes NVARCHAR(1000) NULL,
    prqDis BIT NOT NULL DEFAULT(0),
    prqUsrIns INT NULL,
    prqTimIns DATETIME NULL DEFAULT(GETDATE()),
    prqUsrUpd INT NULL,
    prqTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRequisition_StoreID ON dbo.tblPurchaseRequisition (fkStrID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRequisition_DepartmentID ON dbo.tblPurchaseRequisition (fkdptID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRequisition_Date ON dbo.tblPurchaseRequisition (prqDate);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRequisition_Status ON dbo.tblPurchaseRequisition (prqStatus);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRequisition_RequiredDate ON dbo.tblPurchaseRequisition (prqRequiredDate);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRequisition_Store_Date ON dbo.tblPurchaseRequisition (fkStrID, prqDate);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRequisition_Status_Date ON dbo.tblPurchaseRequisition (prqStatus, prqDate);
-- ================================================================================================
-- 📄 TABLE: tblPurchaseRequisitionDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPurchaseRequisitionDetail(
    prqdID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (prqdID asc),
    fkprqID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPurchaseRequisition(prqID),
    fkitmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(itmID),
    prqdQuantity DECIMAL(18,6) NOT NULL CHECK (prqdQuantity > 0),
    fkitmUID INT NULL FOREIGN KEY REFERENCES tblItemUnits(itmUID),
    prqdNotes NVARCHAR(500) NULL,
    prqdDis BIT NOT NULL DEFAULT(0),
    prqdUsrIns INT NULL,
    prqdTimIns DATETIME NULL DEFAULT(GETDATE()),
    prqdUsrUpd INT NULL,
    prqdTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRequisitionDetail_RequisitionID ON dbo.tblPurchaseRequisitionDetail (fkprqID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRequisitionDetail_ItemID ON dbo.tblPurchaseRequisitionDetail (fkitmID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRequisitionDetail_UnitID ON dbo.tblPurchaseRequisitionDetail (fkitmUID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRequisitionDetail_Requisition_Item ON dbo.tblPurchaseRequisitionDetail (fkprqID, fkitmID);
-- ================================================================================================
-- 📄 TABLE: tblPurchaseRFQ, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPurchaseRFQ(
    rfqID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rfqID ASC),
    rfqNo NVARCHAR(50) NOT NULL UNIQUE,
    rfqDate DATETIME NOT NULL DEFAULT(GETDATE()),
    fkCredID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCreditor(CredID),
    fkStrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    rfqStatus TINYINT NOT NULL DEFAULT(0),
    rfqValidUntil DATE NULL,
    rfqNotes NVARCHAR(1000) NULL,
    rfqDis BIT NOT NULL DEFAULT(0),
    rfqUsrIns INT NULL,
    rfqTimIns DATETIME NULL DEFAULT(GETDATE()),
    rfqUsrUpd INT NULL,
    rfqTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRFQ_Date ON dbo.tblPurchaseRFQ (rfqDate);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRFQ_SupplierID ON dbo.tblPurchaseRFQ (fkCredID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRFQ_StoreID ON dbo.tblPurchaseRFQ (fkStrID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRFQ_Status ON dbo.tblPurchaseRFQ (rfqStatus);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRFQ_ValidUntil ON dbo.tblPurchaseRFQ (rfqValidUntil);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRFQ_Supplier_Date ON dbo.tblPurchaseRFQ (fkCredID, rfqDate);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRFQ_Status_Date ON dbo.tblPurchaseRFQ (rfqStatus, rfqDate);
-- ================================================================================================
-- 📄 TABLE: tblPurchaseRFQDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPurchaseRFQDetail(
    rfqdID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rfqdID ASC),
    fkrfqID INT NOT NULL FOREIGN KEY  REFERENCES dbo.tblPurchaseRFQ(rfqID),
    fkitmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(itmID),
    rfqdQuantity DECIMAL(18,6) NOT NULL,
    fkitmUID INT NULL FOREIGN KEY REFERENCES tblItemUnits(itmUID),
    rfqdQuotedPrice DECIMAL(18,6) NULL,
    rfqdTaxAmount DECIMAL(18,6) NULL,
    rfqdDis BIT NOT NULL DEFAULT(0),
    rfqdUsrIns INT NULL,
    rfqdTimIns DATETIME NULL DEFAULT(GETDATE()),
    rfqdUsrUpd INT NULL,
    rfqdTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblPurchaseRFQDetail_Qty CHECK (rfqdQuantity > 0)
);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRFQDetail_RFQID ON dbo.tblPurchaseRFQDetail (fkrfqID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRFQDetail_ItemID ON dbo.tblPurchaseRFQDetail (fkitmID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRFQDetail_UnitID ON dbo.tblPurchaseRFQDetail (fkitmUID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseRFQDetail_RFQ_Item ON dbo.tblPurchaseRFQDetail (fkrfqID, fkitmID);
-- ================================================================================================
-- 📄 TABLE: tblPurchaseOrder, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPurchaseOrder(
    poID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (poID ASC),
    poNo NVARCHAR(50) NOT NULL UNIQUE,
    poDate DATETIME NOT NULL DEFAULT(GETDATE()),
    fkCredID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCreditor(CredID),
    fkStrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkrfqID INT NOT NULL FOREIGN KEY  REFERENCES dbo.tblPurchaseRFQ(rfqID),
    poStatus TINYINT NOT NULL DEFAULT(0),
    poSubTotal DECIMAL(18,4) NOT NULL DEFAULT(0),
    poDiscount DECIMAL(18,4) NOT NULL DEFAULT(0),
    poTax DECIMAL(18,4) NOT NULL DEFAULT(0),
    poTotal DECIMAL(18,4) NOT NULL DEFAULT(0),
    poExpectedDate DATE NULL,
    poNotes NVARCHAR(1000) NULL,
    poDis BIT NOT NULL DEFAULT(0),
    poUsrIns INT NULL,
    poTimIns DATETIME NULL DEFAULT(GETDATE()),
    poUsrUpd INT NULL,
    poTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblPurchaseOrder_Date ON dbo.tblPurchaseOrder (poDate);
CREATE NONCLUSTERED INDEX IX_tblPurchaseOrder_SupplierID ON dbo.tblPurchaseOrder (fkCredID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseOrder_StoreID ON dbo.tblPurchaseOrder (fkStrID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseOrder_RFQID ON dbo.tblPurchaseOrder (fkrfqID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseOrder_Status ON dbo.tblPurchaseOrder (poStatus);
CREATE NONCLUSTERED INDEX IX_tblPurchaseOrder_ExpectedDate ON dbo.tblPurchaseOrder (poExpectedDate);
CREATE NONCLUSTERED INDEX IX_tblPurchaseOrder_Supplier_Date ON dbo.tblPurchaseOrder (fkCredID, poDate);
CREATE NONCLUSTERED INDEX IX_tblPurchaseOrder_Status_Date ON dbo.tblPurchaseOrder (poStatus, poDate);
-- ================================================================================================
-- 📄 TABLE: tblPurchaseOrderDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPurchaseOrderDetail(
    podID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (podID ASC),
    fkpoID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPurchaseOrder(poID),
    fkitmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(itmID),
    fkitmvrID INT NULL FOREIGN KEY REFERENCES dbo.tblItemVariant(itmvrID),
    podQuantity DECIMAL(18,6) NOT NULL CHECK (podQuantity > 0),
    podReceivedQty DECIMAL(18,6) NOT NULL DEFAULT(0),
    podInvoicedQty DECIMAL(18,6) NOT NULL DEFAULT(0),
    podUnitPrice DECIMAL(18,6) NOT NULL,
    podDiscount DECIMAL(18,6) NOT NULL DEFAULT(0),
    podTaxAmount DECIMAL(18,6) NOT NULL DEFAULT(0),
    podTotal AS ((podQuantity * podUnitPrice) - podDiscount + podTaxAmount),
    podDis BIT NOT NULL DEFAULT(0),
    podUsrIns INT NULL,
    podTimIns DATETIME NULL DEFAULT(GETDATE()),
    podUsrUpd INT NULL,
    podTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblPurchaseOrderDetail_OrderID ON dbo.tblPurchaseOrderDetail (fkpoID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseOrderDetail_ItemID ON dbo.tblPurchaseOrderDetail (fkitmID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseOrderDetail_VariantID ON dbo.tblPurchaseOrderDetail (fkitmvrID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseOrderDetail_Order_Item ON dbo.tblPurchaseOrderDetail (fkpoID, fkitmID);
-- ================================================================================================
-- 📄 TABLE: tblGoodsReceipt, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblGoodsReceipt(
    grnID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (grnID ASC),
    grnNo NVARCHAR(50) NOT NULL UNIQUE,
    grnDate DATETIME NOT NULL DEFAULT(GETDATE()),
    fkCredID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCreditor(CredID),
    fkStrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkpoID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPurchaseOrder(poID),
    grnStatus TINYINT NOT NULL DEFAULT(0),
    grnNotes NVARCHAR(1000) NULL,
    grnDis BIT NOT NULL DEFAULT(0),
    grnUsrIns INT NULL,
    grnTimIns DATETIME NULL DEFAULT(GETDATE()),
    grnUsrUpd INT NULL,
    grnTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblGoodsReceipt_Date ON dbo.tblGoodsReceipt (grnDate);
CREATE NONCLUSTERED INDEX IX_tblGoodsReceipt_SupplierID ON dbo.tblGoodsReceipt (fkCredID);
CREATE NONCLUSTERED INDEX IX_tblGoodsReceipt_StoreID ON dbo.tblGoodsReceipt (fkStrID);
CREATE NONCLUSTERED INDEX IX_tblGoodsReceipt_PurchaseOrderID ON dbo.tblGoodsReceipt (fkpoID);
CREATE NONCLUSTERED INDEX IX_tblGoodsReceipt_Status ON dbo.tblGoodsReceipt (grnStatus);
CREATE NONCLUSTERED INDEX IX_tblGoodsReceipt_Store_Date ON dbo.tblGoodsReceipt (fkStrID, grnDate);
CREATE NONCLUSTERED INDEX IX_tblGoodsReceipt_Status_Date ON dbo.tblGoodsReceipt (grnStatus, grnDate);
-- ================================================================================================
-- 📄 TABLE: tblGoodsReceiptDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblGoodsReceiptDetail(
    grndID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (grndID ASC),
    fkgrnID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblGoodsReceipt(grnID),
    fkItmID INT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkitmvrID INT NULL FOREIGN KEY REFERENCES dbo.tblItemVariant(itmvrID),
    fkbatID INT NULL FOREIGN KEY REFERENCES dbo.tblItemBatch(batID),
    fkserID BIGINT NULL FOREIGN KEY REFERENCES dbo.tblItemSerial(serID),
    grndQuantity DECIMAL(18,6) NOT NULL CHECK (grndQuantity > 0),
    grndUnitCost DECIMAL(18,6) NULL,
    grndDis BIT NOT NULL DEFAULT(0),
    grndUsrIns INT NULL,
    grndTimIns DATETIME NULL DEFAULT(GETDATE()),
    grndUsrUpd INT NULL,
    grndTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblGoodsReceiptDetail_ReceiptID ON dbo.tblGoodsReceiptDetail (fkgrnID);
CREATE NONCLUSTERED INDEX IX_tblGoodsReceiptDetail_ItemID ON dbo.tblGoodsReceiptDetail (fkItmID);
CREATE NONCLUSTERED INDEX IX_tblGoodsReceiptDetail_VariantID ON dbo.tblGoodsReceiptDetail (fkitmvrID);
CREATE NONCLUSTERED INDEX IX_tblGoodsReceiptDetail_BatchID ON dbo.tblGoodsReceiptDetail (fkbatID);
CREATE NONCLUSTERED INDEX IX_tblGoodsReceiptDetail_SerialID ON dbo.tblGoodsReceiptDetail (fkserID);
CREATE NONCLUSTERED INDEX IX_tblGoodsReceiptDetail_Receipt_Item ON dbo.tblGoodsReceiptDetail (fkgrnID, fkItmID);
-- ================================================================================================
-- 📄 TABLE: tblPurchaseReturn, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPurchaseReturn(
    puretID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (puretID ASC),
    puretNo NVARCHAR(50) NOT NULL UNIQUE,
    puretDate DATETIME NOT NULL DEFAULT(GETDATE()),
    fkCredID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCreditor(CredID),
    fkStrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkPurInvID INT NULL FOREIGN KEY REFERENCES dbo.tblPurchaseInvoice(PurInvID),
    puretStatus TINYINT NOT NULL DEFAULT(0),
    puretTotal DECIMAL(18,4) NOT NULL DEFAULT(0),
    puretTax DECIMAL(18,4) NOT NULL DEFAULT(0),
    puretReason NVARCHAR(500) NULL,
    puretDis BIT NOT NULL DEFAULT(0),
    puretUsrIns INT NULL,
    puretTimIns DATETIME NULL DEFAULT(GETDATE()),
    puretUsrUpd INT NULL,
    puretTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReturn_Date ON dbo.tblPurchaseReturn (puretDate);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReturn_SupplierID ON dbo.tblPurchaseReturn (fkCredID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReturn_StoreID ON dbo.tblPurchaseReturn (fkStrID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReturn_InvoiceID ON dbo.tblPurchaseReturn (fkPurInvID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReturn_Status ON dbo.tblPurchaseReturn (puretStatus);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReturn_Supplier_Date ON dbo.tblPurchaseReturn (fkCredID, puretDate);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReturn_Status_Date ON dbo.tblPurchaseReturn (puretStatus, puretDate);
-- ================================================================================================
-- 📄 TABLE: tblPurchaseReturnDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPurchaseReturnDetail(
    purdID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (purdID ASC),
    fkpuretID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPurchaseReturn(puretID), 
    fkItmID INT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkitmvrID INT NULL FOREIGN KEY REFERENCES dbo.tblItemVariant(itmvrID),
    fkbatID INT NULL FOREIGN KEY REFERENCES dbo.tblItemBatch(batID),
    fkserID BIGINT NULL FOREIGN KEY REFERENCES dbo.tblItemSerial(serID),
    purdQuantity DECIMAL(18,6) NOT NULL CHECK (purdQuantity > 0),
    purdUnitPrice DECIMAL(18,6) NOT NULL,
    purdTaxAmount DECIMAL(18,6) NOT NULL DEFAULT(0),
    purdTotal AS (purdQuantity * purdUnitPrice + purdTaxAmount),
    purdDis BIT NOT NULL DEFAULT(0),
    purdUsrIns INT NULL,
    purdTimIns DATETIME NULL DEFAULT(GETDATE()),
    purdUsrUpd INT NULL,
    purdTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReturnDetail_ReturnID ON dbo.tblPurchaseReturnDetail (fkpuretID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReturnDetail_ItemID ON dbo.tblPurchaseReturnDetail (fkItmID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReturnDetail_VariantID ON dbo.tblPurchaseReturnDetail (fkitmvrID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReturnDetail_BatchID ON dbo.tblPurchaseReturnDetail (fkbatID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReturnDetail_SerialID ON dbo.tblPurchaseReturnDetail (fkserID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReturnDetail_Return_Item ON dbo.tblPurchaseReturnDetail (fkpuretID, fkItmID);
-- ================================================================================================
-- 📄 TABLE: tblPurchaseDebitNote, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPurchaseDebitNote(
    pdnID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (pdnID ASC),
    pdnNo NVARCHAR(50) NOT NULL UNIQUE,
    pdnDate DATETIME NOT NULL DEFAULT(GETDATE()),
    fkCredID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCreditor(CredID),
    fkPurInvID INT NULL FOREIGN KEY REFERENCES dbo.tblPurchaseInvoice(PurInvID),
    pdnAmount DECIMAL(18,4) NOT NULL,
    pdnTaxAmount DECIMAL(18,4) NOT NULL DEFAULT(0),
    pdnReason NVARCHAR(500) NULL,
    pdnStatus TINYINT NOT NULL DEFAULT(0),
    pdnDis BIT NOT NULL DEFAULT(0),
    pdnUsrIns INT NULL,
    pdnTimIns DATETIME NULL DEFAULT(GETDATE()),
    pdnUsrUpd INT NULL,
    pdnTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblPurchaseDebitNote_Date ON dbo.tblPurchaseDebitNote (pdnDate);
CREATE NONCLUSTERED INDEX IX_tblPurchaseDebitNote_SupplierID ON dbo.tblPurchaseDebitNote (fkCredID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseDebitNote_InvoiceID ON dbo.tblPurchaseDebitNote (fkPurInvID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseDebitNote_Status ON dbo.tblPurchaseDebitNote (pdnStatus);
CREATE NONCLUSTERED INDEX IX_tblPurchaseDebitNote_Supplier_Date ON dbo.tblPurchaseDebitNote (fkCredID, pdnDate);
CREATE NONCLUSTERED INDEX IX_tblPurchaseDebitNote_Status_Date ON dbo.tblPurchaseDebitNote (pdnStatus, pdnDate);
-- ================================================================================================
-- 📄 TABLE: tblPurchaseReceipt, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPurchaseReceipt(
    pgrID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (pgrID ASC),
    pgrNo NVARCHAR(50) NOT NULL UNIQUE,
    pgrDate DATETIME NOT NULL DEFAULT(GETDATE()),
    fkpoID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPurchaseOrder(poID),
    fkPurInvID INT NULL FOREIGN KEY REFERENCES dbo.tblPurchaseInvoice(PurInvID),
    fkCredID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCreditor(CredID),
    fkStrID INT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    pgrStatus TINYINT NOT NULL DEFAULT(0),
    pgrNotes NVARCHAR(1000) NULL,
    pgrDis BIT NOT NULL DEFAULT(0),
    pgrUsrIns INT NULL,
    pgrTimIns DATETIME NULL DEFAULT(GETDATE()),
    pgrUsrUpd INT NULL,
    pgrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReceipt_Date ON dbo.tblPurchaseReceipt (pgrDate);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReceipt_PurchaseOrderID ON dbo.tblPurchaseReceipt (fkpoID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReceipt_InvoiceID ON dbo.tblPurchaseReceipt (fkPurInvID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReceipt_SupplierID ON dbo.tblPurchaseReceipt (fkCredID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReceipt_StoreID ON dbo.tblPurchaseReceipt (fkStrID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReceipt_Status ON dbo.tblPurchaseReceipt (pgrStatus);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReceipt_Store_Date ON dbo.tblPurchaseReceipt (fkStrID, pgrDate);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReceipt_Status_Date ON dbo.tblPurchaseReceipt (pgrStatus, pgrDate);
-- ================================================================================================
-- 📄 TABLE: tblPurchaseReceiptDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPurchaseReceiptDetail(
    pgrdID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (pgrdID ASC),
    fkpgrID  INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPurchaseReceipt(pgrID),
    fkItmID INT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkitmvrID INT NULL FOREIGN KEY REFERENCES dbo.tblItemVariant(itmvrID),
    fkbatID INT NULL FOREIGN KEY REFERENCES dbo.tblItemBatch(batID),
    fkserID BIGINT NULL FOREIGN KEY REFERENCES dbo.tblItemSerial(serID),
    pgrdQuantity DECIMAL(18,6) NOT NULL CHECK (pgrdQuantity > 0),
    pgrdUnitCost DECIMAL(18,6) NULL,
    pgrdDis BIT NOT NULL DEFAULT(0),
    pgrdUsrIns INT NULL,
    pgrdTimIns DATETIME NULL DEFAULT(GETDATE()),
    pgrdUsrUpd INT NULL,
    pgrdTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReceiptDetail_ReceiptID ON dbo.tblPurchaseReceiptDetail (fkpgrID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReceiptDetail_ItemID ON dbo.tblPurchaseReceiptDetail (fkItmID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReceiptDetail_VariantID ON dbo.tblPurchaseReceiptDetail (fkitmvrID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReceiptDetail_BatchID ON dbo.tblPurchaseReceiptDetail (fkbatID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReceiptDetail_SerialID ON dbo.tblPurchaseReceiptDetail (fkserID);
CREATE NONCLUSTERED INDEX IX_tblPurchaseReceiptDetail_Receipt_Item ON dbo.tblPurchaseReceiptDetail (fkpgrID, fkItmID);
-- ================================================================================================
-- 📂 SALES MODULE
-- Author:		<Eng.Moamen Khedr>
-- Create date: <18/10/2026>
-- Description:	AYSERDB is the central database for the Ayser INTegrated Business Management System, designed 
-- to support an INTegrated ERP + HIS + CRM platform.
-- The database provides the core data architecture for managing:
-- System Administration & Security
-- Sales, Purchasing and Inventory
-- Products, Items, Warehouses and Stock Transactions
-- Description:	AYSERDB is INTended to be the master/core database architecture of the Ayser platform. 
-- The database structure will be developed in a modular manner, maINTaining clear relationships between master data, 
-- transactional data, accounting data, healthcare data, and system/security data.
-- The initial database design will prioritize data INTegrity, scalability, maINTainability, security, auditability, 
-- and modular expansion, while preserving the logical clarity of the existing SQL Server architecture during the transition
-- and redesign toward Oracle Database.
-- Database Name: AYSERDB
-- System: Ayser
-- Architecture: ERP + HIS + CRM
-- Database Role: Core / Master Database
-- ================================================================================================
-- 📄 TABLE: tblSalesBillDetails, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalesBillDetails(
    SalDetID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED(SalDetID ASC),
    fkBllID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesBillMain(BllID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    ItmName NVARCHAR(200) NULL,
    fkitmvrID INT NULL FOREIGN KEY REFERENCES dbo.tblItemVariant(itmvrID),
    fkitmUD INT NULL FOREIGN KEY REFERENCES tblItemUnits(itmUID),
    fkWarhID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblWarehouse(WarhID),
    SalDetQuantity DECIMAL(18,2) NOT NULL CHECK(SalDetQuantity>0),
    SalDetUnitPrice DECIMAL(18,2) NOT NULL,
    SalDetDiscountAmount DECIMAL(18,6) NOT NULL DEFAULT(0),
    SalDetTaxAmount DECIMAL(18,6) NOT NULL DEFAULT(0),
    SalDetLineTotal AS ((SalDetQuantity*SalDetUnitPrice)-SalDetDiscountAmount+SalDetTaxAmount),
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    SalDetDebit DECIMAL(18,2) NULL,
    SalDetCredit DECIMAL(18,2) NULL,
    fkccnID INT NULL FOREIGN KEY REFERENCES dbo.tblCostcenter(ccnID),                    
    SalDetNotes NVARCHAR(500) NULL,
    SalDetDis BIT NOT NULL DEFAULT(0),
    SalDetUsrIns INT NULL,
    SalDetTimIns DATETIME NULL DEFAULT(GETDATE()),
    SalDetUsrUpd INT NULL,
    SalDetTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblSalesBillDetails_BillID ON dbo.tblSalesBillDetails(fkBllID);
CREATE INDEX IX_tblSalesBillDetails_ItemID ON dbo.tblSalesBillDetails(fkItmID);
CREATE INDEX IX_tblSalesBillDetails_UnitID ON dbo.tblSalesBillDetails(fkitmUD);
CREATE INDEX IX_tblSalesBillDetails_AccountfkAcctID ON dbo.tblSalesBillDetails(fkAcctID);
CREATE INDEX IX_tblSalesBillDetails_Variant ON dbo.tblSalesBillDetails(fkitmvrID);
-- ================================================================================================
-- 📄 TABLE: tblZatcaInvoiceLine, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblZatcaInvoiceLine
(
    ZtcInvLnID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ZtcInvLnID ASC),
    fkZtcInvID BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblZatcaInvoice(ZtcInvID),
    fkSalDetID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesBillDetails(SalDetID),
    ZtcInvLnNumber INT NOT NULL UNIQUE CHECK (ZtcInvLnNumber > 0),
    fkUntID INT NULL,
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkItmUID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItemUnits(ItmUID),
    ZtcInvLnItmName NVARCHAR(500) NOT NULL,
    ZtcInvLnItmDescription NVARCHAR(1000) NULL,
    ZtcInvLnQuantity DECIMAL(18,6) NOT NULL CHECK (ZtcInvLnQuantity > 0),
    ZtcInvLnUnitCode NVARCHAR(20) NULL,
    ZtcInvLnUnitPrice DECIMAL(18,6) NOT NULL CHECK (ZtcInvLnUnitPrice >= 0),
    ZtcInvLnBaseQuantity DECIMAL(18,6) NULL,
    ZtcInvLnBaseUnitCode NVARCHAR(20) NULL,
    ZtcInvLnAllowanceAmount DECIMAL(18,2) NOT NULL DEFAULT(0),
    ZtcInvLnChargeAmount DECIMAL(18,2) NOT NULL DEFAULT(0),
    ZtcInvLnNetAmount DECIMAL(18,2) NOT NULL DEFAULT(0),
    ZtcInvLnTaxAmount DECIMAL(18,2) NOT NULL DEFAULT(0),
    ZtcInvLnGrossAmount DECIMAL(18,2) NOT NULL DEFAULT(0),
    fkTaxMapID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblZatcaTaxMapping(TaxMapID),
    ZtcConDis BIT NOT NULL DEFAULT(0),
    ZtcConUsrIns INT NULL,
    ZtcConTimIns DATETIME NULL DEFAULT(GETDATE()),
    ZtcConUsrUpd INT NULL,
    ZtcConTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT UQ_tblZatcaInvoiceLine_Source UNIQUE (fkZtcInvID, fkSalDetID)
);
CREATE INDEX IX_tblZatcaInvoiceLine_Invoice ON dbo.tblZatcaInvoiceLine(fkZtcInvID, ZtcInvLnNumber);
CREATE INDEX IX_tblZatcaInvoiceLine_Source ON dbo.tblZatcaInvoiceLine(fkSalDetID);
CREATE INDEX IX_tblZatcaInvoiceLine_Item ON dbo.tblZatcaInvoiceLine(fkItmID);
CREATE INDEX IX_tblZatcaInvoiceLine_TaxMapping ON dbo.tblZatcaInvoiceLine(fkTaxMapID);
-- ================================================================================================
-- 📄 TABLE: tblZatcaInvoiceTax, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblZatcaInvoiceTax
(
    ZtcTxID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ZtcTxID ASC),
    fkZtcInvID BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblZatcaInvoice(ZtcInvID),
    fkZtcInvLnID BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblZatcaInvoiceLine(ZtcInvLnID),
    fkTaxMapID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblZatcaTaxMapping(TaxMapID),
    ZtcTxCategoryCode CHAR(1) NOT NULL CHECK (ZtcTxCategoryCode IN ('S','Z','E','O')),
    ZtcTxVATRate DECIMAL(9,4) NOT NULL CHECK (ZtcTxVATRate BETWEEN 0 AND 100),
    ZtcTxTaxableAmount DECIMAL(18,2) NOT NULL,
    ZtcTxAmount DECIMAL(18,2) NOT NULL ,
    ZtcTxExemptionReasonCode NVARCHAR(50) NULL,
    ZtcTxExemptionReason NVARCHAR(500) NULL,
    ZtcTxDis BIT NOT NULL DEFAULT(0),
    ZtcTxUsrIns INT NULL,
    ZtcTxTimIns DATETIME NULL DEFAULT(GETDATE()),
    ZtcTxUsrUpd INT NULL,
    ZtcTxTimUpd DATETIME NULL DEFAULT(GETDATE()),
     CONSTRAINT CK_tblZatcaInvoiceTax_Taxable CHECK (ZtcTxTaxableAmount >= 0 AND ZtcTxAmount >= 0),
    CONSTRAINT CK_tblZatcaInvoiceTax_Exemption CHECK (
            ZtcTxCategoryCode NOT IN ('Z','E','O')
            OR ZtcTxExemptionReasonCode IS NOT NULL
        )
);
CREATE INDEX IX_tblZatcaInvoiceTax_Invoice ON dbo.tblZatcaInvoiceTax(fkZtcInvID);
CREATE INDEX IX_tblZatcaInvoiceTax_Line ON dbo.tblZatcaInvoiceTax(fkZtcInvLnID);
CREATE INDEX IX_tblZatcaInvoiceTax_Category ON dbo.tblZatcaInvoiceTax(ZtcTxCategoryCode, ZtcTxVATRate);
-- ================================================================================================
-- 📄 TABLE: tblDeliveryAssignment, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDeliveryAssignment(
 DelAssID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED(DelAssID ASC),
 fkDelvID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDelivery(DelvID),
 fkDrvID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDeliveryDriver(DrvID),
 DelAssAssignedAt DATETIME NOT NULL DEFAULT(GETDATE()),
 DelAssAcceptedAt DATETIME NULL,
 DelAssDeliveredAt DATETIME NULL,
 DelAssStatus TINYINT NOT NULL DEFAULT(0) CHECK(DelAssStatus BETWEEN 1 AND 5),
 DelAssDeliveryFee DECIMAL(18,4) NOT NULL DEFAULT(0),
 DelAssDriverCommission DECIMAL(18,4) NOT NULL DEFAULT(0),
 DelAssNotes NVARCHAR(500) NULL,
 DelAssDis BIT NOT NULL DEFAULT(0),
 DelAssUsrIns INT NULL,
 DelAssTimIns DATETIME NULL DEFAULT(GETDATE()),
 DelAssUsrUpd INT NULL,
 DelAssTimUpd DATETIME NULL DEFAULT(GETDATE()), 
 CONSTRAINT CK_tblDeliveryAssignment_Amounts CHECK(DelAssDeliveryFee>=0 AND DelAssDriverCommission>=0)
);
-- ================================================================================================
-- 📄 TABLE: tblRepresentativeAccounts, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRepresentativeAccounts(
    RepAccID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED(RepAccID ASC),
    fkRepID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblRepresentative(RepID),
    RepAccOpeningBalance DECIMAL(18,2) NOT NULL DEFAULT 0,
    RepAccCurrentBalance DECIMAL(18,2) NOT NULL DEFAULT 0,
    RepAccNotes NVARCHAR(255) NULL,
    RepAccDis BIT NOT NULL DEFAULT(0),
    RepAccUsrIns INT NULL,
    RepAccTimIns DATETIME NULL DEFAULT(GETDATE()),
    RepAccUsrUpd INT NULL,
    RepAccTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblRepresentativeAccounts_RepID ON dbo.tblRepresentativeAccounts(fkRepID);
-- ================================================================================================
-- 📄 TABLE: tblRepInvoice, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRepInvoice(
    RepInvID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED(RepInvID ASC),
    fkRepID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblRepresentative(RepID),
    fkBllID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesBillMain(BllID),
    RepInvCommissionAmount DECIMAL(18,2) NOT NULL,
    RepInvInvoiceDate DATETIME NOT NULL DEFAULT GETDATE(),
    RepInvStatus INT NOT NULL DEFAULT(0),
    RepInvNotes NVARCHAR(255) NULL,
    RepInvDis BIT NOT NULL DEFAULT(0),
    RepInvUsrIns INT NULL,
    RepInvTimIns DATETIME NULL DEFAULT(GETDATE()),
    RepInvUsrUpd INT NULL,
    RepInvTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblRepInvoice_RepresentativeID ON dbo.tblRepInvoice(fkRepID);
CREATE INDEX IX_tblRepInvoice_SalesBillID ON dbo.tblRepInvoice(fkBllID);
-- ================================================================================================
-- 📄 TABLE: tblVoucherLoyalty, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblVoucherLoyalty(
    VouchID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED(VouchID ASC),
    VouchCode NVARCHAR(50) NOT NULL UNIQUE,
    fkSupID INT NULL FOREIGN KEY REFERENCES dbo.tblSupplier(SupID),
    VouchStartDate DATETIME NULL,
    VouchEndDate DATETIME NULL,
    VouchLimitValue DECIMAL(18,2) NULL,
    VouchIsUsed BIT NOT NULL DEFAULT 0 CHECK (VouchIsUsed IN (0,1)),
    VouchUsedAmount DECIMAL(18,2) NULL,
    fkBllID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesBillMain(BllID),
    VouchNotes NVARCHAR(255) NULL,
    VouchDis BIT NOT NULL DEFAULT(0),
    VouchUsrIns INT NULL,
    VouchTimIns DATETIME NULL DEFAULT(GETDATE()),
    VouchUsrUpd INT NULL,
    VouchTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX IX_tblVoucherLoyalty_Code ON dbo.tblVoucherLoyalty(VouchCode);
CREATE INDEX IX_tblVoucherLoyalty_SalesBillID ON dbo.tblVoucherLoyalty(fkBllID);
-- ================================================================================================
-- 📄 TABLE: tblLoyaltypoints, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblLoyaltypoints(
    LoyID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED(LoyID ASC),
    fkCusID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    LoyBalance DECIMAL(18,2) NOT NULL,
    LoyEarnedpoints DECIMAL(18,2) NULL,
    LoyRedeemedpoints DECIMAL(18,2) NULL,
    fkBllID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesBillMain(BllID),
    fkCtrnsID INT NULL FOREIGN KEY REFERENCES dbo.tblCashTransactionHeader(CtrnsID),
    LoyDate DATETIME NOT NULL,
    LoyNotes NVARCHAR(255) NULL,
    LoyDis BIT NOT NULL DEFAULT(0),
    LoyUsrIns INT NULL,
    LoyTimIns DATETIME NULL DEFAULT(GETDATE()),
    LoyUsrUpd INT NULL,
    LoyTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblLoyaltypoints_CustomerID ON dbo.tblLoyaltypoints(fkCusID);
CREATE INDEX IX_tblLoyaltypoints_Date ON dbo.tblLoyaltypoints(LoyDate);
CREATE INDEX IX_tblLoyaltypoints_TransactionID ON dbo.tblLoyaltypoints(fkCtrnsID);
-- ================================================================================================
-- 📄 TABLE: tblPaymentPlan, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPaymentPlan(
    PyPlnID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED(PyPlnID ASC),
    PyPlnCode NVARCHAR(50) NOT NULL UNIQUE,
    PyPlnName NVARCHAR(150) NOT NULL,
    PyPlnFrequencyType TINYINT NOT NULL,
    PyPlnFrequencyValue INT NOT NULL DEFAULT(1),
    PyPlnNumberOfPayments INT NULL CHECK(PyPlnNumberOfPayments IS NULL OR PyPlnNumberOfPayments>0),
    PyPlnInterestRate DECIMAL(18,4) NULL,
    PyPlnAdministrativeFee DECIMAL(18,2) NULL,
    PyPlnDownPaymentPercent DECIMAL(18,4) NULL,
    PyPlnIsActive BIT NOT NULL DEFAULT(1),
    PyPlnNotes NVARCHAR(500) NULL,
    PyPlnDis BIT NOT NULL DEFAULT(0),
    PyPlnUsrIns INT NULL,
    PyPlnTimIns DATETIME NULL DEFAULT(GETDATE()),
    PyPlnUsrUpd INT NULL,
    PyPlnTimUpd DATETIME NULL DEFAULT(GETDATE()),    
    CONSTRAINT CK_tblPaymentPlan_Frequency CHECK(PyPlnFrequencyType BETWEEN 1 AND 7 AND PyPlnFrequencyValue>0)
);
CREATE INDEX IX_tblPaymentPlan_Frequency ON dbo.tblPaymentPlan(PyPlnFrequencyType,PyPlnFrequencyValue);
CREATE INDEX IX_tblPaymentPlan_Active ON dbo.tblPaymentPlan(PyPlnIsActive);
-- ================================================================================================
-- 📄 TABLE: tblPaymentAgreement, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPaymentAgreement(
    PyAgID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED(PyAgID ASC),
    PyAgNo NVARCHAR(50) NOT NULL,
    PyAgDate DATETIME NOT NULL DEFAULT(GETDATE()),
    PyAgType TINYINT NOT NULL CHECK(PyAgType BETWEEN 1 AND 9),
    PyAgPartyType TINYINT NOT NULL CHECK(PyAgPartyType BETWEEN 1 AND 5),
    fkCusID INT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkSupID INT NULL FOREIGN KEY REFERENCES dbo.tblSupplier(SupID),
    fkempID INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(EmpID),
    fkDOCTID INT NULL FOREIGN KEY REFERENCES dbo.tblDOCType(DOCTID),
    fkDocID  INT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    fkPyPlnID INT NULL FOREIGN KEY REFERENCES dbo.tblPaymentPlan(PyPlnID),
    PyAgStartDate DATE NOT NULL,
    PyAgEndDate DATE NULL,
    PyAgOriginalAmount DECIMAL(18,2) NOT NULL,
    PyAgDownPayment DECIMAL(18,2) NOT NULL DEFAULT(0),
    PyAgFinancedAmount DECIMAL(18,2) NOT NULL,
    PyAgInterestAmount DECIMAL(18,2) NOT NULL DEFAULT(0),
    PyAgAdministrativeFee DECIMAL(18,2) NOT NULL DEFAULT(0),
    PyAgTotalAmount DECIMAL(18,2) NOT NULL,
    PyAgFirstDueDate DATE NOT NULL,
    PyAgStatus TINYINT NOT NULL DEFAULT(0),
    PyAgTerms NVARCHAR(MAX) NULL,
    PyAgNotes NVARCHAR(500) NULL,
    PyAgDis BIT NOT NULL DEFAULT(0),
    PyAgUsrIns INT NULL,
    PyAgTimIns DATETIME NULL DEFAULT(GETDATE()),
    PyAgUsrUpd INT NULL,
    PyAgTimUpd DATETIME NULL DEFAULT(GETDATE()),    
    CONSTRAINT CK_tblPaymentAgreement_Dates CHECK(PyAgEndDate IS NULL OR PyAgEndDate>=PyAgStartDate),
    CONSTRAINT CK_tblPaymentAgreement_Amounts CHECK(PyAgOriginalAmount>=0 AND PyAgDownPayment>=0 AND PyAgFinancedAmount>=0 AND PyAgTotalAmount>=0)
);
CREATE INDEX IX_tblPaymentAgreement_Dates ON dbo.tblPaymentAgreement(PyAgStartDate,PyAgEndDate);
CREATE INDEX IX_tblPaymentAgreement_Status ON dbo.tblPaymentAgreement(PyAgStatus);
CREATE INDEX IX_tblPaymentAgreement_Source ON dbo.tblPaymentAgreement(fkDOCTID,fkDocID);
-- ================================================================================================
-- 📄 TABLE: tblPaymentSchedule, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPaymentSchedule(
    PsID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED(PsID ASC),
    fkPyAgID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPaymentAgreement(PyAgID),
    PsNo INT NOT NULL UNIQUE,
    PsDueDate DATE NOT NULL,
    PsPrincipalAmount DECIMAL(18,2) NOT NULL DEFAULT(0),
    PsInterestAmount DECIMAL(18,2) NOT NULL DEFAULT(0),
    PsFeeAmount DECIMAL(18,2) NOT NULL DEFAULT(0),
    PsAmount DECIMAL(18,2) NOT NULL,
    PsPaidAmount DECIMAL(18,2) NOT NULL DEFAULT(0),
    PsRemainingAmount AS (PsAmount-PsPaidAmount) PERSISTED,
    PsPaidDate DATE NULL,
    PsStatus TINYINT NOT NULL DEFAULT(0),
    PsNotes NVARCHAR(500) NULL,
    PsDis BIT NOT NULL DEFAULT(0),
    PsUsrIns INT NULL,
    PsTimIns DATETIME NULL DEFAULT(GETDATE()),
    PsUsrUpd INT NULL,
    PsTimUpd DATETIME NULL DEFAULT(GETDATE()),    
    CONSTRAINT CK_tblPaymentSchedule_Amounts CHECK(PsAmount>=0 AND PsPaidAmount>=0)
);
CREATE INDEX IX_tblPaymentSchedule_DueDate ON dbo.tblPaymentSchedule(PsDueDate);
CREATE INDEX IX_tblPaymentSchedule_Status ON dbo.tblPaymentSchedule(PsStatus);
-- ================================================================================================
-- 📄 TABLE: tblPaymentTransaction, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPaymentTransaction(
    PtID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED(PtID ASC),
    fkPsID INT NULL FOREIGN KEY REFERENCES dbo.tblPaymentSchedule(PsID),
    fkPyAgID INT NULL FOREIGN KEY REFERENCES dbo.tblPaymentAgreement(PyAgID),
    PtPartyType TINYINT NOT NULL CHECK(PtPartyType BETWEEN 1 AND 5),
    fkCusID INT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkSupID INT NULL FOREIGN KEY REFERENCES dbo.tblSupplier(SupID),
    fkempID INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(EmpID),    
    PtDate DATETIME NOT NULL,
    PtAmount DECIMAL(18,2) NOT NULL CHECK(PtAmount>0),
    fkpmthID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPaymentMethods(pmthID),
    PtReceiptNo NVARCHAR(50) NULL,
    PtReferenceNo NVARCHAR(100) NULL,
    PtNotes NVARCHAR(500) NULL,
    PtDis BIT NOT NULL DEFAULT(0),
    PtUsrIns INT NULL,
    PtTimIns DATETIME NULL DEFAULT(GETDATE()),
    PtUsrUpd INT NULL,
    PteTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblPaymentTransaction_Agreement ON dbo.tblPaymentTransaction(fkPyAgID);
CREATE INDEX IX_tblPaymentTransaction_Schedule ON dbo.tblPaymentTransaction(fkPsID);
CREATE INDEX IX_tblPaymentTransaction_Date ON dbo.tblPaymentTransaction(PtDate);
-- ================================================================================================
-- 📄 TABLE: tblInstallmentCompanyTransactions, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblInstallmentCompanyTransactions(
    IctID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (IctID ASC),
    fkInstcmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInstallmentCompanies(InstcmID),
    fkBllID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesBillMain(BllID),
    IctTransactionDate DATETIME NOT NULL,
    IctTransactionType INT NOT NULL,
    IctInvoiceAmount DECIMAL(18,2) NOT NULL,
    IctCommissionAmount DECIMAL(18,2) NULL,
    IctNetAmount DECIMAL(18,2) NOT NULL,
    IctReferenceNo NVARCHAR(100) NULL,
    IctDate DATE NULL,
    IctStatus INT NOT NULL DEFAULT(0),
    IctNotes NVARCHAR(500) NULL,
    IctDis BIT NOT NULL DEFAULT(0),
    IctUsrIns INT NULL,
    IctTimIns DATETIME NULL DEFAULT(GETDATE()),
    IctUsrUpd INT NULL,
    IctTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblInstallmentCompanyTransactions_CompanyID ON dbo.tblInstallmentCompanyTransactions (fkInstcmID);
CREATE NONCLUSTERED INDEX IX_tblInstallmentCompanyTransactions_BillID ON dbo.tblInstallmentCompanyTransactions (fkBllID);
CREATE NONCLUSTERED INDEX IX_tblInstallmentCompanyTransactions_Date ON dbo.tblInstallmentCompanyTransactions (IctTransactionDate);
CREATE NONCLUSTERED INDEX IX_tblInstallmentCompanyTransactions_Status ON dbo.tblInstallmentCompanyTransactions (IctStatus);
CREATE NONCLUSTERED INDEX IX_tblInstallmentCompanyTransactions_ReferenceNo ON dbo.tblInstallmentCompanyTransactions (IctReferenceNo);
-- ================================================================================================
-- 📄 TABLE: tblInstallmentCompanySettlement, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblInstallmentCompanySettlement(
    IcsID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (IcsID ASC),
    fkInstcmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInstallmentCompanies(InstcmID),
    IcsDate DATETIME NOT NULL,
    IcsNo NVARCHAR(50) NULL UNIQUE,
    IcsGrossAmount DECIMAL(18,2) NOT NULL,
    IcsCommissionAmount DECIMAL(18,2) NULL,
    IcsOtherAmount DECIMAL(18,2) NULL,
    IcsNetAmount DECIMAL(18,2) NOT NULL,
    fkpmthID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPaymentMethods(pmthID),
    IcsReferenceNo NVARCHAR(100) NULL,
    IcsStatus INT NOT NULL DEFAULT(0),
    IcsNotes NVARCHAR(500) NULL,
    IcsDis BIT NOT NULL DEFAULT(0),
    IcsUsrIns INT NULL,
    IcsTimIns DATETIME NULL DEFAULT(GETDATE()),
    IcsUsrUpd INT NULL,
    IcsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE NONCLUSTERED INDEX IX_tblInstallmentCompanySettlement_SettlementNo ON dbo.tblInstallmentCompanySettlement (IcsNo) WHERE IcsNo IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_tblInstallmentCompanySettlement_CompanyID ON dbo.tblInstallmentCompanySettlement (fkInstcmID);
CREATE NONCLUSTERED INDEX IX_tblInstallmentCompanySettlement_Date ON dbo.tblInstallmentCompanySettlement (IcsDate);
CREATE NONCLUSTERED INDEX IX_tblInstallmentCompanySettlement_Status ON dbo.tblInstallmentCompanySettlement (IcsStatus);
-- ================================================================================================
-- 📄 TABLE: tblInstallmentCompanySettlementDetails, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblInstallmentCompanySettlementDetails(
    IcsdID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (IcsdID ASC),
    fkIcsID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInstallmentCompanySettlement(IcsID),
    fkIctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInstallmentCompanyTransactions(IctID),
    IcsdGrossAmount DECIMAL(18,2) NOT NULL,
    IcsdCommissionAmount DECIMAL(18,2) NULL,
    IcsdNetAmount DECIMAL(18,2) NOT NULL,
    IcsdNotes NVARCHAR(500) NULL,
    IcsdDis BIT NOT NULL DEFAULT(0),
    IcsdUsrIns INT NULL,
    IcsdTimIns DATETIME NULL DEFAULT(GETDATE()),
    IcsdUsrUpd INT NULL,
    IcsdTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblInstallmentCompanySettlementDetails_SettlementID ON dbo.tblInstallmentCompanySettlementDetails (fkIcsID);
CREATE UNIQUE NONCLUSTERED INDEX IX_tblInstallmentCompanySettlementDetails_TransactionID ON dbo.tblInstallmentCompanySettlementDetails (fkIcsID);
-- ================================================================================================
-- 📄 TABLE: tblContInstallments, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContInstallments(
    Coinid     INT NOT NULL PRIMARY KEY CLUSTERED (Coinid ASC),
    Coininstallnum INT NULL,
    Coindate        datetime NULL,
    Coinval         float NULL,
    Coinpaid        float NULL,
    Coinnotes       NVARCHAR(max) NULL,
    CoinDis BIT NOT NULL DEFAULT(0),
    CoinUsrIns INT NULL,
    CoinTimIns DATETIME NULL DEFAULT(GETDATE()),
    CoinUsrUpd INT NULL,
    CoinTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblInstallmentAgreement, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblInstallmentAgreement(
    InstAgrID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (InstAgrID ASC),
    InstAgrNo NVARCHAR(50) NOT NULL UNIQUE,
    InstAgrAgreementDate DATETIME NOT NULL,
    fkCusTID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCustomerTypes(CusTID),
    fkBllID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesBillMain(BllID),
    fkInstPlID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInstallmentPlans(InstPlID),
    InstAgrOriginalAmount DECIMAL(18,2) NOT NULL,
    InstAgrDownPayment DECIMAL(18,2) NULL,
    InstAgrFinancedAmount DECIMAL(18,2) NOT NULL,
    InstAgrInterestAmount DECIMAL(18,2) NULL,
    InstAgrAdministrativeFee DECIMAL(18,2) NULL,
    InstAgrTotalAmount DECIMAL(18,2) NOT NULL,
    InstAgrFirstDueDate DATE NOT NULL,
    InstAgrStatus INT NOT NULL DEFAULT(0),
    InstAgrNotes NVARCHAR(500) NULL,
    InstAgrDis BIT NOT NULL DEFAULT(0),
    InstAgrUsrIns INT NULL,
    InstAgrTimIns DATETIME NULL DEFAULT(GETDATE()),
    InstAgrUsrUpd INT NULL,
    InstAgrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE NONCLUSTERED INDEX IX_tblInstallmentAgreement_AgreementNo ON dbo.tblInstallmentAgreement (InstAgrNo);
CREATE NONCLUSTERED INDEX IX_tblInstallmentAgreement_CustomerID ON dbo.tblInstallmentAgreement (fkCusTID);
CREATE NONCLUSTERED INDEX IX_tblInstallmentAgreement_BillID ON dbo.tblInstallmentAgreement (fkBllID);
CREATE NONCLUSTERED INDEX IX_tblInstallmentAgreement_PlanID ON dbo.tblInstallmentAgreement (fkInstPlID);
CREATE NONCLUSTERED INDEX IX_tblInstallmentAgreement_Status ON dbo.tblInstallmentAgreement (InstAgrStatus);
-- ================================================================================================
-- 📄 TABLE: tblInstallmentSchedule, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblInstallmentSchedule(
    InstSchID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (InstSchID ASC),
    fkInstAgrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInstallmentAgreement(InstAgrID),
    InstSchNo INT NOT NULL UNIQUE,
    InstSchDueDate DATE NOT NULL,
    InstSchPrincipalAmount DECIMAL(18,2) NOT NULL,
    InstSchInterestAmount DECIMAL(18,2) NULL,
    InstSchFeeAmount DECIMAL(18,2) NULL,
    InstSchAmount DECIMAL(18,2) NOT NULL,
    InstSchPaidAmount DECIMAL(18,2) NOT NULL DEFAULT 0,
    InstSchRemainingAmount AS (InstSchAmount - InstSchPaidAmount) PERSISTED,
    InstSchPaidDate DATE NULL,
    InstSchStatus INT NOT NULL DEFAULT(0),
    InstSchNotes NVARCHAR(500) NULL,
    InstSchDis BIT NOT NULL DEFAULT(0),
    InstSchUsrIns INT NULL,
    InstSchTimIns DATETIME NULL DEFAULT(GETDATE()),
    InstSchUsrUpd INT NULL,
    InstSchTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE NONCLUSTERED INDEX IX_tblInstallmentSchedule_Agreement_InstallmentNo ON dbo.tblInstallmentSchedule (fkInstAgrID,InstSchNo );
CREATE NONCLUSTERED INDEX IX_tblInstallmentSchedule_DueDate ON dbo.tblInstallmentSchedule (InstSchDueDate);
CREATE NONCLUSTERED INDEX IX_tblInstallmentSchedule_Status ON dbo.tblInstallmentSchedule (InstSchStatus);
-- ================================================================================================
-- 📄 TABLE: tblInstallmentPayment, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblInstallmentPayment(
    InstPyID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (InstPyID ASC),
    fkInstSchID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInstallmentSchedule(InstSchID),
    fkCusID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    InstPyDate DATETIME NOT NULL,
    InstPyAmount DECIMAL(18,2) NOT NULL,
    fkpmthID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPaymentMethods(pmthID),
    InstPyReceiptNo NVARCHAR(50) NULL UNIQUE,
    InstPyReferenceNo NVARCHAR(100) NULL,
    InstPyNotes NVARCHAR(500) NULL,
    InstPyDis BIT NOT NULL DEFAULT(0),
    InstPyUsrIns INT NULL,
    InstPyTimIns DATETIME NULL DEFAULT(GETDATE()),
    InstPyUsrUpd INT NULL,
    InstPyTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblInstallmentPayment_ScheduleID ON dbo.tblInstallmentPayment (fkInstSchID);
CREATE NONCLUSTERED INDEX IX_tblInstallmentPayment_CustomerID ON dbo.tblInstallmentPayment (fkCusID);
CREATE NONCLUSTERED INDEX IX_tblInstallmentPayment_PaymentDate ON dbo.tblInstallmentPayment (InstPyDate);
CREATE NONCLUSTERED INDEX IX_tblInstallmentPayment_PaymentMethodID ON dbo.tblInstallmentPayment (fkpmthID);
-- ================================================================================================
-- 📄 TABLE: tblSalesQuotation, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalesQuotation
(
    sqtID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (sqtID ASC),
    sqtNo NVARCHAR(50) NOT NULL UNIQUE,
    sqtDate DATETIME NOT NULL DEFAULT(GETDATE()),
    fkCurrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    fkstrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),
    fkCusTID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCustomerTypes(CusTID),
    sqtStatus TINYINT NOT NULL DEFAULT(0),
    sqtValidUntil DATE NULL,
    sqtSubTotal DECIMAL(18,4) NOT NULL DEFAULT(0),
    sqtDiscount DECIMAL(18,4) NOT NULL DEFAULT(0),
    sqtTax DECIMAL(18,4) NOT NULL DEFAULT(0),
    sqtTotal DECIMAL(18,4) NOT NULL DEFAULT(0),
    sqtNotes NVARCHAR(1000) NULL,
    sqtDis BIT NOT NULL DEFAULT(0),
    sqtUsrIns INT NULL,
    sqtTimIns DATETIME NULL DEFAULT(GETDATE()),
    sqtUsrUpd INT NULL,
    sqtTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblSalesQuotationDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalesQuotationDetail
(
    sqtdID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (sqtdID ASC),
    fksqtID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesQuotation(sqtID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkitmvrID INT NULL FOREIGN KEY REFERENCES dbo.tblItemVariant(itmvrID),
    sqtdDescription NVARCHAR(500) NULL,
    sqtdQuantity DECIMAL(18,6) NOT NULL CHECK(sqtdQuantity>0),
    sqtdUnitPrice DECIMAL(18,6) NOT NULL,
    sqtdDiscount DECIMAL(18,6) NOT NULL DEFAULT(0),
    sqtdTaxAmount DECIMAL(18,6) NOT NULL DEFAULT(0),
    sqtdTotal AS ((sqtdQuantity*sqtdUnitPrice)-sqtdDiscount+sqtdTaxAmount),
    sqtdDis BIT NOT NULL DEFAULT(0),
    sqtdUsrIns INT NULL,
    sqtdTimIns DATETIME NULL DEFAULT(GETDATE()),
    sqtdUsrUpd INT NULL,
    sqtdTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblSalesOrder, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalesOrder
(
    sorID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (sorID ASC),
    sorNo NVARCHAR(50) NOT NULL UNIQUE,
    sorDate DATETIME NOT NULL DEFAULT(GETDATE()),
    fkCusID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkStrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),
    fksqtdID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesQuotationDetail(sqtdID),
    sorOrderType TINYINT NOT NULL DEFAULT(1) CHECK(sorOrderType BETWEEN 1 AND 7) ,
    sorStatus TINYINT NOT NULL DEFAULT(0),
    sorSubTotal DECIMAL(18,4) NOT NULL DEFAULT(0),
    sorDiscount DECIMAL(18,4) NOT NULL DEFAULT(0),
    sorTax DECIMAL(18,4) NOT NULL DEFAULT(0),
    sorTotal DECIMAL(18,4) NOT NULL DEFAULT(0),
    sorNotes NVARCHAR(1000) NULL,
    sorDis BIT NOT NULL DEFAULT(0),
    sorUsrIns INT NULL,
    sorTimIns DATETIME NULL DEFAULT(GETDATE()),
    sorUsrUpd INT NULL,
    sorTimUpd DATETIME NULL DEFAULT(GETDATE()),
    fkpoTID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPOSTerminal(poTID),
    fkshfID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblShift(ShfID),
    fkrstID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblRestaurantTable(rstID),
    sorDeliveryFee DECIMAL(18,4) NOT NULL DEFAULT(0),
    sorAddress NVARCHAR(500) NULL,
    sorPhone NVARCHAR(30) NULL
);
CREATE INDEX IX_tblSalesOrder_Date ON dbo.tblSalesOrder(sorDate);
CREATE INDEX IX_tblSalesOrder_Customer ON dbo.tblSalesOrder(fkCusID,sorDate);
CREATE INDEX IX_tblSalesOrder_Store ON dbo.tblSalesOrder(fkStrID,sorDate);
CREATE INDEX IX_tblSalesOrder_Status ON dbo.tblSalesOrder(sorStatus);
CREATE INDEX IX_tblSalesOrder_Terminal ON dbo.tblSalesOrder(fkpoTID,fkshfID);
-- ================================================================================================
-- 📄 TABLE: tblSalesOrderDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalesOrderDetail
(
    sordID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (sordID ASC),
    fksorID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesOrder(sorID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkitmvrID INT NULL FOREIGN KEY REFERENCES dbo.tblItemVariant(itmvrID),
    sordDescription NVARCHAR(500) NULL,
    sordQuantity DECIMAL(18,6) NOT NULL CHECK(sordQuantity>0),
    sordDeliveredQty DECIMAL(18,6) NOT NULL DEFAULT(0),
    sordInvoicedQty DECIMAL(18,6) NOT NULL DEFAULT(0),
    sordUnitPrice DECIMAL(18,6) NOT NULL,
    sordDiscount DECIMAL(18,6) NOT NULL DEFAULT(0),
    sordTaxAmount DECIMAL(18,6) NOT NULL DEFAULT(0),
    sordTotal AS ((sordQuantity*sordUnitPrice)-sordDiscount+sordTaxAmount),
    sordNotes NVARCHAR(500) NULL,
    sordDis BIT NOT NULL DEFAULT(0),
    sordUsrIns INT NULL,
    sordTimIns DATETIME NULL DEFAULT(GETDATE()),
    sordUsrUpd INT NULL,
    sordTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblSalesOrderDetail_Order ON dbo.tblSalesOrderDetail(fksorID);
CREATE INDEX IX_tblSalesOrderDetail_Item ON dbo.tblSalesOrderDetail(fkItmID);
-- ================================================================================================
-- 📄 TABLE: tblDeliveryInvoice, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDeliveryInvoice(
    delInvID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED(delInvID ASC),
    delInvNo NVARCHAR(50) NOT NULL UNIQUE,
    fkComID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    fkBllID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesBillMain(BllID),
    fkCusID INT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkStrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkdlcmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDeliveryCompany(dlcmID),
    fksorID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesOrder(sorID),
    fkDrvID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDeliveryDriver(DrvID),
    fkEmpID INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkdlzID INT NULL FOREIGN KEY REFERENCES dbo.tblDeliveryZone(dlzID),
    delInvAddress NVARCHAR(500) NULL,
    delInvAssignedDate DATETIME NULL,
    delInvDeliveryDate DATETIME NOT NULL,
    delInvDeliveryFee DECIMAL(18,4) NOT NULL DEFAULT(0),
    delInvDeliveryCommission DECIMAL(18,4) NOT NULL DEFAULT(0),
    delInvAmount DECIMAL(18,2) NOT NULL,
    delInvStatus INT NULL DEFAULT(0),
    delInvNotes NVARCHAR(255) NULL,
    delInvDis BIT NOT NULL DEFAULT(0),
    delInvUsrIns INT NULL,
    delInvTimIns DATETIME NULL DEFAULT(GETDATE()),
    delInvUsrUpd INT NULL,
    delInvTimUpd DATETIME NULL DEFAULT(GETDATE()),
    fkDOCTID INT NULL FOREIGN KEY REFERENCES dbo.tblDOCType(DOCTID),
    fkDocID  INT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID)
);
CREATE INDEX IX_tblDeliveryInvoice_CompanyID ON dbo.tblDeliveryInvoice(fkComID);
CREATE INDEX IX_tblDeliveryInvoice_SalesBillID ON dbo.tblDeliveryInvoice(fkBllID);
CREATE INDEX IX_tblDeliveryInvoice_Status ON dbo.tblDeliveryInvoice(delInvStatus);
CREATE INDEX IX_tblDeliveryInvoice_Date ON dbo.tblDeliveryInvoice(delInvDeliveryDate);
-- ================================================================================================
-- 📄 TABLE: tblSalesDeliveryDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalesDeliveryDetail
(
    sdldID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED(sdldID ASC),
    fkdelInvID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDeliveryInvoice(delInvID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkitmvrID INT NULL FOREIGN KEY REFERENCES dbo.tblItemVariant(itmvrID),
    fkbatID INT NULL FOREIGN KEY REFERENCES dbo.tblItemBatch(batID),
    fkserID BIGINT NULL FOREIGN KEY REFERENCES dbo.tblItemSerial(serID),
    sdldQuantity DECIMAL(18,6) NOT NULL CHECK(sdldQuantity>0),
    sdldDis BIT NOT NULL DEFAULT(0),
    sdldUsrIns INT NULL,
    sdldTimIns DATETIME NULL DEFAULT(GETDATE()),
    sdldUsrUpd INT NULL,
    sdldTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblSalesReturn, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalesReturn
(
    srtID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (srtID ASC),
    srtNo NVARCHAR(50) NOT NULL UNIQUE,
    srtDate DATETIME NOT NULL DEFAULT(GETDATE()),
    fkBllID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesBillMain(BllID),
    fkCusID INT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkStrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    srtStatus TINYINT NOT NULL DEFAULT(0),
    srtSubTotal DECIMAL(18,4) NOT NULL DEFAULT(0),
    srtTax DECIMAL(18,4) NOT NULL DEFAULT(0),
    srtTotal DECIMAL(18,4) NOT NULL DEFAULT(0),
    srtReason NVARCHAR(500) NULL,
    srtDis BIT NOT NULL DEFAULT(0),
    srtUsrIns INT NULL,
    srtTimIns DATETIME NULL DEFAULT(GETDATE()),
    srtUsrUpd INT NULL,
    srtTimUpd DATETIME NULL DEFAULT(GETDATE())    
);
-- ================================================================================================
-- 📄 TABLE: tblSalesReturnDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalesReturnDetail
(
    srtdID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (srtdID ASC),
    fksrtID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesReturn(srtID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkitmvrID INT NULL FOREIGN KEY REFERENCES dbo.tblItemVariant(itmvrID),
    fkbatID INT NULL FOREIGN KEY REFERENCES dbo.tblItemBatch(batID),
    fkserID BIGINT NULL FOREIGN KEY REFERENCES dbo.tblItemSerial(serID),
    srtdQuantity DECIMAL(18,6) NOT NULL  CHECK(srtdQuantity>0),
    srtdUnitPrice DECIMAL(18,6) NOT NULL,
    srtdTaxAmount DECIMAL(18,6) NOT NULL DEFAULT(0),
    srtdTotal AS (srtdQuantity*srtdUnitPrice+srtdTaxAmount),
    srtdDis BIT NOT NULL DEFAULT(0),
    srtdUsrIns INT NULL,
    srtdTimIns DATETIME NULL DEFAULT(GETDATE()),
    srtdUsrUpd INT NULL,
    srtdTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblSalesCreditNote, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblSalesCreditNote
(
    scnID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (scnID ASC),
    scnNo NVARCHAR(50) NOT NULL UNIQUE,
    scnDate DATETIME NOT NULL DEFAULT(GETDATE()),
    fkCusID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkBllID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesBillMain(BllID),
    scnAmount DECIMAL(18,4) NOT NULL CHECK(scnAmount>=0),
    scnTaxAmount DECIMAL(18,4) NOT NULL DEFAULT(0),
    scnReason NVARCHAR(500) NULL,
    scnStatus TINYINT NOT NULL DEFAULT(0),
    scnDis BIT NOT NULL DEFAULT(0),
    scnUsrIns INT NULL,
    scnTimIns DATETIME NULL DEFAULT(GETDATE()),
    scnUsrUpd INT NULL,
    scnTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblPOSPayment, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPOSPayment
(
    pspID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY  CLUSTERED (pspID ASC),
    fkshfID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblShift(ShfID),
    fkDOCTID INT NULL FOREIGN KEY REFERENCES dbo.tblDOCType(DOCTID),
    fkDocID  INT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    fkpmthID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPaymentMethods(pmthID),
    pspAmount DECIMAL(18,4) NOT NULL CHECK(pspAmount>0),
    pspReferenceNo NVARCHAR(100) NULL,
    pspCardLast4 NVARCHAR(4) NULL,
    pspStatus TINYINT NOT NULL DEFAULT(0),
    pspDate DATETIME NOT NULL DEFAULT(GETDATE()),
    pspDis BIT NOT NULL DEFAULT(0),
    pspUsrIns INT NULL,
    pspTimIns DATETIME NULL DEFAULT(GETDATE()),
    pspUsrUpd INT NULL,
    pspTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblPOSCashMovement, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPOSCashMovement
(
    pcmID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY  CLUSTERED (pcmID ASC),
    fkshfID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblShift(ShfID),
    pcmType TINYINT NOT NULL CHECK(pcmType IN(1,2)),
    pcmAmount DECIMAL(18,4) NOT NULL CHECK(pcmAmount>0),
    pcmReason NVARCHAR(500) NULL,
    pcmDate DATETIME NOT NULL DEFAULT(GETDATE()),
    fkUsrId INT NULL FOREIGN KEY REFERENCES dbo.tblUser(UsrId),
    pcmDis BIT NOT NULL DEFAULT(0),
    pcmUsrIns INT NULL,
    pcmTimIns DATETIME NULL DEFAULT(GETDATE()),
    pcmUsrUpd INT NULL,
    pcmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblRestaurantReservation, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRestaurantReservation
(
    rsrID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rsrID ASC),
    rsrNo NVARCHAR(50) NOT NULL UNIQUE,
    fkStrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkrstID INT NULL FOREIGN KEY REFERENCES dbo.tblRestaurantTable(rstID),
    fkCusID INT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    rsrDate DATETIME NOT NULL,
    rsrEndDate DATETIME NULL,
    rsrGuests INT NOT NULL DEFAULT(1) CHECK(rsrGuests>0),
    rsrStatus TINYINT NOT NULL DEFAULT(0),
    rsrNotes NVARCHAR(500) NULL,
    rsrDis BIT NOT NULL DEFAULT(0),
    rsrUsrIns INT NULL,
    rsrTimIns DATETIME NULL DEFAULT(GETDATE()),
    rsrUsrUpd INT NULL,
    rsrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblDeliveryOrder, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDeliveryOrder
(
    dloID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (dloID ASC),
    fkDOCTID INT NULL FOREIGN KEY REFERENCES dbo.tblDOCType(DOCTID),
    fkDocID  INT NULL FOREIGN KEY REFERENCES dbo.tblDoc(DocID),
    fkStrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkCusID INT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkdlzID INT NULL FOREIGN KEY REFERENCES dbo.tblDeliveryZone(dlzID),
    fkdlcmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDeliveryCompany(dlcmID),
    fkBllId INT NULL FOREIGN KEY REFERENCES tblSalesBillMain(BllId),
    fkEmpID INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkDrvID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDeliveryDriver(DrvID),
    dloAddress NVARCHAR(500) NULL,
    dloPhone NVARCHAR(30) NULL,
    dloFee DECIMAL(18,4) NOT NULL DEFAULT(0),
    dloCommission DECIMAL(18,4) NOT NULL DEFAULT(0),
    dloStatus TINYINT NOT NULL DEFAULT(0),
    dloAssignedDate DATETIME NULL,
    dloDeliveredDate DATETIME NULL,
    dloCustomerNotes NVARCHAR(1000) NULL,
    dloPickedDate DATETIME NULL,
    dloDis BIT NOT NULL DEFAULT(0),
    dloUsrIns INT NULL,
    dloTimIns DATETIME NULL DEFAULT(GETDATE()),
    dloUsrUpd INT NULL,
    dloTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblRestaurantKitchen, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRestaurantKitchen
(
    rskID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rskID ASC),
    fkStrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    rskCode NVARCHAR(50) NOT NULL UNIQUE,
    rskNameAr NVARCHAR(150) NOT NULL,
    rskNameEn NVARCHAR(150) NULL,
    rskIsActive BIT NOT NULL CONSTRAINT DF_tblRestaurantKitchen_IsActive DEFAULT(1),
    rskDis BIT NOT NULL DEFAULT(0),
    rskUsrIns INT NULL,
    rskTimIns DATETIME NULL DEFAULT(GETDATE()),
    rskUsrUpd INT NULL,
    rskTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblRestaurantKitchen_StoreID ON dbo.tblRestaurantKitchen(fkStrId);
CREATE INDEX IX_tblRestaurantKitchen_IsActive ON dbo.tblRestaurantKitchen(rskIsActive);
-- ================================================================================================
-- 📄 TABLE: tblRestaurantKitchenOrder, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRestaurantKitchenOrder
(
    rskoID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rskoID ASC),
    rskoNo NVARCHAR(50) NOT NULL UNIQUE,
    fkrskID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblRestaurantKitchen(rskID),
    fksorID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesOrder(sorID),
    rskoStatus TINYINT NOT NULL DEFAULT(0) CHECK(rskoStatus IN(0,1,2,3,4,5)),
    rskoPriority TINYINT NOT NULL DEFAULT(0),
    rskoSentDate DATETIME NOT NULL DEFAULT(GETDATE()),
    rskoStartedDate DATETIME NULL,
    rskoReadyDate DATETIME NULL,
    rskoCompletedDate DATETIME NULL,
    rskoNotes NVARCHAR(500) NULL,
    rskoDis BIT NOT NULL DEFAULT(0),
    rskoUsrIns INT NULL,
    rskoTimIns DATETIME NULL DEFAULT(GETDATE()),
    rskoUsrUpd INT NULL,
    rskoTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblRestaurantKitchenOrder_KitchenID ON dbo.tblRestaurantKitchenOrder(fkrskID);
CREATE INDEX IX_tblRestaurantKitchenOrder_OrderID ON dbo.tblRestaurantKitchenOrder(fksorID);
CREATE INDEX IX_tblRestaurantKitchenOrder_Status ON dbo.tblRestaurantKitchenOrder(rskoStatus);
CREATE INDEX IX_tblRestaurantKitchenOrder_SentDate ON dbo.tblRestaurantKitchenOrder(rskoSentDate);
CREATE INDEX IX_tblRestaurantKitchenOrder_Kitchen_Status ON dbo.tblRestaurantKitchenOrder(fkrskID, rskoStatus);
-- ================================================================================================
-- 📄 TABLE: tblRestaurantKitchenOrderDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRestaurantKitchenOrderDetail
(
    rskodID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rskodID ASC),
    fkrskoID BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblRestaurantKitchenOrder(rskoID),
    fksorID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesOrder(sorID),
    rskodQuantity DECIMAL(18,6) NOT NULL  CHECK(rskodQuantity > 0),
    rskodStatus TINYINT NOT NULL DEFAULT(0) CHECK(rskodStatus IN(0,1,2,3,4)),
    rskodStartedDate DATETIME NULL,
    rskodReadyDate DATETIME NULL,
    rskodCompletedDate DATETIME NULL,
    rskodNotes NVARCHAR(500) NULL,
    rskodDis BIT NOT NULL DEFAULT(0),
    rskodUsrIns INT NULL,
    rskodTimIns DATETIME NULL DEFAULT(GETDATE()),
    rskodUsrUpd INT NULL,
    rskodTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblRestaurantKitchenOrderDetail_KitchenOrderID ON dbo.tblRestaurantKitchenOrderDetail(fksorID);
CREATE INDEX IX_tblRestaurantKitchenOrderDetail_OrderDetailID ON dbo.tblRestaurantKitchenOrderDetail(rskodID);
CREATE INDEX IX_tblRestaurantKitchenOrderDetail_Status ON dbo.tblRestaurantKitchenOrderDetail(rskodStatus);
CREATE INDEX IX_tblRestaurantKitchenOrderDetail_KitchenOrder_Status ON dbo.tblRestaurantKitchenOrderDetail(fkrskoID, rskodStatus);
-- ================================================================================================
-- 📄 TABLE: tblRestaurantWaiter, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRestaurantWaiter
(
    rswID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rswID ASC),
    fkempID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkStrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId) UNIQUE,
    rswCode NVARCHAR(50) NOT NULL UNIQUE,
    rswIsActive BIT NOT NULL DEFAULT(1),
    rswDis BIT NOT NULL DEFAULT(0),
    rswUsrIns INT NULL,
    rswTimIns DATETIME NULL DEFAULT(GETDATE()),
    rswUsrUpd INT NULL,
    rswTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblRestaurantWaiter_EmployeeID ON dbo.tblRestaurantWaiter(fkempID);
CREATE INDEX IX_tblRestaurantWaiter_StoreID ON dbo.tblRestaurantWaiter(fkStrID);
CREATE INDEX IX_tblRestaurantWaiter_IsActive ON dbo.tblRestaurantWaiter(rswIsActive);
-- ================================================================================================
-- 📄 TABLE: tblHotelProperty, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblHotelProperty
(
    htlID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (htlID ASC) ,
    fkStrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId) UNIQUE,
    htlCode NVARCHAR(50) NOT NULL UNIQUE,
    htlNameAr NVARCHAR(150) NOT NULL,
    htlNameEn NVARCHAR(150) NULL,
    htlStars TINYINT NULL,
    htlIsActive BIT NOT NULL DEFAULT(1),
    htlDis BIT NOT NULL DEFAULT(0),
    htlUsrIns INT NULL,
    htlTimIns DATETIME NULL DEFAULT(GETDATE()),
    htlUsrUpd INT NULL,
    htlTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblFloor, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblFloor(
	FlrID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (FlrID ASC),
	FlrNameAr nvarchar(150) NULL,
	FlrCode nvarchar(50) NULL,
	FlrNameEN nvarchar(150) NULL,
	FlrDis datetime NULL,
	FlrUsrIns int NULL,
	FlrTimIns datetime NULL,
	FlrUsrUpd int NULL,
	FlrTimUpd datetime NULL,
    FlrZtcConDis BIT NOT NULL DEFAULT(0),
    FlrZtcConUsrIns INT NULL,
    FlrZtcConTimIns DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblHouses, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblHouses(
	HusID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (HusID ASC),
	HusCode nvarchar(50) NULL,
	HusName nvarchar(50) NULL,
	fkFlrID int NULL FOREIGN KEY REFERENCES dbo.tblFloor(FlrID),
    HusDis BIT NOT NULL DEFAULT(0),
    HusUsrIns INT NULL,
    HusTimIns DATETIME NULL DEFAULT(GETDATE()),
    HusUsrUpd INT NULL,
    HusTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblHotelRoomType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblHotelRoomType
(
    hrtID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (hrtID ASC) ,
    fkhtlID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHotelProperty(htlID),
    hrtCode NVARCHAR(50) NOT NULL UNIQUE,
    hrtNameAr NVARCHAR(100) NOT NULL,
    hrtNameEn NVARCHAR(100) NULL,
    hrtCapacity INT NOT NULL DEFAULT(1),
    hrtPrice float NOT NULL,
    hrtIsActive BIT NOT NULL DEFAULT(1),
    hrtDis BIT NOT NULL DEFAULT(0),
    hrtUsrIns INT NULL,
    hrtTimIns DATETIME NULL DEFAULT(GETDATE()),
    hrtUsrUpd INT NULL,
    hrtTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblHotelRoom, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblHotelRoom
(
    hrmID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (hrmID ASC),
    fkhtlID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHotelProperty(htlID),
    fkhrtID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHotelRoomType(hrtID),
	fkFlrID int NULL FOREIGN KEY REFERENCES dbo.tblFloor(FlrID),
	hrmNameAr nvarchar(150) NULL,
	hrmNameEN nvarchar(150) NULL,
    hrmRoomNo NVARCHAR(50) NOT NULL UNIQUE,
    hrmprice float NULL,
    hrmStatus TINYINT NOT NULL DEFAULT(0),
    hrmIsActive BIT NOT NULL DEFAULT(1),
    hrmIsAvailable BIT NOT NULL DEFAULT(1),
    hrmDis BIT NOT NULL DEFAULT(0),
    hrmUsrIns INT NULL,
    hrmTimIns DATETIME NULL DEFAULT(GETDATE()),
    hrmUsrUpd INT NULL,
    hrmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblHotelRatePlan, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblHotelRatePlan
(
    hrpID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (hrpID ASC),
    fkhtlID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHotelProperty(htlID),
    fkhrtID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHotelRoomType(hrtID),
    hrpCode NVARCHAR(50) NOT NULL UNIQUE,
    hrpName NVARCHAR(150) NOT NULL,
    hrpRate DECIMAL(18,4) NOT NULL,
    hrpMealPlan NVARCHAR(50) NULL,
    hrpIsActive BIT NOT NULL DEFAULT(1),
    hrpDis BIT NOT NULL DEFAULT(0),
    hrpUsrIns INT NULL,
    hrpTimIns DATETIME NULL DEFAULT(GETDATE()),
    hrpUsrUpd INT NULL,
    hrpTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblHotelReservation, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblHotelReservation
(
    hrsID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (hrsID ASC),
    hrsNo NVARCHAR(50) NOT NULL UNIQUE,
    fkhtlID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHotelProperty(htlID),
    fkhrtID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHotelRoomType(hrtID),    
    fkCusID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkhrmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHotelRoom(hrmID),
    fkhrpID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHotelRatePlan(hrpID),
    hrsCheckIn DATETIME NOT NULL,
    hrsCheckOut DATETIME NOT NULL,
    hrsAdults INT NOT NULL DEFAULT(1),
    hrsChildren INT NOT NULL DEFAULT(0),
    hrsStatus TINYINT NOT NULL DEFAULT(0),
    hrsTotal DECIMAL(18,4) NOT NULL DEFAULT(0),
    hrsNotes NVARCHAR(1000) NULL,
    hrsDis BIT NOT NULL DEFAULT(0),
    hrsUsrIns INT NULL,
    hrsTimIns DATETIME NULL DEFAULT(GETDATE()),
    hrsUsrUpd INT NULL,
    hrsTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblHotelReservation_Dates CHECK(hrsCheckOut>hrsCheckIn)
);
-- ================================================================================================
-- 📄 TABLE: tblHotelFolio, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblHotelFolio
(
    hfoID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (hfoID ASC),
    fkhrsID BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblHotelReservation(hrsID),
    fkCusID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    hfoStatus TINYINT NOT NULL DEFAULT(0),
    hfoBalance DECIMAL(18,4) NOT NULL DEFAULT(0),
    hfoDis BIT NOT NULL DEFAULT(0),
    hfoUsrIns INT NULL,
    hfoTimIns DATETIME NULL DEFAULT(GETDATE()),
    hfoUsrUpd INT NULL,
    hfoTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblHotelFolioLine, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblHotelFolioLine
(
    hflID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (hflID ASC),
    fkhfoID BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblHotelFolio(hfoID),
    hflDate DATETIME NOT NULL DEFAULT(GETDATE()),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    hflDescription NVARCHAR(500) NOT NULL,
    hflQuantity DECIMAL(18,6) NOT NULL DEFAULT(1),
    hflUnitPrice DECIMAL(18,6) NOT NULL DEFAULT(0),
    hflTaxAmount DECIMAL(18,6) NOT NULL DEFAULT(0),
    hflTotal AS (hflQuantity*hflUnitPrice+hflTaxAmount),
    hflDis BIT NOT NULL DEFAULT(0),
    hflUsrIns INT NULL,
    hflTimIns DATETIME NULL DEFAULT(GETDATE()),
    hflUsrUpd INT NULL,
    hflTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📂 CRM MODULE
-- Author:		<Eng.Moamen Khedr>
-- Create date: <18/10/2026>
-- Description:	AYSERDB is the central database for the Ayser Integrated Business Management System, designed 
-- to support an integrated ERP + HIS + CRM platform.
-- The database provides the core data architecture for managing:
-- System Administration & Security
-- Sales, Purchasing and Inventory
-- Products, Items, Warehouses and Stock Transactions
-- Description:	AYSERDB is intended to be the master/core database architecture of the Ayser platform. 
-- The database structure will be developed in a modular manner, maintaining clear relationships between master data, 
-- transactional data, accounting data, healthcare data, and system/security data.
-- The initial database design will prioritize data integrity, scalability, maintainability, security, auditability, 
-- and modular expansion, while preserving the logical clarity of the existing SQL Server architecture during the transition
-- and redesign toward Oracle Database.
-- Database Name: AYSERDB
-- System: Ayser
-- Architecture: ERP + HIS + CRM
-- Database Role: Core / Master Database
-- ================================================================================================
-- 📄 TABLE: tblCRMLead, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCRMLead
(
    CRMLdID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CRMLdID ASC),
    fkComID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    CRMLdNo INT NOT NULL UNIQUE,
    CRMLdName NVARCHAR(150) NOT NULL,
    ComName NVARCHAR(150) NULL,
    CRMLdPhone NVARCHAR(30) NULL,
    CRMLdMobile NVARCHAR(30) NULL,
    CRMLdEmail NVARCHAR(150) NULL,
    CRMLdAddress NVARCHAR(300) NULL,
    CRMLdSource NVARCHAR(100) NULL,
    CRMLdStatus NVARCHAR(50) NOT NULL DEFAULT(N'New') CHECK (CRMLdStatus IN ( N'New', N'Contacted', N'Qualified', N'Unqualified', N'Converted', N'Lost' )),
    CRMLdRating TINYINT NULL,
    CRMLdExpectedValue DECIMAL(18,2) NULL,
    CRMLdExpectedCloseDate DATE NULL,
    fkUsrID INT NULL FOREIGN KEY REFERENCES dbo.tblUser(UsrID),
    fkCusID INT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    CRMLdNotes NVARCHAR(MAX) NULL,
    CRMLdDis BIT NOT NULL DEFAULT(0),
    CRMLdUsrIns INT NULL,
    CRMLdTimIns DATETIME NULL DEFAULT(GETDATE()),
    CRMLdUsrUpd INT NULL,
    CRMLdTimUpd DATETIME NULL DEFAULT(GETDATE())
);        
CREATE INDEX IX_tblCRMLead_CompanyID ON dbo.tblCRMLead(fkComID);
CREATE INDEX IX_tblCRMLead_Status ON dbo.tblCRMLead(CRMLdStatus);
CREATE INDEX IX_tblCRMLead_AssignedUser ON dbo.tblCRMLead(fkUsrID);
CREATE INDEX IX_tblCRMLead_Customer ON dbo.tblCRMLead(fkCusID);
CREATE INDEX IX_tblCRMLead_Phone ON dbo.tblCRMLead(CRMLdPhone);
CREATE INDEX IX_tblCRMLead_Email ON dbo.tblCRMLead(CRMLdEmail);
CREATE INDEX IX_tblCRMLead_ExpectedCloseDate ON dbo.tblCRMLead(CRMLdExpectedCloseDate);
-- ================================================================================================
-- 📄 TABLE: tblCRMOpportunity, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCRMOpportunity
(
    CRMOpID INT IDENTITY(1,1) NOT NULL  PRIMARY KEY CLUSTERED (CRMOpID ASC),
    fkComID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    CRMOpNo INT NOT NULL UNIQUE,
    CRMOpName NVARCHAR(200) NOT NULL,
    fkCusID INT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkCRMLdID INT NULL FOREIGN KEY REFERENCES dbo.tblCRMLead(CRMLdID),
    CRMOpStage NVARCHAR(50) NOT NULL DEFAULT(N'Qualification'),
    CRMOpProbability DECIMAL(5,2) NULL CHECK (CRMOpProbability >= 0 AND CRMOpProbability <= 100),
    CRMOpExpectedValue DECIMAL(18,2) NULL,
    CRMOpExpectedCloseDate DATE NULL,
    fkUsrID INT NULL FOREIGN KEY REFERENCES dbo.tblUser(UsrID),
    CRMOpDescription NVARCHAR(MAX) NULL,
    CRMOpIsWon BIT NOT NULL DEFAULT(0),
    CRMOpIsLost BIT NOT NULL DEFAULT(0),
    CRMOpLostReason NVARCHAR(500) NULL,
    CRMOpDis BIT NOT NULL DEFAULT(0),
    CRMOpUsrIns INT NULL,
    CRMOpTimIns DATETIME NULL DEFAULT(GETDATE()),
    CRMOpUsrUpd INT NULL,
    CRMOpTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblCRMOpportunity_Status
        CHECK
        (
            NOT (CRMOpIsWon = 1 AND CRMOpIsLost = 1)
        )
);
CREATE INDEX IX_tblCRMOpportunity_CompanyID ON dbo.tblCRMOpportunity(fkComID);
CREATE INDEX IX_tblCRMOpportunity_CustomerID ON dbo.tblCRMOpportunity(fkCusID);
CREATE INDEX IX_tblCRMOpportunity_LeadID ON dbo.tblCRMOpportunity(fkCRMLdID);
CREATE INDEX IX_tblCRMOpportunity_UserID ON dbo.tblCRMOpportunity(fkUsrID);
CREATE INDEX IX_tblCRMOpportunity_Stage ON dbo.tblCRMOpportunity(CRMOpStage);
CREATE INDEX IX_tblCRMOpportunity_CloseDate ON dbo.tblCRMOpportunity(CRMOpExpectedCloseDate);
-- ================================================================================================
-- 📄 TABLE: tblCRMActivity, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCRMActivity
(
    CRMActID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CRMActID ASC),
    fkComID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    fkCusID INT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkCRMLdID INT NULL FOREIGN KEY REFERENCES dbo.tblCRMLead(CRMLdID),
    fkCRMOpID INT NULL FOREIGN KEY REFERENCES dbo.tblCRMOpportunity(CRMOpID),
    CRMActType NVARCHAR(50) NOT NULL,
    CRMActSubject NVARCHAR(200) NOT NULL,
    CRMActDetails NVARCHAR(MAX) NULL,
    CRMActStartDateTime DATETIME NULL,
    CRMActEndDateTime DATETIME NULL,
    CRMActStatus NVARCHAR(30) NOT NULL DEFAULT(N'Open'),
    fkUsrID INT NULL FOREIGN KEY REFERENCES dbo.tblUser(UsrID),
    CRMActReminderDateTime DATETIME NULL,
    CRMActIsCompleted BIT NOT NULL DEFAULT(0),
    CRMActDis BIT NOT NULL DEFAULT(0),
    CRMActUsrIns INT NULL,
    CRMActTimIns DATETIME NULL DEFAULT(GETDATE()),
    CRMActUsrUpd INT NULL,
    CRMActTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblCRMActivity_CompanyID ON dbo.tblCRMActivity(fkComID);
CREATE INDEX IX_tblCRMActivity_CustomerID ON dbo.tblCRMActivity(fkCusID);
CREATE INDEX IX_tblCRMActivity_LeadID ON dbo.tblCRMActivity(fkCRMLdID);
CREATE INDEX IX_tblCRMActivity_OpportunityID ON dbo.tblCRMActivity(fkCRMOpID);
CREATE INDEX IX_tblCRMActivity_UserID ON dbo.tblCRMActivity(fkUsrID);
CREATE INDEX IX_tblCRMActivity_StartDateTime ON dbo.tblCRMActivity(CRMActStartDateTime);
CREATE INDEX IX_tblCRMActivity_Reminder ON dbo.tblCRMActivity(CRMActReminderDateTime);
CREATE INDEX IX_tblCRMActivity_Status ON dbo.tblCRMActivity(CRMActStatus);
-- ================================================================================================
-- 📄 TABLE: tblCRMCampaign, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCRMCampaign
(
    CRMCampID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CRMCampID ASC),
    fkComID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    CRMCampNo INT NOT NULL UNIQUE,
    CRMCampName NVARCHAR(200) NOT NULL,
    CRMCampType NVARCHAR(50) NULL,
    CRMCampStartDate DATE NULL,
    CRMCampEndDate DATE NULL,
    CRMCampBudgetAmount DECIMAL(18,2) NULL,
    CRMCampExpectedRevenue DECIMAL(18,2) NULL,
    CRMCampStatus NVARCHAR(30) NOT NULL DEFAULT(N'Planned'),
    CRMCampDescription NVARCHAR(MAX) NULL,
    CRMCampDis BIT NOT NULL DEFAULT(0),
    CRMCampUsrIns INT NULL,
    CRMCampTimIns DATETIME NULL DEFAULT(GETDATE()),
    CRMCampUsrUpd INT NULL,
    CRMCampTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblCRMCampaign_Dates
        CHECK
        (
            CRMCampEndDate IS NULL
            OR CRMCampStartDate IS NULL
            OR CRMCampEndDate >= CRMCampStartDate
        )
);
CREATE INDEX IX_tblCRMCampaign_CompanyID ON dbo.tblCRMCampaign(fkComID);
CREATE INDEX IX_tblCRMCampaign_Status ON dbo.tblCRMCampaign(CRMCampStatus);
CREATE INDEX IX_tblCRMCampaign_StartDate ON dbo.tblCRMCampaign(CRMCampStartDate);
CREATE INDEX IX_tblCRMCampaign_EndDate ON dbo.tblCRMCampaign(CRMCampEndDate);
-- ================================================================================================
-- 📄 TABLE: tblCRMCampaignMember, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCRMCampaignMember
(
    CRMCMemID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CRMCMemID ASC),
    fkCRMCampID INT NOT NULL,
    fkCusID INT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkCRMLdID INT NULL FOREIGN KEY REFERENCES dbo.tblCRMLead(CRMLdID),
    CRMCMemStatus NVARCHAR(30) NOT NULL DEFAULT(N'Added'),
    CRMCMemResponseStatus NVARCHAR(30) NULL,
    CRMCMemNotes NVARCHAR(500) NULL,
    CRMCMemDis BIT NOT NULL DEFAULT(0),
    CRMCMemUsrIns INT NULL,
    CRMCMemTimIns DATETIME NULL DEFAULT(GETDATE()),
    CRMCMemUsrUpd INT NULL,
    CRMCMemTimUpd DATETIME NULL DEFAULT(GETDATE()),    
    CONSTRAINT CK_tblCRMCampaignMember_Target
        CHECK
        (
            fkCusID IS NOT NULL
            OR fkCRMLdID IS NOT NULL
        )
);
CREATE UNIQUE INDEX UX_tblCRMCampaignMember_Customer ON dbo.tblCRMCampaignMember(fkCRMCampID, fkCusID) WHERE fkCusID IS NOT NULL;
CREATE UNIQUE INDEX UX_tblCRMCampaignMember_Lead ON dbo.tblCRMCampaignMember(fkCRMCampID, fkCRMLdID) WHERE fkCRMLdID IS NOT NULL;
CREATE INDEX IX_tblCRMCampaignMember_CampaignID ON dbo.tblCRMCampaignMember(fkCRMCampID);
CREATE INDEX IX_tblCRMCampaignMember_CustomerID ON dbo.tblCRMCampaignMember(fkCusID);
CREATE INDEX IX_tblCRMCampaignMember_LeadID ON dbo.tblCRMCampaignMember(fkCRMLdID);
-- ================================================================================================
-- 📄 TABLE: tblCRMCase, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCRMCase
(
    CaseID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CaseID ASC),
    fkComID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    CaseNo INT NOT NULL UNIQUE,
    fkCusID INT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkCusConID INT NULL FOREIGN KEY REFERENCES dbo.tblCustomerContacts(CusConID),
    CaseType NVARCHAR(50) NOT NULL,
    CaseSubject NVARCHAR(200) NOT NULL,
    CaseDescription NVARCHAR(MAX) NULL,
    CasePriority NVARCHAR(20) NOT NULL CONSTRAINT DF_tblCRMCase_Priority DEFAULT(N'Normal'),
    CaseStatus NVARCHAR(30) NOT NULL CONSTRAINT DF_tblCRMCase_Status DEFAULT(N'Open'),
    fkUsrID INT NULL FOREIGN KEY REFERENCES dbo.tblUser(UsrID),
    CaseOpenDate DATETIME NOT NULL CONSTRAINT DF_tblCRMCase_OpenDate DEFAULT(GETDATE()),
    CaseClosedDate DATETIME NULL,
    CaseResolution NVARCHAR(MAX) NULL,
    CaseDis BIT NOT NULL DEFAULT(0),
    CaseUsrIns INT NULL,
    CaseTimIns DATETIME NULL DEFAULT(GETDATE()),
    CaseUsrUpd INT NULL,
    CaseTimUpd DATETIME NULL DEFAULT(GETDATE()) 
);
CREATE INDEX IX_tblCRMCase_CompanyID ON dbo.tblCRMCase(fkComID);
CREATE INDEX IX_tblCRMCase_CustomerID ON dbo.tblCRMCase(fkCusID);
CREATE INDEX IX_tblCRMCase_ContactID ON dbo.tblCRMCase(fkCusConID);
CREATE INDEX IX_tblCRMCase_UserID ON dbo.tblCRMCase(fkUsrID);
CREATE INDEX IX_tblCRMCase_Status ON dbo.tblCRMCase(CaseStatus);
CREATE INDEX IX_tblCRMCase_Priority ON dbo.tblCRMCase(CasePriority);
CREATE INDEX IX_tblCRMCase_OpenDate  ON dbo.tblCRMCase(CaseOpenDate);
-- ================================================================================================
-- 📄 TABLE: tblCRMFollowUp, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCRMFollowUp
(
    CRMFID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CRMFID ASC),
    fkComID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCompany(ComID),
    fkCusID INT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkCRMLdID INT NULL FOREIGN KEY REFERENCES dbo.tblCRMLead(CRMLdID),
    fkCRMOpID INT NULL FOREIGN KEY REFERENCES dbo.tblCRMOpportunity(CRMOpID),
    fkCaseID INT NULL FOREIGN KEY REFERENCES dbo.tblCRMCase(CaseID),
    CRMFDate DATETIME NOT NULL,
    CRMFType NVARCHAR(50) NOT NULL,
    CRMFSubject NVARCHAR(200) NOT NULL,
    CRMFNotes NVARCHAR(MAX) NULL,
    fkUsrID INT NULL FOREIGN KEY REFERENCES dbo.tblUser(UsrID),
    CRMFStatus NVARCHAR(30) NOT NULL CONSTRAINT DF_tblCRMFollowUp_Status DEFAULT(N'Pending'),
    CRMFCompletedDate DATETIME NULL,
    CRMFDis BIT NOT NULL DEFAULT(0),
    CRMFUsrIns INT NULL,
    CRMFTimIns DATETIME NULL DEFAULT(GETDATE()),
    CRMFUsrUpd INT NULL,
    CRMFTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblCRMFollowUp_CompanyID  ON dbo.tblCRMFollowUp(fkComID);
CREATE INDEX IX_tblCRMFollowUp_CustomerID  ON dbo.tblCRMFollowUp(fkCusID);
CREATE INDEX IX_tblCRMFollowUp_LeadID  ON dbo.tblCRMFollowUp(fkCRMLdID);
CREATE INDEX IX_tblCRMFollowUp_OpportunityID ON dbo.tblCRMFollowUp(fkCRMOpID);
CREATE INDEX IX_tblCRMFollowUp_CaseID ON dbo.tblCRMFollowUp(fkCaseID);
CREATE INDEX IX_tblCRMFollowUp_UserID ON dbo.tblCRMFollowUp(fkUsrID);
CREATE INDEX IX_tblCRMFollowUp_Date ON dbo.tblCRMFollowUp(CRMFDate);
CREATE INDEX IX_tblCRMFollowUp_Status ON dbo.tblCRMFollowUp(CRMFStatus);
-- ================================================================================================
-- 📂 HIS MODULE
-- Author:		<Eng.Moamen Khedr>
-- Create date: <18/10/2026>
-- Description:	AYSERDB is the central database for the Ayser Integrated Business Management System, designed 
-- to support an integrated ERP + HIS + CRM platform.
-- The database provides the core data architecture for managing:
-- System Administration & Security
-- Sales, Purchasing and Inventory
-- Products, Items, Warehouses and Stock Transactions
-- Description:	AYSERDB is intended to be the master/core database architecture of the Ayser platform. 
-- The database structure will be developed in a modular manner, maintaining clear relationships between master data, 
-- transactional data, accounting data, healthcare data, and system/security data.
-- The initial database design will prioritize data integrity, scalability, maintainability, security, auditability, 
-- and modular expansion, while preserving the logical clarity of the existing SQL Server architecture during the transition
-- and redesign toward Oracle Database.
-- Database Name: AYSERDB
-- System: Ayser
-- Architecture: ERP + HIS + CRM
-- Database Role: Core / Master Database
-- ================================================================================================
-- 📄 TABLE: tblClinic, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblClinic (
    ClncID INT IDENTITY(1,1) PRIMARY KEY,
    ClncCodeAr NVARCHAR(50) NULL UNIQUE,
    ClncCodeEn NVARCHAR(50) NULL,
    ClncNameAr NVARCHAR(100) NOT NULL,
    ClncNameEn NVARCHAR(100) NULL,
    ClncFloorNo INT NULL,
    ClncRoomNo INT NULL,
    ClncTelephone NVARCHAR(50) NULL,
    ClncActive BIT DEFAULT 1,
    ClncDefaultDoctor NVARCHAR(50) NULL,
    fkshfID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblShift(ShfID),
    ExaminationTime INT NULL,
    ClncDis BIT NOT NULL DEFAULT(0),
    ClncUsrIns INT NULL,
    ClncTimIns DATETIME NULL DEFAULT(GETDATE()),
    ClncUsrUpd INT NULL ,
    ClncTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblClinicSetting, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblClinicSetting (
    ClnSetID INT IDENTITY(1,1) PRIMARY KEY,
    fkClncID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblClinic(ClncID),
    ClnSetFollowUpDuration INT NOT NULL,
    ClnSetFreeFollowUps INT NOT NULL,
    ClnSetCallingRepeate INT NULL,
    ClnSetIsWithAccountance BIT DEFAULT 1,
    ClnSetDis BIT NOT NULL DEFAULT(0),
    ClnSetUsrIns INT NULL,
    ClnSetTimIns DATETIME NULL DEFAULT(GETDATE()),
    ClnSetUsrUpd INT NULL,
    ClnSetTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblDoctor, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDoctor (
    drID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (drID ASC),
    drNameAr NVARCHAR(250) NOT NULL,
    drNameEn NVARCHAR(250) NULL,
    drBirthDay DATETIME NULL,
    drSexType INT NULL,
    drSpecification NVARCHAR(250) NULL,
    drPhone NVARCHAR(50) NULL,
    drPhoneTwo NVARCHAR(50) NULL,
    fkClncID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblClinic(ClncID),
    fkgrdID INT NULL FOREIGN KEY REFERENCES dbo.tblGrade(grdID),
    fkdptID INT NULL FOREIGN KEY REFERENCES dbo.tblDepartment(dptID),
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),             
    fkccnID INT NULL FOREIGN KEY REFERENCES dbo.tblCostcenter(ccnID),
    fkempID INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(EmpID),
    fkStrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkNatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblNationality(NatID),
    fkDiscountAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),             
    drDis BIT NOT NULL DEFAULT(0),
    drUsrIns INT NULL,
    drTimIns DATETIME NULL DEFAULT(GETDATE()),
    drUsrUpd INT NULL,
    drTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblDiagnosis, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDiagnosis
(
   dgnID               INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (dgnID ASC),
   dgnCode             NVARCHAR(30) NOT NULL UNIQUE,
   dgnName             NVARCHAR(300) NOT NULL,
   dgnNameAr           NVARCHAR(300) NULL,
   dgnCodeSystem       NVARCHAR(30) NOT NULL UNIQUE CHECK ( dgnCodeSystem IN ('ICD-10','ICD-10-CM','ICD-11','SNOMED-CT','LOCAL','OTHER') ),
   dgnVersion          NVARCHAR(30) NULL UNIQUE,
   dgnType             NVARCHAR(30) NOT NULL CHECK ( dgnType IN ('DISEASE','SYMPTOM','INJURY','EXTERNAL_CAUSE','OTHER') ),
   dgnParentID         INT NULL FOREIGN KEY REFERENCES dbo.tblDiagnosis(dgnID),
   dgnIsBillable       BIT NOT NULL DEFAULT (1),
   dgnIsActive         BIT NOT NULL DEFAULT (1),
   dgnCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
   dgnDis BIT NOT NULL DEFAULT(0),
   dgnUsrIns INT NULL,
   dgnTimIns DATETIME NULL DEFAULT(GETDATE()),
   dgnUsrUpd INT NULL,
   dgnTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblAppointment, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAppointment
(
    aptID               INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (aptID ASC),
    aptNumber           NVARCHAR(30) NOT NULL UNIQUE,
    fkpatID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(patID),
    fkDrID INT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(DrID),
    fkClncID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblClinic(ClncID),
    fkhprID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHISProvider(hprID),
    fkdptID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDepartment(dptID),
    aptDate             DATE NOT NULL,
    aptStartTime        TIME(0) NOT NULL,
    aptEndTime          TIME(0) NOT NULL,
    aptType             NVARCHAR(30) NOT NULL CHECK ( aptType IN ('NEW','FOLLOWUP','EMERGENCY','PROCEDURE','TELEMEDICINE','OTHER') ),
    aptStatus           NVARCHAR(30) NOT NULL DEFAULT ('SCHEDULED') CHECK ( aptStatus IN ( 'SCHEDULED','CONFIRMED','CHECKED_IN','IN_PROGRESS', 'COMPLETED','CANCELLED','NO_SHOW','RESCHEDULED' ) ),
    aptReason           NVARCHAR(500) NULL,
    aptNotes            NVARCHAR(1000) NULL,
    aptBookedAt         DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    aptCreatedBy        NVARCHAR(128) NULL,
    aptCancelledAt      DATETIME2(0) NULL,
    aptCancellationReason NVARCHAR(500) NULL,
    aptCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    aptDis BIT NOT NULL DEFAULT(0),
    aptUsrIns INT NULL,
    aptTimIns DATETIME NULL DEFAULT(GETDATE()),
    aptUsrUpd INT NULL,
    aptTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblHISAppointment_Time CHECK (aptEndTime > aptStartTime)
);
CREATE INDEX IX_tblAppointment_PatientDate ON dbo.tblAppointment(fkpatID, aptDate DESC);
CREATE INDEX IX_tblAppointment_ProviderDate ON dbo.tblAppointment(fkhprID, aptDate, aptStartTime) INCLUDE (aptStatus, fkpatID);
-- ================================================================================================
-- 📄 TABLE: tblAppointmentService, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAppointmentService(
    sbkID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (sbkID ASC),
    sbkNo NVARCHAR(50) NOT NULL UNIQUE,
    fkStrId INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrId),
    fkCusID INT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkaptID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAppointment(aptID),
    fkEmpId INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(empID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fksrvID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    sbkStartDate DATETIME NOT NULL,
    sbkEndDate DATETIME NULL,
    sbkStatus TINYINT NOT NULL DEFAULT(0),
    sbkNotes NVARCHAR(1000) NULL,
    sbkRuleDis BIT NOT NULL DEFAULT(0),
    sbkQuantity INT NULL,
    sbkPrice FLOAT NULL,
    sbkDiscount FLOAT NULL,
    sbkNet FLOAT NULL,
    sbkUsrIns INT NULL,
    sbkTimIns DATETIME NULL DEFAULT(GETDATE()),
    sbkUsrUpd INT NULL,
    sbkTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE NONCLUSTERED INDEX IX_tblAppointmentService_StoreID ON dbo.tblAppointmentService (fkStrId);
CREATE NONCLUSTERED INDEX IX_tblAppointmentService_CustomerID ON dbo.tblAppointmentService (fkCusID);
CREATE NONCLUSTERED INDEX IX_tblAppointmentService_EmployeeID ON dbo.tblAppointmentService (fkEmpId);
CREATE NONCLUSTERED INDEX IX_tblAppointmentService_ServiceItemID ON dbo.tblAppointmentService (fkItmID);
CREATE NONCLUSTERED INDEX IX_tblAppointmentService_StartDate ON dbo.tblAppointmentService (sbkStartDate);
CREATE NONCLUSTERED INDEX IX_tblAppointmentService_EndDate ON dbo.tblAppointmentService (sbkEndDate);
CREATE NONCLUSTERED INDEX IX_tblAppointmentService_Status ON dbo.tblAppointmentService (sbkStatus);
CREATE NONCLUSTERED INDEX IX_tblAppointmentService_Store_Date ON dbo.tblAppointmentService (fkStrId, sbkStartDate);
CREATE NONCLUSTERED INDEX IX_tblAppointmentService_Employee_Date ON dbo.tblAppointmentService (fkEmpId, sbkStartDate);
CREATE NONCLUSTERED INDEX IX_tblAppointmentService_Status_Date ON dbo.tblAppointmentService (sbkStatus, sbkStartDate);
-- ================================================================================================
-- 📄 TABLE: tblAppointmentConfirmation, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAppointmentConfirmation (
    AptConfID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (AptConfID ASC),
    fkaptID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAppointment(aptID),
    fkDrID INT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(DrID),
    AptConfDate DATETIME NULL,
    AptConfStatus NVARCHAR(50) NULL,
    AptConfDis BIT NOT NULL DEFAULT(0),
    AptConfUsrIns INT NULL,
    AptConfTimIns DATETIME NULL DEFAULT(GETDATE()),
    AptConfUsrUpd INT NULL,
    AptConfTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblEncounter, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEncounter
(
    encID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (encID ASC),
    encNumber           NVARCHAR(30) NOT NULL UNIQUE,
    fkpatID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tbLPatients(patID),
    fkhprID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHISProvider(hprID),
    fkdptID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDepartment(dptID),
    fkaptID             INT NULL  FOREIGN KEY REFERENCES dbo.tblAppointment(aptID),
    encType             NVARCHAR(20) NOT NULL CHECK (encType IN ('OPD','IPD','ER','DAYCARE','TELEMEDICINE','OTHER')),
    encStatus           NVARCHAR(30) NOT NULL DEFAULT ('OPEN') CHECK(encStatus IN('OPEN','IN_PROGRESS','PENDING_REVIEW','COMPLETED','CANCELLED','CLOSED')),
    encArrivalAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    encStartAt          DATETIME2(0) NULL,
    encEndAt            DATETIME2(0) NULL,
    encChiefComplaint   NVARCHAR(1000) NULL,
    encHistory          NVARCHAR(MAX) NULL,
    encExamination      NVARCHAR(MAX) NULL,
    encAssessment       NVARCHAR(MAX) NULL,
    encPlan             NVARCHAR(MAX) NULL,
    encIsConfidential   BIT NOT NULL  DEFAULT (0),
    encCreatedBy        NVARCHAR(128) NULL,
    encCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    encUpdatedAt        DATETIME2(0) NULL,
    encRowVersion       ROWVERSION NOT NULL,
    enctDis BIT NOT NULL DEFAULT(0),
    enctUsrIns INT NULL,
    enctTimIns DATETIME NULL DEFAULT(GETDATE()),
    enctUsrUpd INT NULL,
    enctTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblHISEncounter_Dates CHECK(encEndAt IS NULL OR encStartAt IS NULL OR encEndAt >= encStartAt)
);
CREATE INDEX IX_tblHISEncounter_PatientDate ON dbo.tblEncounter(fkpatID, encArrivalAt DESC) INCLUDE (encNumber, encType, encStatus);
CREATE INDEX IX_tblHISEncounter_ProviderDate ON dbo.tblEncounter(fkhprID, encArrivalAt DESC);
-- ================================================================================================
-- 📄 TABLE: tblConsultation, Script Date: 14/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblConsultation
(
    CnltID INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CnltID ASC),
    CnlNumber NVARCHAR(30) NOT NULL UNIQUE,
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkdrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(drID),
    fkClncID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblClinic(ClncID),
    fkencID BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblEncounter(encID),
    CnltDate DATETIME NOT NULL DEFAULT(GETDATE()),
    CnltType NVARCHAR(20) NULL DEFAULT ('INITIAL') CHECK (CnltType IN ('INITIAL','FOLLOWUP','SECOND_OPINION','TELEMEDICINE','OTHER')),
    ChiefComplaint NVARCHAR(500) NULL,
    CnltPresentIllness NVARCHAR(MAX) NULL,
    CnltClinicalExamination NVARCHAR(MAX) NULL,
    CnltDiagnosis NVARCHAR(MAX) NULL,
    CnltTreatmentPlan NVARCHAR(MAX) NULL,
    CnltNotes NVARCHAR(MAX) NULL,
    CnltStatus NVARCHAR(20) NOT NULL DEFAULT('DRAFT') CHECK (CnltStatus IN ('DRAFT','SIGNED','AMENDED','CANCELLED')),
    CnltSubjective       NVARCHAR(MAX) NULL,
    CnltObjective        NVARCHAR(MAX) NULL,
    CnltAssessment       NVARCHAR(MAX) NULL,
    CnltPlan             NVARCHAR(MAX) NULL,
    CnltFollowUpRequired BIT NOT NULL DEFAULT (0),
    CnltSignedBy         NVARCHAR(128) NULL,
    CnltSignedAt         DATETIME2(0) NULL,
    CnltCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    CnltDis BIT NOT NULL DEFAULT(0),
    CnltUsrIns INT NULL,
    CnltTimIns DATETIME NULL DEFAULT(GETDATE()),
    CnltUsrUpd INT NULL,
    CnltTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblHISConsultation_Signature CHECK((CnltStatus <> 'SIGNED' AND CnltSignedAt IS NULL) OR (CnltStatus = 'SIGNED' AND CnltSignedAt IS NOT NULL AND CnltSignedBy IS NOT NULL))
);
CREATE INDEX IX_tblHISConsultation_EncounterDate ON dbo.tblConsultation(fkencID, CnltDate DESC);
-- ================================================================================================
-- 📄 TABLE: tblFollowUp, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblFollowUp (
    fluID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (fluID ASC),
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkCnltID INT NULL FOREIGN KEY REFERENCES dbo.tblConsultation(CnltID),
    fkClncID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblClinic(ClncID),
    fkdrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(drID),
    fluDate DATETIME NOT NULL,
    fluIsFree BIT NOT NULL DEFAULT 1,
    fluNotes NVARCHAR(1000) NULL,
    fluNumber           NVARCHAR(30) NOT NULL UNIQUE,
    fkencID             BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblEncounter(encID),
    fkhprID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHISProvider(hprID),
    fluDueDate          DATETIME2(0) NOT NULL,
    fluReason           NVARCHAR(500) NULL,
    fluInstructions     NVARCHAR(MAX) NULL,
    fluStatus           NVARCHAR(20) NOT NULL DEFAULT ('PENDING') CHECK(fluStatus IN ('PENDING','SCHEDULED','COMPLETED','CANCELLED','MISSED')),
    fluCompletedAt      DATETIME2(0) NULL,
    fkFollowUpEncID     BIGINT NULL FOREIGN KEY REFERENCES dbo.tblEncounter(encID),
    fluCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    fluDis BIT NOT NULL DEFAULT(0),
    fluUsrIns INT NULL,
    fluTimIns DATETIME NULL DEFAULT(GETDATE()),
    fluUsrUpd INT NULL,
    fluTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblHISFollowUp_DueDate ON dbo.tblFollowUp(fluDueDate, fluStatus);
-- ================================================================================================
-- 📄 TABLE: tblFollowers, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblFollowers (
    FlwrID INT IDENTITY(1,1) PRIMARY KEY,
    fkFlwUpID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblFollowUp(fluID),
    fkdrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(drID),
    FlwrRole NVARCHAR(50) NULL,
    FlwrNotes NVARCHAR(255) NULL,
    FlwrDis BIT NOT NULL DEFAULT(0),
    FlwrUsrIns INT NULL,
    FlwrTimIns DATETIME NULL DEFAULT(GETDATE()),
    FlwrUsrUpd INT NULL,
    FlwrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblEncounterDiagnosis, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEncounterDiagnosis
(
    edgID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (edgID ASC),
    fkencID             BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblEncounter(encID),
    fkdgnID             INT NOT NULL   FOREIGN KEY REFERENCES dbo.tblDiagnosis(dgnID),
    edgRole             NVARCHAR(20) NOT NULL UNIQUE CHECK(edgRole IN ('PRIMARY','SECONDARY','ADMITTING','DISCHARGE','COMORBIDITY')),
    edgIsConfirmed      BIT NOT NULL CONSTRAINT DF_tblHISEncounterDiagnosis_Confirmed DEFAULT (1),
    edgClinicalNotes    NVARCHAR(1000) NULL,
    edgCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    edgDis BIT NOT NULL DEFAULT(0),
    edgUsrIns INT NULL,
    edgTimIns DATETIME NULL DEFAULT(GETDATE()),
    edgUsrUpd INT NULL,
    edgTimUpd DATETIME NULL DEFAULT(GETDATE())    
);
-- ================================================================================================
-- 📄 TABLE: tblVitalSign, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblVitalSign
(
    vtsID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (vtsID ASC),
    fkencID             BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblEncounter(encID),
    vtsRecordedAt       DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    vtsTemperatureC     DECIMAL(5,2) NULL,
    vtsPulseBpm         SMALLINT NULL,
    vtsRespRate         SMALLINT NULL,
    vtsSystolicBP       SMALLINT NULL,
    vtsDiastolicBP      SMALLINT NULL,
    vtsOxygenSaturation DECIMAL(5,2) NULL CHECK(vtsOxygenSaturation IS NULL OR vtsOxygenSaturation BETWEEN 0 AND 100),
    vtsHeightCm         DECIMAL(6,2) NULL CHECK(vtsHeightCm IS NULL OR vtsHeightCm > 0),
    vtsWeightKg         DECIMAL(7,2) NULL CHECK(vtsWeightKg IS NULL OR vtsWeightKg > 0),
    vtsBMI              DECIMAL(5,2) NULL,
    vtsBloodGlucose     DECIMAL(8,2) NULL,
    vtsPainScore        TINYINT NULL CHECK(vtsPainScore IS NULL OR vtsPainScore BETWEEN 0 AND 10),
    vtsNotes            NVARCHAR(1000) NULL,
    vtsRecordedBy       NVARCHAR(128) NULL,
    vtsDis BIT NOT NULL DEFAULT(0),
    vtsUsrIns INT NULL,
    vtsTimIns DATETIME NULL DEFAULT(GETDATE()),
    vtsUsrUpd INT NULL,
    vtsTimUpd DATETIME NULL DEFAULT(GETDATE()) 
);
CREATE INDEX IX_tblVitalSign_EncounterDate ON dbo.tblVitalSign(fkencID, vtsRecordedAt DESC);
-- ================================================================================================
-- 📄 TABLE: tblAllergy, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAllergy
(
    algID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (algID ASC),
    fkpatID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(patID),
    algSubstance        NVARCHAR(200) NOT NULL,
    algReaction         NVARCHAR(500) NULL,
    algSeverity         NVARCHAR(20) NULL CHECK (algSeverity IS NULL OR algSeverity IN ('MILD','MODERATE','SEVERE','UNKNOWN')),
    algStatus           NVARCHAR(20) NOT NULL DEFAULT ('ACTIVE') CHECK(algStatus IN ('ACTIVE','INACTIVE','RESOLVED','ENTERED_IN_ERROR')),
    algOnsetDate        DATE NULL,
    algVerifiedBy       NVARCHAR(128) NULL,
    algVerifiedAt       DATETIME2(0) NULL,
    algNotes            NVARCHAR(1000) NULL,
    algCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    algDis BIT NOT NULL DEFAULT(0),
    algUsrIns INT NULL,
    algTimIns DATETIME NULL DEFAULT(GETDATE()),
    algUsrUpd INT NULL,
    algTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblHISAllergy_PatientStatus ON dbo.tblAllergy(fkpatID, algStatus);
-- ================================================================================================
-- 📄 TABLE: tblEncounterService, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEncounterService
(
    ensID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ensID ASC),
    fkencID             BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblEncounter(encID),
    fkItmID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkhprID             INT NULL FOREIGN KEY REFERENCES dbo.tblHISProvider(hprID),
    ensOrderDate        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    ensQuantity         DECIMAL(18,4) NOT NULL DEFAULT (1) CHECK (ensQuantity > 0),
    ensUnitPrice        DECIMAL(19,4) NOT NULL CHECK (ensUnitPrice >= 0),
    ensDiscountAmount   DECIMAL(19,4) NOT NULL DEFAULT (0) CHECK (ensDiscountAmount >= 0),
    ensTaxRate          DECIMAL(7,4) NOT NULL DEFAULT (0) CHECK (ensTaxRate BETWEEN 0 AND 100),
    ensStatus           NVARCHAR(20) NOT NULL DEFAULT ('ORDERED') CHECK( ensStatus IN ('ORDERED','IN_PROGRESS','COMPLETED','CANCELLED','NOT_PERFORMED')),
    ensPerformedAt      DATETIME2(0) NULL,
    ensNotes            NVARCHAR(1000) NULL,
    ensCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    ensDis BIT NOT NULL DEFAULT(0),
    ensUsrIns INT NULL,
    ensTimIns DATETIME NULL DEFAULT(GETDATE()),
    ensUsrUpd INT NULL,
    ensTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tbLEncounterService_Encounter ON dbo.tblEncounterService(fkencID, ensStatus);
-- ================================================================================================
-- 📄 TABLE: tbPatientCoverage, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON
    
CREATE TABLE dbo.tbPatientCoverage
(
    covID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (covID ASC),
    fkpatID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(patID),
    fkpdlmID            INT NOT NULL FOREIGN KEY (fkpdlmID) REFERENCES dbo.tblPolicyDepartmentLimits(pdlmID),
    covMemberNo         NVARCHAR(100) NOT NULL,
    covPolicyNo         NVARCHAR(100) NULL,
    covClass            NVARCHAR(100) NULL,
    covRelation         NVARCHAR(20) NOT NULL DEFAULT ('SELF') CHECK(covRelation IN ('SELF','SPOUSE','CHILD','PARENT','DEPENDENT','OTHER')),
    covEffectiveFrom    DATE NOT NULL,
    covEffectiveTo      DATE NULL,
    covIsPrimary        BIT NOT NULL DEFAULT (1),
    covStatus           NVARCHAR(20) NOT NULL DEFAULT ('ACTIVE') CHECK(covStatus IN ('ACTIVE','INACTIVE','EXPIRED','SUSPENDED','CANCELLED')),
    covCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    covDis BIT NOT NULL DEFAULT(0),
    covUsrIns INT NULL,
    covTimIns DATETIME NULL DEFAULT(GETDATE()),
    covUsrUpd INT NULL,
    covTimUpd DATETIME NULL DEFAULT(GETDATE()), 
    CONSTRAINT CK_tblPatientCoverage_Dates CHECK( covEffectiveTo IS NULL OR covEffectiveTo >= covEffectiveFrom)
);
CREATE INDEX IX_tblPatientCoverage_Patient ON dbo.tbPatientCoverage(fkpatID, covStatus, covIsPrimary);
-- ================================================================================================
-- 📄 TABLE: tblRCMFeeSchedule, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRCMFeeSchedule
(
    feeID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (feeID ASC),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkpayID INT NULL FOREIGN KEY REFERENCES dbo.tblRCMPayer(payID),
    fkpdlmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPolicyDepartmentLimits(pdlmID),
    feeCode NVARCHAR(40) NOT NULL,
    feeAmount DECIMAL(19,4) NOT NULL CHECK (feeAmount >= 0),
    feeEffectiveFrom DATE NOT NULL,
    feeEffectiveTo DATE NULL,
    feeIsActive BIT NOT NULL CONSTRAINT DF_tblRCMFeeSchedule_IsActive DEFAULT (1),
    feeCreatedAt DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    feeDis BIT NOT NULL DEFAULT(0),
    feeUsrIns INT NULL,
    feeTimIns DATETIME NULL DEFAULT(GETDATE()),
    feeUsrUpd INT NULL,
    feeTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblRCMFeeSchedule_Dates CHECK (feeEffectiveTo IS NULL OR feeEffectiveTo >= feeEffectiveFrom)
);
CREATE INDEX IX_tblRCMFeeSchedule_ServiceDate ON dbo.tblRCMFeeSchedule(fkItmID, feeEffectiveFrom, feeEffectiveTo) INCLUDE (fkpayID, fkpdlmID, feeAmount, feeIsActive);
-- ================================================================================================
-- 📄 TABLE: tblRCMAuthorization, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRCMAuthorization
(
        autID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (autID ASC),
        autNumber           NVARCHAR(50) NOT NULL UNIQUE,
        fkencID             BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblEncounter(encID),
        fkcovID             BIGINT NULL FOREIGN KEY REFERENCES dbo.tbPatientCoverage(covID),
        fkpayID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblRCMPayer(payID),
        autRequestedAt      DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
        autApprovedAt       DATETIME2(0) NULL ,
        autValidTo          DATE NULL,
        autRequestedAmount  DECIMAL(19,4) NOT NULL DEFAULT (0) CHECK (autRequestedAmount >= 0),
        autApprovedAmount   DECIMAL(19,4) NOT NULL DEFAULT (0) CHECK (autApprovedAmount >= 0),
        autStatus           NVARCHAR(20) NOT NULL DEFAULT ('PENDING') CHECK( autStatus IN ('PENDING','APPROVED','PARTIALLY_APPROVED','REJECTED','EXPIRED','CANCELLED')),
        autReason           NVARCHAR(1000) NULL,
        autCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
        autDis BIT NOT NULL DEFAULT(0),
        autUsrIns INT NULL,
        autTimIns DATETIME NULL DEFAULT(GETDATE()),
        autUsrUpd INT NULL,
        autTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblRCMCharge, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRCMCharge
(
    chgID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (chgID ASC),
    chgNumber           NVARCHAR(40) NOT NULL UNIQUE,
    fkencID             BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblEncounter(encID),
    fkpatID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(patID),
    fkensID             BIGINT NULL FOREIGN KEY REFERENCES dbo.tblEncounterService(ensID),
    fkItmID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkcovID             BIGINT NULL FOREIGN KEY REFERENCES dbo.tbPatientCoverage(covID),
    fkpayID             INT NULL FOREIGN KEY REFERENCES dbo.tblRCMPayer(payID),
    chgDate             DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    chgQuantity         DECIMAL(18,4) NOT NULL CHECK (chgQuantity > 0),
    chgUnitPrice        DECIMAL(19,4) NOT NULL,
    chgGrossAmount      DECIMAL(19,4) NOT NULL,
    chgDiscountAmount   DECIMAL(19,4) NOT NULL DEFAULT (0),
    chgTaxRate          DECIMAL(7,4) NOT NULL  DEFAULT (0)  CHECK (chgTaxRate BETWEEN 0 AND 100),
    chgTaxAmount        DECIMAL(19,4) NOT NULL DEFAULT (0),
    chgNetAmount        DECIMAL(19,4) NOT NULL,
    chgPatientAmount    DECIMAL(19,4) NOT NULL DEFAULT (0),
    chgPayerAmount      DECIMAL(19,4) NOT NULL DEFAULT (0),
    chgStatus           NVARCHAR(20) NOT NULL DEFAULT ('PENDING') CHECK (chgStatus IN ('PENDING','READY','CLAIMED','PARTIALLY_PAID','PAID','DENIED','VOID')),
    chgDescription      NVARCHAR(500) NULL,
    chgCreatedBy        NVARCHAR(128) NULL,
    chgCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    chgDis BIT NOT NULL DEFAULT(0),
    chgUsrIns INT NULL,
    chgTimIns DATETIME NULL DEFAULT(GETDATE()),
    chgUsrUpd INT NULL,
    chgTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblRCMCharge_Amounts CHECK
    (
        chgUnitPrice >= 0
        AND chgGrossAmount >= 0
        AND chgDiscountAmount >= 0
        AND chgTaxAmount >= 0
        AND chgNetAmount >= 0
        AND chgPatientAmount >= 0
        AND chgPayerAmount >= 0
    )
);
CREATE INDEX IX_tblRCMCharge_Encounter ON dbo.tblRCMCharge(fkencID, chgStatus);
CREATE INDEX IX_tblRCMCharge_PatientDate ON dbo.tblRCMCharge(fkpatID, chgDate DESC);
-- ================================================================================================
-- 📄 TABLE: tblRCMInvoice, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRCMInvoice
(
    invID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (invID ASC),
    invNumber           NVARCHAR(40) NOT NULL UNIQUE,
    fkpatID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(patID),
    fkencID             BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblEncounter(encID),
    invDate             DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    invDueDate          DATE NULL,
    invCurrencyCode     CHAR(3) NOT NULL DEFAULT ('SAR'),
    invGrossAmount      DECIMAL(19,4) NOT NULL DEFAULT (0),
    invDiscountAmount   DECIMAL(19,4) NOT NULL DEFAULT (0),
    invTaxAmount        DECIMAL(19,4) NOT NULL DEFAULT (0),
    invNetAmount        DECIMAL(19,4) NOT NULL DEFAULT (0),
    invPaidAmount       DECIMAL(19,4) NOT NULL DEFAULT (0),
    invBalance          DECIMAL(19,4) NOT NULL DEFAULT (0),
    invStatus           NVARCHAR(20) NOT NULL DEFAULT ('DRAFT') CHECK(invStatus IN ('DRAFT','POSTED','PARTIALLY_PAID','PAID','CANCELLED','CREDITED')),
    invNotes            NVARCHAR(1000) NULL,
    invCreatedBy        NVARCHAR(128) NULL,
    invCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    invDis BIT NOT NULL DEFAULT(0),
    invUsrIns INT NULL,
    invTimIns DATETIME NULL DEFAULT(GETDATE()),
    invUsrUpd INT NULL,
    invTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblRCMInvoice_Amounts CHECK
    (
      invGrossAmount >= 0 AND invDiscountAmount >= 0
      AND invTaxAmount >= 0 AND invNetAmount >= 0
      AND invPaidAmount >= 0 AND invBalance >= 0
    )     
);
-- ================================================================================================
-- 📄 TABLE: tblRCMInvoiceDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRCMInvoiceDetail
(
    ivdID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ivdID ASC),
    fkinvID             BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblRCMInvoice(invID),
    fkchgID             BIGINT NULL FOREIGN KEY REFERENCES dbo.tblRCMCharge(chgID),
    fkItmID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    ivdDescription      NVARCHAR(500) NOT NULL,
    ivdQuantity         DECIMAL(18,4) NOT NULL CHECK (ivdQuantity > 0),
    ivdUnitPrice        DECIMAL(19,4) NOT NULL,
    ivdGrossAmount      DECIMAL(19,4) NOT NULL,
    ivdDiscountAmount   DECIMAL(19,4) NOT NULL DEFAULT (0) ,
    ivdTaxRate          DECIMAL(7,4) NOT NULL DEFAULT (0) CHECK (ivdTaxRate BETWEEN 0 AND 100),
    ivdTaxAmount        DECIMAL(19,4) NOT NULL DEFAULT (0),
    ivdNetAmount        DECIMAL(19,4) NOT NULL,
    ivdDis BIT NOT NULL DEFAULT(0),
    ivdUsrIns INT NULL,
    ivdTimIns DATETIME NULL DEFAULT(GETDATE()),
    ivdUsrUpd INT NULL,
    ivdTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblRCMInvoiceDetail_Amounts CHECK
    (
        ivdUnitPrice >= 0 AND ivdGrossAmount >= 0
        AND ivdDiscountAmount >= 0 AND ivdTaxAmount >= 0
        AND ivdNetAmount >= 0
    )
);
CREATE INDEX IX_tblRCMInvoiceDetail_Invoice ON dbo.tblRCMInvoiceDetail(fkinvID);
-- ================================================================================================
-- 📄 TABLE: tblRCMClaim, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRCMClaim
(
    clmID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (clmID ASC),
    clmNumber           NVARCHAR(50) NOT NULL UNIQUE,
    fkencID             BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblEncounter(encID),
    fkpatID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(patID),
    fkcovID             BIGINT NULL FOREIGN KEY REFERENCES dbo.tbPatientCoverage(covID),
    fkpayID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblRCMPayer(payID),
    fkautID             BIGINT NULL FOREIGN KEY REFERENCES dbo.tblRCMAuthorization(autID),
    clmType             NVARCHAR(20) NOT NULL DEFAULT ('ORIGINAL') CHECK(clmType IN ('ORIGINAL','CORRECTED','REPLACEMENT','VOID')),
    clmSubmissionDate   DATETIME2(0) NULL,
    clmServiceFrom      DATE NOT NULL,
    clmServiceTo        DATE NOT NULL,
    clmCurrencyCode     CHAR(3) NOT NULL DEFAULT ('SAR'),
    clmGrossAmount      DECIMAL(19,4) NOT NULL DEFAULT (0),
    clmDiscountAmount   DECIMAL(19,4) NOT NULL DEFAULT (0),
    clmTaxAmount        DECIMAL(19,4) NOT NULL DEFAULT (0),
    clmNetAmount        DECIMAL(19,4) NOT NULL DEFAULT (0),
    clmPatientShare     DECIMAL(19,4) NOT NULL DEFAULT (0),
    clmPayerRequested   DECIMAL(19,4) NOT NULL DEFAULT (0),
    clmApprovedAmount   DECIMAL(19,4) NOT NULL DEFAULT (0),
    clmPaidAmount       DECIMAL(19,4) NOT NULL DEFAULT (0),
    clmStatus           NVARCHAR(30) NOT NULL DEFAULT ('DRAFT') CHECK(clmStatus IN('DRAFT','READY','SUBMITTED','ACKNOWLEDGED','IN_REVIEW','PARTIALLY_APPROVED','APPROVED','PARTIALLY_PAID','PAID','DENIED','REJECTED','RESUBMITTED','CANCELLED','VOID')),
    clmExternalRef      NVARCHAR(100) NULL,
    clmRejectionReason  NVARCHAR(1000) NULL,
    clmNotes            NVARCHAR(MAX) NULL,
    clmCreatedBy        NVARCHAR(128) NULL,
    clmCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    clmUpdatedAt        DATETIME2(0) NULL,
    clmRowVersion       ROWVERSION NOT NULL,
    clmDis BIT NOT NULL DEFAULT(0),
    clmUsrIns INT NULL,
    clmTimIns DATETIME NULL DEFAULT(GETDATE()),
    clmUsrUpd INT NULL,
    clmTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblRCMClaim_Dates CHECK (clmServiceTo >= clmServiceFrom),
    CONSTRAINT CK_tblRCMClaim_Amounts CHECK
    (
        clmGrossAmount >= 0 AND clmDiscountAmount >= 0
        AND clmTaxAmount >= 0 AND clmNetAmount >= 0
        AND clmPatientShare >= 0 AND clmPayerRequested >= 0
        AND clmApprovedAmount >= 0 AND clmPaidAmount >= 0
    )
);
CREATE INDEX IX_tblRCMClaim_PayerStatusDate ON dbo.tblRCMClaim(fkpayID, clmStatus, clmSubmissionDate DESC);
CREATE INDEX IX_tblRCMClaim_PatientDate ON dbo.tblRCMClaim(fkpatID, clmCreatedAt DESC);
-- ================================================================================================
-- 📄 TABLE: tblRCMClaimDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRCMClaimDetail
(
    cldID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (cldID ASC),
    fkclmID             BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblRCMClaim(clmID),
    fkchgID             BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblRCMCharge(chgID),
    fkItmID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkdgnID             INT NULL FOREIGN KEY REFERENCES dbo.tblDiagnosis(dgnID),
    cldLineNo           INT NOT NULL UNIQUE CHECK (cldLineNo > 0),
    cldServiceCode      NVARCHAR(40) NOT NULL,
    cldDescription      NVARCHAR(500) NOT NULL,
    cldServiceDate      DATE NOT NULL,
    cldQuantity         DECIMAL(18,4) NOT NULL CHECK (cldQuantity > 0),
    cldUnitPrice        DECIMAL(19,4) NOT NULL,
    cldGrossAmount      DECIMAL(19,4) NOT NULL,
    cldDiscountAmount   DECIMAL(19,4) NOT NULL DEFAULT (0),
    cldTaxAmount        DECIMAL(19,4) NOT NULL DEFAULT (0),
    cldNetAmount        DECIMAL(19,4) NOT NULL,
    cldPatientShare     DECIMAL(19,4) NOT NULL DEFAULT (0),
    cldRequestedAmount  DECIMAL(19,4) NOT NULL,
    cldApprovedAmount   DECIMAL(19,4) NOT NULL DEFAULT (0),
    cldPaidAmount       DECIMAL(19,4) NOT NULL DEFAULT (0),
    cldDis BIT NOT NULL DEFAULT(0),
    cldUsrIns INT NULL,
    cldTimIns DATETIME NULL DEFAULT(GETDATE()),
    cldUsrUpd INT NULL,
    cldTimUpd DATETIME NULL DEFAULT(GETDATE()),
    cldStatus           NVARCHAR(20) NOT NULL DEFAULT ('SUBMITTED') CHECK(cldStatus IN ('SUBMITTED','APPROVED','PARTIALLY_APPROVED','DENIED','PAID','VOID')),
    CONSTRAINT UQ_tblRCMClaimDetail_Line UNIQUE (fkclmID, cldLineNo),
    CONSTRAINT UQ_tblRCMClaimDetail_Charge UNIQUE (fkclmID, fkchgID),
    CONSTRAINT CK_tblRCMClaimDetail_Amounts CHECK
    (
        cldUnitPrice >= 0 AND cldGrossAmount >= 0
        AND cldDiscountAmount >= 0 AND cldTaxAmount >= 0
        AND cldNetAmount >= 0 AND cldPatientShare >= 0
        AND cldRequestedAmount >= 0 AND cldApprovedAmount >= 0
        AND cldPaidAmount >= 0
    )   
);
CREATE INDEX IX_tblRCMClaimDetail_Claim ON dbo.tblRCMClaimDetail(fkclmID, cldLineNo);
-- ================================================================================================
-- 📄 TABLE: tblRCMDenial, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRCMDenial
(
    denID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (denID ASC),
    fkclmID             BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblRCMClaim(clmID),
    fkcldID             BIGINT NULL FOREIGN KEY REFERENCES dbo.tblRCMClaimDetail(cldID),
    denCode             NVARCHAR(50) NULL,
    denCategory         NVARCHAR(50) NOT NULL,
    denReason           NVARCHAR(1000) NOT NULL,
    denAmount           DECIMAL(19,4) NOT NULL CHECK (denAmount >= 0),
    denDate             DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    denStatus           NVARCHAR(20) NOT NULL DEFAULT ('OPEN') CHECK (denStatus IN ('OPEN','UNDER_REVIEW','APPEALED','PARTIALLY_OVERTURNED','OVERTURNED','UPHELD','CLOSED')),
    denAppealDeadline   DATE NULL,
    denAppealDate       DATETIME2(0) NULL,
    denResolution       NVARCHAR(1000) NULL,
    denResolvedAt       DATETIME2(0) NULL,
    denCreatedBy        NVARCHAR(128) NULL,
    denDis BIT NOT NULL DEFAULT(0),
    denUsrIns INT NULL,
    denTimIns DATETIME NULL DEFAULT(GETDATE()),
    denUsrUpd INT NULL,
    denTimUpd DATETIME NULL DEFAULT(GETDATE())   
);
CREATE INDEX IX_tblRCMDenial_StatusDate ON dbo.tblRCMDenial(denStatus, denDate DESC);
-- ================================================================================================
-- 📄 TABLE: tblRCMPayment, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRCMPayment
(
    rcpID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rcpID ASC),
    rcpNumber           NVARCHAR(40) NOT NULL UNIQUE,
    fkpatID             INT NULL FOREIGN KEY REFERENCES dbo.tblPatients(patID),
    fkpayID             INT NULL FOREIGN KEY (fkpayID) REFERENCES dbo.tblRCMPayer(payID),
    rcpDate             DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    rcpType             NVARCHAR(20) NOT NULL CHECK (rcpType IN ('PATIENT','INSURANCE','CORPORATE','REFUND','ADJUSTMENT')),
    rcpMethod           NVARCHAR(30) NOT NULL CHECK (rcpMethod IN ('CASH','CARD','BANK_TRANSFER','CHEQUE','ONLINE','CREDIT','OTHER')),
    rcpReferenceNo      NVARCHAR(100) NULL,
    rcpCurrencyCode     CHAR(3) NOT NULL DEFAULT ('SAR'),
    rcpAmount           DECIMAL(19,4) NOT NULL,
    rcpUnallocatedAmount DECIMAL(19,4) NOT NULL,
    rcpStatus           NVARCHAR(20) NOT NULL DEFAULT ('POSTED') CHECK(rcpStatus IN ('DRAFT','POSTED','PARTIALLY_ALLOCATED','ALLOCATED','VOID','REFUNDED')),
    rcpNotes            NVARCHAR(1000) NULL,
    rcpReceivedBy       NVARCHAR(128) NULL,
    rcpCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    rcpDis BIT NOT NULL DEFAULT(0),
    rcpUsrIns INT NULL,
    rcpTimIns DATETIME NULL DEFAULT(GETDATE()),
    rcpUsrUpd INT NULL,
    rcpTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblRCMPayment_Amount CHECK
    (
        rcpAmount >= 0 AND rcpUnallocatedAmount >= 0
        AND rcpUnallocatedAmount <= rcpAmount
    ),

);
CREATE INDEX IX_tblRCMPayment_PatientDate ON dbo.tblRCMPayment(fkpatID, rcpDate DESC);
CREATE INDEX IX_tblRCMPayment_PayerDate ON dbo.tblRCMPayment(fkpayID, rcpDate DESC);
-- ================================================================================================
-- 📄 TABLE: tblRCMPaymentAllocation, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRCMPaymentAllocation
(
    rpaID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rpaID ASC),
    fkrcpID BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblRCMPayment(rcpID),
    fkinvID BIGINT NULL FOREIGN KEY REFERENCES dbo.tblRCMInvoice(invID),
    fkclmID BIGINT NULL FOREIGN KEY REFERENCES dbo.tblRCMClaim(clmID),
    rpaAmount DECIMAL(19,4) NOT NULL CHECK (rpaAmount > 0),
    rpaAllocatedAt DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    rpaNotes NVARCHAR(500) NULL,
    rpaCreatedBy NVARCHAR(128) NULL,
    rpaDis BIT NOT NULL DEFAULT(0),
    rpaUsrIns INT NULL,
    rpaTimIns DATETIME NULL DEFAULT(GETDATE()),
    rpaUsrUpd INT NULL,
    rpaTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblRCMPaymentAllocation_Target CHECK (fkinvID IS NOT NULL OR fkclmID IS NOT NULL)
);
CREATE INDEX IX_tblRCMPaymentAllocation_Payment ON dbo.tblRCMPaymentAllocation(fkrcpID);
CREATE INDEX IX_tblRCMPaymentAllocation_Invoice ON dbo.tblRCMPaymentAllocation(fkinvID) WHERE fkinvID IS NOT NULL;
CREATE INDEX IX_tblRCMPaymentAllocation_Claim ON dbo.tblRCMPaymentAllocation(fkclmID) WHERE fkclmID IS NOT NULL;
-- ================================================================================================
-- 📄 TABLE: tblRCMAdjustment, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRCMAdjustment
(
    adjID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (adjID ASC),
    adjNumber           NVARCHAR(40) NOT NULL UNIQUE,
    fkpatID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(patID),
    fkinvID             BIGINT NULL  FOREIGN KEY REFERENCES dbo.tblRCMInvoice(invID) CHECK(fkinvID IS NOT NULL),
    fkclmID             BIGINT NULL FOREIGN KEY REFERENCES dbo.tblRCMClaim(clmID) CHECK(fkclmID IS NOT NULL),
    adjType             NVARCHAR(30) NOT NULL CHECK (adjType IN ('DISCOUNT','WRITE_OFF','CREDIT','DEBIT','BAD_DEBT','REFUND','OTHER')),
    adjAmount           DECIMAL(19,4) NOT NULL CHECK (adjAmount > 0),
    adjReason           NVARCHAR(1000) NOT NULL,
    adjDate             DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    adjStatus           NVARCHAR(20) NOT NULL DEFAULT ('DRAFT') CHECK (adjStatus IN ('DRAFT','PENDING_APPROVAL','APPROVED','POSTED','REJECTED','VOID')),
    adjApprovedBy       NVARCHAR(128) NULL,
    adjApprovedAt       DATETIME2(0) NULL,
    adjCreatedBy        NVARCHAR(128) NULL,
    adjCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    adjDis BIT NOT NULL DEFAULT(0),
    adjUsrIns INT NULL,
    adjTimIns DATETIME NULL DEFAULT(GETDATE()),
    adjUsrUpd INT NULL,
    adjTimUpd DATETIME NULL DEFAULT(GETDATE())
    );
-- ================================================================================================
-- 📄 TABLE: tblAdmission, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAdmission
(
    admID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (admID ASC),
    admNumber           NVARCHAR(40) NOT NULL UNIQUE,
    fkencID             BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblEncounter(encID),
    fkpatID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(patID),
    fkhprID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHISProvider(hprID),
    admType             NVARCHAR(20) NOT NULL CHECK (admType IN ('ELECTIVE','EMERGENCY','TRANSFER','DAYCASE','MATERNITY','OTHER')),
    admStatus           NVARCHAR(20) NOT NULL DEFAULT ('ADMITTED') CHECK (admStatus IN ('ADMITTED','TRANSFERRED','DISCHARGED','CANCELLED','DECEASED')),
    admAdmittedAt       DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    admDischargedAt     DATETIME2(0) NULL ,
    admAdmissionReason  NVARCHAR(1000) NULL,
    admDischargeSummary NVARCHAR(MAX) NULL,
    admDischargeType    NVARCHAR(30) NULL CHECK(admDischargeType IS NULL OR admDischargeType IN ('HOME','TRANSFER','AMA','DECEASED','OTHER')),
    admCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    admDis BIT NOT NULL DEFAULT(0),
    admUsrIns INT NULL,
    admTimIns DATETIME NULL DEFAULT(GETDATE()),
    admUsrUpd INT NULL,
    admTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblAdmission_Discharge CHECK ( admDischargedAt IS NULL OR admDischargedAt >= admAdmittedAt)
);
CREATE INDEX IX_tblHISAdmission_PatientDate ON dbo.tblAdmission(fkpatID, admAdmittedAt DESC);
-- ================================================================================================
-- 📄 TABLE: tblBedType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBedType (
    BedTID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (BedTID ASC),
    BedTName NVARCHAR(100) NOT NULL,
    BedTDis BIT NOT NULL DEFAULT(0),
    BedTUsrIns INT NULL,
    BedTTimIns DATETIME NULL DEFAULT(GETDATE()),
    BedTUsrUpd INT NULL,
    BedTTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblHISBed, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblHISBed
(
    bedID  INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (bedID ASC),
    bedCode NVARCHAR(30) NOT NULL UNIQUE,
    bedName NVARCHAR(100) NOT NULL,
    bedWard NVARCHAR(100) NOT NULL,
    bedRoomNo NVARCHAR(30) NOT NULL,
    bedType NVARCHAR(30) NOT NULL DEFAULT ('AVAILABLE') CHECK (bedType IN ('GENERAL','PRIVATE','VIP','ICU','NICU','CCU','ISOLATION','OTHER')),
    bedStatus NVARCHAR(20) NOT NULL CHECK(bedStatus IN ('AVAILABLE','OCCUPIED','RESERVED','CLEANING','MAINTENANCE','INACTIVE')),
    bedDailyRate DECIMAL(19,4) NOT NULL DEFAULT (0) CHECK (bedDailyRate >= 0),
    bedIsActive  BIT NOT NULL DEFAULT (1),
    fkBedTID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblBedType(BedTID), 
    bedDis BIT NOT NULL DEFAULT(0),
    bedUsrIns INT NULL,
    bedTimIns DATETIME NULL DEFAULT(GETDATE()),
    bedUsrUpd INT NULL,
    bedTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblHISBedAssignment, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblHISBedAssignment
(
    bdaID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (bdaID ASC),
    fkadmID             BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblAdmission(admID),
    fkbedID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHISBed(bedID),
    bdaAssignedAt       DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()) ,
    bdaReleasedAt       DATETIME2(0) NULL,
    bdaDailyRate        DECIMAL(19,4) NOT NULL CHECK (bdaDailyRate >= 0),
    bdaNotes            NVARCHAR(500) NULL,
    bdaDis BIT NOT NULL DEFAULT(0),
    bdaUsrIns INT NULL,
    bdaTimIns DATETIME NULL DEFAULT(GETDATE()),
    bdaUsrUpd INT NULL,
    bdaTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblHISBedAssignment_Release CHECK (bdaReleasedAt IS NULL OR bdaReleasedAt >= bdaAssignedAt)
);
CREATE UNIQUE INDEX UX_tblHISBedAssignment_ActiveBed ON dbo.tblHISBedAssignment(fkbedID) WHERE bdaReleasedAt IS NULL;
CREATE INDEX IX_tblHISBedAssignment_Admission ON dbo.tblHISBedAssignment(fkadmID, bdaAssignedAt DESC);
-- ================================================================================================
-- 📄 TABLE: tblClinicalNote, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblClinicalNote
(
    ntoID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ntoID ASC),
    fkencID             BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblEncounter(encID),
    fkhprID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHISProvider(hprID),
    ntoType             NVARCHAR(30) NOT NULL CHECK ( ntoType IN ('PROGRESS','NURSING','DISCHARGE','CONSULTATION','OPERATIVE','OTHER')),
    ntoTitle            NVARCHAR(200) NOT NULL,
    ntoContent          NVARCHAR(MAX) NOT NULL,
    ntoStatus           NVARCHAR(20) NOT NULL DEFAULT ('DRAFT') CHECK( ntoStatus IN ('DRAFT','SIGNED','AMENDED','CANCELLED')),
    ntoCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    ntoSignedAt         DATETIME2(0) NULL,
    ntoSignedBy         NVARCHAR(128) NULL,
    ntoAmendsNoteID     BIGINT NULL FOREIGN KEY REFERENCES dbo.tblClinicalNote(ntoID),
    ntoDis BIT NOT NULL DEFAULT(0),
    ntosrIns INT NULL,
    ntoTimIns DATETIME NULL DEFAULT(GETDATE()),
    ntoUsrUpd INT NULL,
    ntoTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblHISClinicalNote_Signature CHECK ((ntoStatus <> 'SIGNED' AND ntoSignedAt IS NULL) OR (ntoStatus = 'SIGNED' AND ntoSignedAt IS NOT NULL AND ntoSignedBy IS NOT NULL))
);
CREATE INDEX IX_tblHISClinicalNote_EncounterDate ON dbo.tblClinicalNote(fkencID, ntoCreatedAt DESC);
-- ================================================================================================
-- 📄 TABLE: tblMedicationOrder, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblMedicationOrder
(
    medID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (medID ASC),
    medOrderNumber      NVARCHAR(40) NOT NULL UNIQUE,
    fkencID             BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblEncounter(encID),
    fkhprID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHISProvider(hprID),
    medName             NVARCHAR(200) NOT NULL,
    medCode             NVARCHAR(50) NULL,
    medDose             NVARCHAR(100) NULL,
    medRoute            NVARCHAR(50) NULL,
    medFrequency        NVARCHAR(100) NULL,
    medDuration         NVARCHAR(100) NULL,
    medQuantity         DECIMAL(18,4) NULL CHECK( medQuantity IS NULL OR medQuantity > 0 ),
    medRefills          SMALLINT NOT NULL DEFAULT (0) CHECK (medRefills >= 0),
    medStartDate        DATETIME2(0) NULL,
    medEndDate          DATETIME2(0) NULL,
    medInstructions     NVARCHAR(1000) NULL,
    medStatus           NVARCHAR(20) NOT NULL DEFAULT ('ORDERED') CHECK ( medStatus IN ('ORDERED','APPROVED','DISPENSED','PARTIALLY_DISPENSED','CANCELLED','COMPLETED') ),
    medCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    medDis BIT NOT NULL DEFAULT(0),
    medUsrIns INT NULL,
    medTimIns DATETIME NULL DEFAULT(GETDATE()),
    medUsrUpd INT NULL,
    medTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblHISMedicationOrder_Dates CHECK( medEndDate IS NULL OR medStartDate IS NULL OR medEndDate >= medStartDate )
    );
CREATE INDEX IX_tblHISMedicationOrder_Encounter ON dbo.tblMedicationOrder(fkencID, medStatus);
-- ================================================================================================
-- 📄 TABLE: tblProcedureCategory, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblProcedureCategory (
    ProCatID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (ProCatID ASC),
    ProCatName NVARCHAR(100) NOT NULL,
    ProCatDis BIT NOT NULL DEFAULT(0),
    ProCatUsrIns INT NULL,
    ProCatTimIns DATETIME NULL DEFAULT(GETDATE()),
    ProCatUsrUpd INT NULL,
    ProCatTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblProcedure, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblProcedure (
    ProcID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (ProcID ASC),
    ProcDate DATETIME NOT NULL,
    ProcNo NVARCHAR(50) NOT NULL UNIQUE,
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkDrID INT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(DrID),
    fkClncID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblClinic(ClncID),
    fkProCatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblProcedureCategory(ProCatID),
    ProcNotes NVARCHAR(MAX) NULL,
    ProcDis BIT NOT NULL DEFAULT(0),
    ProcUsrIns INT NULL,
    ProcTimIns DATETIME NULL DEFAULT(GETDATE()),
    ProcUsrUpd INT NULL,
    ProcTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblProcedureItem, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblProcedureItem (
    ProcItmID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (ProcItmID ASC),
    fkProcID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblProcedure(ProcID),
    fkitmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(itmID),
    ProcItmQuantity INT NULL,
    ProcItmDis BIT NOT NULL DEFAULT(0),
    ProcItmUsrIns INT NULL,
    ProcItmTimIns DATETIME NULL DEFAULT(GETDATE()),
    ProcItmUsrUpd INT NULL,
    ProcItmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblProcedureOrder, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblProcedureOrder
(
    proID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (proID ASC),
    proOrderNumber      NVARCHAR(40) NOT NULL UNIQUE,
    fkencID             BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblEncounter(encID),
    fkitmID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(itmID),
    fkhprID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHISProvider(hprID),
    proOrderedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    proScheduledAt      DATETIME2(0) NULL,
    proPerformedAt      DATETIME2(0) NULL,
    proStatus           NVARCHAR(20) NOT NULL  DEFAULT ('ORDERED') CHECK ( proStatus IN ('ORDERED','SCHEDULED','IN_PROGRESS','COMPLETED','CANCELLED','ON_HOLD') ),
    proClinicalIndication NVARCHAR(1000) NULL,
    proResult           NVARCHAR(MAX) NULL,
    proNotes            NVARCHAR(1000) NULL,
    proDis BIT NOT NULL DEFAULT(0),
    proUsrIns INT NULL,
    proTimIns DATETIME NULL DEFAULT(GETDATE()),
    proUsrUpd INT NULL,
    proTimUpd DATETIME NULL DEFAULT(GETDATE())
);
CREATE INDEX IX_tblProcedureOrder_Encounter ON dbo.tblProcedureOrder(fkencID, proStatus);
-- ================================================================================================
-- 📄 TABLE: tblProcedureAppointment, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblProcedureAppointment (
    ProAppID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (ProAppID ASC),
    fkProcID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblProcedure(ProcID),
    fkaptID  INT NULL  FOREIGN KEY REFERENCES dbo.tblAppointment(aptID),
    ProAppNotes NVARCHAR(MAX) NULL,
    ProcAppDis BIT NOT NULL DEFAULT(0),
    ProcAppUsrIns INT NULL,
    ProcAppTimIns DATETIME NULL DEFAULT(GETDATE()),
    ProcAppUsrUpd INT NULL,
    ProcAppTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblAgreement, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAgreement(
	AgrID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (AgrID ASC),
	AgrName nvarchar(50) NULL,
    AgrDis BIT NOT NULL DEFAULT(0),
    AgrUsrIns INT NULL,
    AgrTimIns DATETIME NULL DEFAULT(GETDATE()),
    AgrUsrUpd INT NULL,
    AgrTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblAgreeMentClinical, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAgreeMentClinical(
	AgrCnID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (AgrCnID ASC),
	AgrCnNO nvarchar(50) NULL UNIQUE,
	AgrCnRequestDate datetime NULL,
	AgrCnDate datetime NULL,
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkDrID INT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(DrID),
    fkinsID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceProvider(insID),
	AgrCnInsuranceNO nvarchar(50) NULL UNIQUE,
    fkClssID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceClasses(ClssID),
	AgrCnStatus nvarchar(50) NULL,
	AgrCnNotes nvarchar(max) NULL,
	AgrCnTotal float NULL,
	AgrCnDiscount float NULL,
	AgrCnAddValue float NULL,
	AgrCnNet float NULL,
    AgrCnDis BIT NOT NULL DEFAULT(0),
    AgrCnUsrIns INT NULL,
    AgrCnTimIns DATETIME NULL DEFAULT(GETDATE()),
    AgrCnUsrUpd INT NULL,
    AgrCnTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblAgreeMentClinicalDetails, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAgreeMentClinicalDetails(
	AgrDtID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (AgrDtID ASC),
	fkAgrCnID int NULL,
    fkitmID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(itmID),
	AgrDtquantity int NULL,
	AgrDtAmount float NULL,
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
	AgrDtDiscount float NULL,
	AgrDtAddingValue float NULL,
	AgrDtTotal float NULL,
	AgrDtisAccepted bit NULL,
    AgrDtDis BIT NOT NULL DEFAULT(0),
    AgrDtUsrIns INT NULL,
    AgrDtTimIns DATETIME NULL DEFAULT(GETDATE()),
    AgrDtUsrUpd INT NULL,
    AgrDtTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblRCMRemittance, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRCMRemittance
(
    remID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (remID ASC),
    remNumber           NVARCHAR(50) NOT NULL UNIQUE,
    fkpayID             INT NOT NULL FOREIGN KEY REFERENCES dbo.tblRCMPayer(payID),
    remDate             DATE NOT NULL,
    remReceivedAt       DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    remCurrencyCode     CHAR(3) NOT NULL DEFAULT ('SAR'),
    remTotalClaimed     DECIMAL(19,4) NOT NULL DEFAULT (0),
    remTotalApproved    DECIMAL(19,4) NOT NULL DEFAULT (0),
    remTotalPaid        DECIMAL(19,4) NOT NULL DEFAULT (0),
    remTotalDenied      DECIMAL(19,4) NOT NULL DEFAULT (0),
    remReferenceNo      NVARCHAR(100) NULL,
    remStatus           NVARCHAR(20) NOT NULL DEFAULT ('RECEIVED') CHECK (remStatus IN ('RECEIVED','PROCESSING','POSTED','RECONCILED','CANCELLED')),
    remNotes            NVARCHAR(1000) NULL,
    remCreatedAt        DATETIME2(0) NOT NULL DEFAULT (SYSDATETIME()),
    admDis BIT NOT NULL DEFAULT(0),
    admUsrIns INT NULL,
    admTimIns DATETIME NULL DEFAULT(GETDATE()),
    admUsrUpd INT NULL,
    admTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblRCMRemittance_Amounts CHECK(remTotalClaimed >= 0 AND remTotalApproved >= 0 AND remTotalPaid >= 0 AND remTotalDenied >= 0)
);
-- ================================================================================================
-- 📄 TABLE: tblRCMRemittanceDetail, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRCMRemittanceDetail
(
    rmdID               BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rmdID ASC),
    fkremID             BIGINT NOT NULL UNIQUE FOREIGN KEY REFERENCES dbo.tblRCMRemittance(remID),
    fkclmID             BIGINT NOT NULL FOREIGN KEY REFERENCES dbo.tblRCMClaim(clmID),
    rmdClaimReference   NVARCHAR(100) NULL,
    rmdClaimedAmount    DECIMAL(19,4) NOT NULL,
    rmdApprovedAmount   DECIMAL(19,4) NOT NULL,
    rmdPaidAmount       DECIMAL(19,4) NOT NULL,
    rmdDeniedAmount     DECIMAL(19,4) NOT NULL DEFAULT (0),
    rmdPatientResponsibility DECIMAL(19,4) NOT NULL DEFAULT (0),
    rmdAdjustmentAmount DECIMAL(19,4) NOT NULL DEFAULT (0),
    rmdNotes            NVARCHAR(1000) NULL,
    rmdDis BIT NOT NULL DEFAULT(0),
    rmdUsrIns INT NULL,
    rmdTimIns DATETIME NULL DEFAULT(GETDATE()),
    rmdUsrUpd INT NULL,
    rmdTimUpd DATETIME NULL DEFAULT(GETDATE()),
    CONSTRAINT CK_tblRCMRemittanceDetail_Amounts CHECK (rmdClaimedAmount >= 0 AND rmdApprovedAmount >= 0 AND rmdPaidAmount >= 0 AND rmdDeniedAmount >= 0 AND rmdPatientResponsibility >= 0)
);
CREATE INDEX IX_tblRCMRemittanceDetail_Claim ON dbo.tblRCMRemittanceDetail(fkclmID);
-- ================================================================================================
-- 📄 TABLE: tblNotification, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblNotification(
	Notid INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (Notid ASC),
    fkSupID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSupplier(SupID),
    fkEntID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),
	NotNo INT NULL UNIQUE,
	NotName NVARCHAR(100) NULL,
	NotDesc NVARCHAR(100) NULL,
	NotAmount DECIMAL(13, 3) NULL,
	NotAmountPaid DECIMAL(13, 3) NULL,
	NotDate DATETIME NOT NULL DEFAULT(GETDATE()),
    fkUsrId INT NULL FOREIGN KEY (fkUsrId) REFERENCES dbo.tblUser(UsrId),
    fkstrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),
	NotIsComplete BIT NOT NULL DEFAULT(0),
	NotStatus TINYINT NOT NULL DEFAULT(0),
    NotDis BIT NOT NULL DEFAULT(0),
    NotUsrIns INT NULL,
    NotTimIns DATETIME NULL DEFAULT(GETDATE()),
    NotUsrUpd INT NULL,
    NotTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblAnalysisDoc, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAnalysisDoc (
    AlyDcID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (AlyDcID ASC),
    AlyDcDate DATETIME NOT NULL  DEFAULT(GETDATE()),
    AlyDcDocNo NVARCHAR(50) NOT NULL,
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkDrID INT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(DrID),
    AlyDcReport NVARCHAR(MAX) NULL,
    fkBllId INT NULL FOREIGN KEY REFERENCES tblSalesBillMain(BllId),
    AlyDcDis BIT NOT NULL DEFAULT(0),
    AlyDcUsrIns INT NULL,
    AlyDcTimIns DATETIME NULL DEFAULT(GETDATE()),
    AlyDcUsrUpd INT NULL,
    AlyDcTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblAnalysis, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAnalysis(
	AnalyID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (AnalyID ASC),
	AnalyCodeAr nvarchar(50) NULL,
	AnalyCodeEn nvarchar(50) NULL,
	AnalyNameAr nvarchar(50) NULL,
	AnalyNameEn nvarchar(50) NULL,
    fkDrID INT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(DrID),
    fkAlyDcID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAnalysisDoc(AlyDcID),
	AnalyDetails nvarchar(50) NULL,
    AnalyDis BIT NOT NULL DEFAULT(0),
    AnalyUsrIns INT NULL,
    AnalyTimIns DATETIME NULL DEFAULT(GETDATE()),
    AnalyUsrUpd INT NULL,
    AnalyTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblAnalysisDocDetails, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAnalysisDocDetails (
    AlyDcTID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (AlyDcTID ASC),
    fkAlyDcID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAnalysisDoc(AlyDcID),
    AlyDcTNormal NVARCHAR(50) NULL,
    AlyDcTUnit NVARCHAR(50) NULL,
    AlyDcTResult NVARCHAR(50) NULL,
    AlyDcTDis BIT NOT NULL DEFAULT(0),
    AlyDcTUsrIns INT NULL,
    AlyDcTTimIns DATETIME NULL DEFAULT(GETDATE()),
    AlyDcTUsrUpd INT NULL,
    AlyDcTTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblAnalysisDocImage, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAnalysisDocImage (
    AnlyImID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (AnlyImID ASC),
    fkAlyDcID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAnalysisDoc(AlyDcID),
    AnlyImDescription NVARCHAR(50) NULL,
    AnlyImDocImage VARBINARY(MAX) NULL,
    fkDOCTID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDOCType(DOCTID),             
    AnlyImFileIcon VARBINARY(MAX) NULL,
    AnlyImFileName NVARCHAR(50) NULL,
    AnlyImFileExtension NVARCHAR(50) NULL,
    AnlyImTDis BIT NOT NULL DEFAULT(0),
    AnlyImTUsrIns INT NULL,
    AnlyImTTimIns DATETIME NULL DEFAULT(GETDATE()),
    AnlyImTUsrUpd INT NULL,
    AnlyImTTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblLabAnalysis, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblLabAnalysis (
    lbAnID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (lbAnID ASC),
    lbAnCodeAr NVARCHAR(50) NULL UNIQUE,
    lbAnCodeEn NVARCHAR(50) NULL,
    lbAnNameAr NVARCHAR(100) NOT NULL,
    lbAnNameEn NVARCHAR(100) NULL,
    fkDrID INT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(DrID),
    lbAnDetails NVARCHAR(250) NULL,
    lbAnDis BIT NOT NULL DEFAULT(0),
    lbAnUsrIns INT NULL,
    lbAnTimIns DATETIME NULL DEFAULT(GETDATE()),
    lbAnUsrUpd INT NULL,
    lbAnTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblRaysDoc, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRaysDoc (
    RayID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (RayID ASC),
    RayDate DATETIME NOT NULL,
    RayNo NVARCHAR(50) NOT NULL,
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkDrID INT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(DrID),
    RayReport NVARCHAR(MAX) NULL,
    fkBllId INT NULL FOREIGN KEY REFERENCES tblSalesBillMain(BllId),
    RayTDis BIT NOT NULL DEFAULT(0),
    RayUsrIns INT NULL,
    RayTimIns DATETIME NULL DEFAULT(GETDATE()),
    RayUsrUpd INT NULL,
    RayTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblRaysDocImage, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRaysDocImage (
    RyImgID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (RyImgID ASC),
    fkRayID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblRaysDoc(RayID),
    RyImgDescription NVARCHAR(50) NULL,
    RyImgImage VARBINARY(MAX) NULL,
    fkDOCTID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDOCType(DOCTID),             
    RyImgFileIcon VARBINARY(MAX) NULL,
    RyImgFileName NVARCHAR(50) NULL,
    RyImgFileExtension NVARCHAR(50) NULL,
    RyImgDis BIT NOT NULL DEFAULT(0),
    RyImgUsrIns INT NULL,
    RyImgTimIns DATETIME NULL DEFAULT(GETDATE()),
    RyImgUsrUpd INT NULL,
    RyImgTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblXRayMaster, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblXRayMaster (
    XRayID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (XRayID ASC),
    XRayCodeAr NVARCHAR(50) NULL,
    XRayCodeEn NVARCHAR(50) NULL,
    XRayNameAr NVARCHAR(100) NOT NULL,
    XRayNameEn NVARCHAR(100) NULL,
    fkDrID INT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(DrID),
    XRayDetails NVARCHAR(250) NULL,
    XRayDis BIT NOT NULL DEFAULT(0),
    XRayUsrIns INT NULL,
    XRayTimIns DATETIME NULL DEFAULT(GETDATE()),
    XRayUsrUpd INT NULL,
    XRayTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblXRays, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblXRays(
	XRaysID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (XRaysID ASC),
	XRaysCodeAr nvarchar(50) NULL,
	XRaysCodeEn nvarchar(50) NULL,
	XRaysNameAr nvarchar(50) NULL,
	XRaysNameEn nvarchar(50) NULL,
    fkDrID INT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(DrID),
	XRaysDetails nvarchar(50) NULL,
    XRaysDis BIT NOT NULL DEFAULT(0),
    XRaysUsrIns INT NULL,
    XRaysTimIns DATETIME NULL DEFAULT(GETDATE()),
    XRaysUsrUpd INT NULL,
    XRaysTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblPrescription, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPrescription (
    PresID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (PresID ASC),
    PresDate DATETIME NOT NULL DEFAULT(GETDATE()),
    PresNo NVARCHAR(50) NOT NULL,
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkDrID INT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(DrID),
    fkSupID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSupplier(SupID),
    PresPatComplaint NVARCHAR(MAX) NULL,
    PresPatExamination NVARCHAR(MAX) NULL , 
    PresPatPulse NVARCHAR(MAX) NULL , 
    PresPatBloodPressure NVARCHAR(MAX) NULL , 
    PresPatTemparture NVARCHAR(MAX) NULL , 
    PresPatBR NVARCHAR(MAX) NULL , 
    PresPatSugar NVARCHAR(MAX) NULL , 
    PresPatWeight NVARCHAR(MAX) NULL , 
    PresPatHeight NVARCHAR(MAX) NULL , 
    PresPatBMI NVARCHAR(MAX) NULL , 
    PresDis BIT NOT NULL DEFAULT(0),
    PresUsrIns INT NULL,
    PresTimIns DATETIME NULL DEFAULT(GETDATE()),
    PresUsrUpd INT NULL,
    PresTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblPrescriptionItem, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPrescriptionItem (
    PresItID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (PresItID ASC),
    fkPresID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPrescription(PresID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    PresItQuantity INT NOT NULL,
    PresItDosage NVARCHAR(100) NULL,
    PresItDuration NVARCHAR(100) NULL,
    PresItDis BIT NOT NULL DEFAULT(0),
    PresItUsrIns INT NULL,
    PresItTimIns DATETIME NULL DEFAULT(GETDATE()),
    PresItUsrUpd INT NULL,
    PresItTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblPrescriptionDiagnosis, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPrescriptionDiagnosis (
    PresDID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (PresDID ASC),
    fkPresID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPrescription(PresID),
    fkdgnID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDiagnosis(dgnID),
    PresDDis BIT NOT NULL DEFAULT(0),
    PresDUsrIns INT NULL,
    PresDTimIns DATETIME NULL DEFAULT(GETDATE()),
    PresDUsrUpd INT NULL,
    PresDTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblPrescriptionAnalysis, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPrescriptionAnalysis (
    PresanID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (PresanID ASC),
    fkPresID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPrescription(PresID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkAnalyID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAnalysis(AnalyID),
	Presaninstructions nvarchar(max) NULL,
	PresanResult nvarchar(50) NULL,
    PresanDis BIT NOT NULL DEFAULT(0),
    PresanUsrIns INT NULL,
    PresanTimIns DATETIME NULL DEFAULT(GETDATE()),
    PresanUsrUpd INT NULL,
    PresanTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblPrescriptionComment, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPrescriptionComment (
    PrescomID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (PrescomID ASC),
    fkPresID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPrescription(PresID),
    Prescomment NVARCHAR(MAX) NULL,
    PrescomDis BIT NOT NULL DEFAULT(0),
    PrescomUsrIns INT NULL,
    PrescomTimIns DATETIME NULL DEFAULT(GETDATE()),
    PrescomUsrUpd INT NULL,
    PrescomTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblPrescriptionSymptom, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPrescriptionSymptom (
    PresSymID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (PresSymID ASC),
    fkPresID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPrescription(PresID),
    PresSymNameAr NVARCHAR(250) NOT NULL,
    PresSymNameEn NVARCHAR(250) NOT NULL,
    PresSymDis BIT NOT NULL DEFAULT(0),
    PresSymUsrIns INT NULL,
    PresSymTimIns DATETIME NULL DEFAULT(GETDATE()),
    PresSymUsrUpd INT NULL,
    PresSymTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblPrescriptionXRays, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPrescriptionXRays (
    PXRayID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (PXRayID ASC),
    fkPresID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPrescription(PresID),
    fkXRayID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblXRayMaster(XRayID),
    PXRayNotes NVARCHAR(250) NULL,
    PXRayDis BIT NOT NULL DEFAULT(0),
    PXRayUsrIns INT NULL,
    PXRayTimIns DATETIME NULL DEFAULT(GETDATE()),
    PXRayUsrUpd INT NULL,
    PXRayTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblPatientCheckInOut, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPatientCheckInOut (
    ckInOtID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (ckInOtID ASC),
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkDrID INT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(DrID),
    fkClncID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblClinic(ClncID),
    ckInOtInDate DATETIME NOT NULL,
    ckInOtOutDate DATETIME NULL,
    ckInOtRoomNo NVARCHAR(50) NULL,
    fkbedID  INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHISBed(bedID),
    ckInOtNotes NVARCHAR(MAX) NULL,
    ckInOtDis BIT NOT NULL DEFAULT(0),
    ckInOtUsrIns INT NULL,
    ckInOtTimIns DATETIME NULL DEFAULT(GETDATE()),
    ckInOtUsrUpd INT NULL,
    ckInOtTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblHISBedItem, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblHISBedItem (
    BdItmID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (BdItmID ASC),
    fkbedID  INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHISBed(bedID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    BdItmQuantity INT NULL,
    BdItmDis BIT NOT NULL DEFAULT(0),
    BdItmUsrIns INT NULL,
    BdItmTimIns DATETIME NULL DEFAULT(GETDATE()),
    BdItmUsrUpd INT NULL,
    BdItmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblHISBedServices, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblHISBedServices (
    BdSrvID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (BdSrvID ASC),
    fkbedID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHISBed(bedID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    BdSrvDate DATETIME NOT NULL,
    BdSrvNotes NVARCHAR(MAX) NULL,
    BdSrvDis BIT NOT NULL DEFAULT(0),
    BdSrvUsrIns INT NULL,
    BdSrvTimIns DATETIME NULL DEFAULT(GETDATE()),
    BdSrvUsrUpd INT NULL,
    BdSrvTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblRoomRegister, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRoomRegister(
	RmrgID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (RmrgID ASC),
	RmrgCode nvarchar(50) NULL,
    fkhrtID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHotelRoomType(hrtID),
	fkckInOtID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatientCheckInOut(ckInOtID),
	RmrgDateIn datetime NULL DEFAULT(GETDATE()),
    RmrgDateOut datetime NULL DEFAULT(GETDATE()),
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkhrmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHotelRoom(hrmID),
    fkbedID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHISBed(bedID),
    RmrgDis BIT NOT NULL DEFAULT(0),
    RmrgUsrIns INT NULL,
    RmrgTimIns DATETIME NULL DEFAULT(GETDATE()),
    RmrgUsrUpd INT NULL,
    RmrgTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblRoomTransfer, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRoomTransfer(
	RmTrsID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (RmTrsID ASC),
	RmTrsCode nvarchar(50) NULL,
    fkhrtID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHotelRoomType(hrtID),    
	fkckInOtID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatientCheckInOut(ckInOtID),
	TransferDate datetime NULL,
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkfromhrmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHotelRoom(hrmID),
    fktohrmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHotelRoom(hrmID),
    fkfrombedID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHISBed(bedID),
    fktobedID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblHISBed(bedID),
	RmTrsExitDate datetime NULL,
    RmTrsDis BIT NOT NULL DEFAULT(0),
    RmTrsUsrIns INT NULL,
    RmTrsTimIns DATETIME NULL DEFAULT(GETDATE()),
    RmTrsUsrUpd INT NULL,
    RmTrsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblEyeTests, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEyeTests (
    EyTstID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (EyTstID ASC),
    EyTstName NVARCHAR(100) NOT NULL,
    EyTstDescription NVARCHAR(250) NULL,
    EyTstDis BIT NOT NULL DEFAULT(0),
    EyTstUsrIns INT NULL,
    EyTstTimIns DATETIME NULL DEFAULT(GETDATE()),
    EyTstUsrUpd INT NULL,
    EyTstTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblEyeClinicVisits, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEyeClinicVisits (
    EVstID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (EVstID ASC),
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkDrID INT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(DrID),
    EVstDate DATETIME NOT NULL,
    fkdgnID INT NOT NULL   FOREIGN KEY REFERENCES dbo.tblDiagnosis(dgnID),
    fkEyTstID INT NULL FOREIGN KEY REFERENCES dbo.tblEyeTests(EyTstID),
    EVstNotes NVARCHAR(250) NULL,
    fkBllId INT NULL FOREIGN KEY REFERENCES tblSalesBillMain(BllId),
    EVstDis BIT NOT NULL DEFAULT(0),
    EVstUsrIns INT NULL,
    EVstTimIns DATETIME NULL DEFAULT(GETDATE()),
    EVstUsrUpd INT NULL,
    EVstTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblEyeClinicImages, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblEyeClinicImages (
    EyeImgID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (EyeImgID ASC),
    fkEVstID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblEyeClinicVisits(EVstID),
    EyeImgDescription NVARCHAR(100) NULL,
    EyeImgImage VARBINARY(MAX) NULL,
    EyeImgFileName NVARCHAR(50) NULL,
    EyeImgFileExtension NVARCHAR(50) NULL,
    EyeImgDis BIT NOT NULL DEFAULT(0),
    EyeImgUsrIns INT NULL,
    EyeImgTimIns DATETIME NULL DEFAULT(GETDATE()),
    EyeImgUsrUpd INT NULL,
    EyeImgTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblDentalProcedures, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDentalProcedures (
    DenProID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (DenProID ASC),
    DenProName NVARCHAR(100) NOT NULL,
    DenProDescription NVARCHAR(250) NULL,
    DenProDis BIT NOT NULL DEFAULT(0),
    DenProUsrIns INT NULL,
    DenProTimIns DATETIME NULL DEFAULT(GETDATE()),
    DenProUsrUpd INT NULL,
    DenProTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblDentalClinicVisits, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDentalClinicVisits (
    VstID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (VstID ASC),
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkDrID INT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(DrID),
    VstDate DATETIME NOT NULL,
    fkDenProID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDentalProcedures(DenProID),
    fkdgnID INT NOT NULL   FOREIGN KEY REFERENCES dbo.tblDiagnosis(dgnID),
    VstNotes NVARCHAR(250) NULL,
    fkBllId INT NULL FOREIGN KEY REFERENCES tblSalesBillMain(BllId),
    VstDis BIT NOT NULL DEFAULT(0),
    VstUsrIns INT NULL,
    VstTimIns DATETIME NULL DEFAULT(GETDATE()),
    VstUsrUpd INT NULL,
    VstTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblDentalClinicImages, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDentalClinicImages (
    DenImgID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (DenImgID ASC),
    fkVstID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDentalClinicVisits(VstID),
    DenImgDescription NVARCHAR(100) NULL,
    DenImgImage VARBINARY(MAX) NULL,
    DenImgFileName NVARCHAR(50) NULL,
    DenImgFileExtension NVARCHAR(50) NULL,
    DenImgDis BIT NOT NULL DEFAULT(0),
    DenImgUsrIns INT NULL,
    DenImgTimIns DATETIME NULL DEFAULT(GETDATE()),
    DenImgUsrUpd INT NULL,
    DenImgTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblAssetAssignment, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblAssetAssignment(
    AssgID INT IDENTITY(1,1) PRIMARY KEY CLUSTERED (AssgID ASC),
    fkempID INT NULL FOREIGN KEY REFERENCES dbo.tblEmployee(EmpID),
    AssgDis BIT NOT NULL DEFAULT(0),
    AssgUsrIns INT NULL,
    AssgTimIns DATETIME NULL DEFAULT(GETDATE()),
    AssgUsrUpd INT NULL,
    AssgTimUpd DATETIME NULL DEFAULT(GETDATE())
 );
-- ================================================================================================
-- 📄 TABLE: tblPatientProcedure, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPatientProcedure(
	PatProcId int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (PatProcId ASC),
	PatProcCode nvarchar(50) NULL UNIQUE,
	fkProAppID int NULL FOREIGN KEY REFERENCES dbo.tblProcedureAppointment(ProAppID),
	fkProcItmID int NULL FOREIGN KEY REFERENCES dbo.tblProcedureItem(ProcItmID),
    fkBllId INT NULL FOREIGN KEY REFERENCES tblSalesBillMain(BllId),
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
	fkckInOtID int NULL FOREIGN KEY REFERENCES dbo.tblPatientCheckInOut(ckInOtID),
    fkProcID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblProcedure(ProcID),
    fkDrID INT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(DrID),
    fkAuthrizedDrID INT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(DrID),
	PatProcEnterDate datetime NULL,
	PatProcExitDate datetime NULL,
	PatProcApproval int NULL,
    PatProcDis BIT NOT NULL DEFAULT(0),
    PatProcUsrIns INT NULL,
    PatProcTimIns DATETIME NULL DEFAULT(GETDATE()),
    PatProcUsrUpd INT NULL,
    PatProcTimUpd DATETIME NULL DEFAULT(GETDATE()),
	PatProcFileType int NULL
);
-- ================================================================================================
-- 📄 TABLE: tblBloodGroup, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBloodGroup(
	BldID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (BldID ASC),
	BldAR nvarchar(50) NULL,
	BldEN nvarchar(50) NULL,
	BldCodeAR nvarchar(50) NULL,
	BldCodeEN nvarchar(50) NULL,
    BldDis BIT NOT NULL DEFAULT(0),
    BldUsrIns INT NULL,
    BldTimIns DATETIME NULL DEFAULT(GETDATE()),
    BldUsrUpd INT NULL,
    BldTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblDoctorSheet, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDoctorSheet(
	drshId int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (drshId ASC),
    fkDrID INT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(DrID),
	drshDay nvarchar(50) NULL,
	drshStartTime int NULL,
	drshEndTime int NULL,
	drshisExist int NULL,
    drshDis BIT NOT NULL DEFAULT(0),
    drshUsrIns INT NULL,
    drshTimIns DATETIME NULL DEFAULT(GETDATE()),
    drshUsrUpd INT NULL,
    drshTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblDoctorVacation, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDoctorVacation(
	drVacID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (drVacID ASC),
	drVacFromDate datetime NULL,
	drVacToDate datetime NULL,
	drVacReason nvarchar(max) NULL,
    drVacDis BIT NOT NULL DEFAULT(0),
    drVacUsrIns INT NULL,
    drVacTimIns DATETIME NULL DEFAULT(GETDATE()),
    drVacUsrUpd INT NULL,
    drVacTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblRecomendation, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRecomendation(
	RecmID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (RecmID ASC),
	RecmCode nvarchar(50) NULL,
	RecmNameAr nvarchar(50) NULL,
	RecmNameEn nvarchar(50) NULL,
    fkDrID INT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(DrID),
	RecmDetails nvarchar(max) NULL,
    RecmDis BIT NOT NULL DEFAULT(0),
    RecmUsrIns INT NULL,
    RecmTimIns DATETIME NULL DEFAULT(GETDATE()),
    RecmUsrUpd INT NULL,
    RecmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblPrescriptionRecomendation, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblPrescriptionRecomendation(
	PreRecID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (PreRecID ASC),
    fkPresID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPrescription(PresID),
    fkRecmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblRecomendation(RecmID),
	PreRecNotes nvarchar(50) NULL,
    PreRecDis BIT NOT NULL DEFAULT(0),
    PreRecUsrIns INT NULL,
    PreRecTimIns DATETIME NULL DEFAULT(GETDATE()),
    PreRecUsrUpd INT NULL,
    PreRecTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblMachine, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblMachine(
	MacID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (MacID ASC),
	MacAddress nvarchar(max) NULL,
	MacNO nvarchar(50) NULL,
    MacNameAr nvarchar(150) NULL,
    MacNameEN nvarchar(150) NULL,
	MacCode nvarchar(50) NULL,
    fkdptID INT NULL FOREIGN KEY REFERENCES dbo.tblDepartment(dptID),
    MacDis BIT NOT NULL DEFAULT(0),
    MacUsrIns INT NULL,
    MacTimIns DATETIME NULL DEFAULT(GETDATE()),
    MacUsrUpd INT NULL,
    MacTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblCacheTableUpdate, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCacheTableUpdate(
    TblName VARCHAR(100) NOT NULL PRIMARY KEY CLUSTERED (TblName ASC),
    TblTimUpdate DATETIME NULL,
    TblDis BIT NOT NULL DEFAULT(0),
    TblUsrIns INT NULL,
    TblTimIns DATETIME NULL DEFAULT(GETDATE()),
    TblUsrUpd INT NULL,
    TblTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblRentcontract, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRentcontract(
	rntid int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rntid ASC),
	rntdate datetime NULL,
	rntname1 nvarchar(500) NULL,
	rntadd1 nvarchar(50) NULL,
	rnttype nvarchar(50) NULL,
    fkNatID1 INT NOT NULL FOREIGN KEY REFERENCES dbo.tblNationality(NatID),
	rntidno1 nvarchar(50) NULL,
	rntiddate1 nvarchar(50) NULL,
	rntidplace1 nvarchar(50) NULL,
	rntname2 int NULL,
	rntadd2 nvarchar(50) NULL,
    fkNatID2 INT NOT NULL FOREIGN KEY REFERENCES dbo.tblNationality(NatID),
	rntidno2 nvarchar(50) NULL,
	rntiddate2 nvarchar(50) NULL,
	rntidplace2 nvarchar(50) NULL,
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    fkEntID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),
    fkAcctID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblAccountsTree(AcctID),
    fkccnID INT NULL FOREIGN KEY REFERENCES dbo.tblCostcenter(ccnID),                    
    fkCurrID INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
	rntvalue float NULL,
	rntperiod float NULL,
	rntperiod_type int NULL,
	rntcontractperiod float NULL,
	rntcontractperiodtype int NULL,
	rntcontractstart datetime NULL,
	rntterms nvarchar(max) NULL,
	rntnotes nvarchar(max) NULL,
	rntpaid float NULL,
	rntUpfront float NULL,
	rntisend bit NULL,
	rntisdeleted bit NULL,
    rntDis BIT NOT NULL DEFAULT(0),
    rntUsrIns INT NULL,
    rntTimIns DATETIME NULL DEFAULT(GETDATE()),
    rntUsrUpd INT NULL,
    rntTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblRentitems, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRentitems(
	rntmid int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rntmid ASC),
	rntmname nvarchar(500) NULL,
	rntmvalue float NULL,
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
	rnZtcConeriod float NULL,
	rntmisdeleted bigint NULL,
    rntmDis BIT NOT NULL DEFAULT(0),
    rntmUsrIns INT NULL,
    rntmTimIns DATETIME NULL DEFAULT(GETDATE()),
    rntmUsrUpd INT NULL,
    rntmTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblRentsettings, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRentsettings(
	rntstid int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (rntstID ASC),
	rntstname nvarchar(max) NULL,
	rntstaddress nvarchar(max) NULL,
	rntstterms nvarchar(max) NULL,
	rntstalarm_val float NULL,
	rntstalarmtype int NULL,
	rntstissendsms bit NULL,
	rntstsmsmsg nvarchar(max) NULL,
    rntstDis BIT NOT NULL DEFAULT(0),
    rntstUsrIns INT NULL,
    rntstTimIns DATETIME NULL DEFAULT(GETDATE()),
    rntstUsrUpd INT NULL,
    rntstTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblRentsmshist, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblRentsmshist(
	RSMSid int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (RSMSid ASC),
    fkCusID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCustomers(CusID),
    fkstrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblStores(StrID),
	RSMSduedate datetime NULL,
    RSMSDis BIT NOT NULL DEFAULT(0),
    RSMSUsrIns INT NULL,
    RSMSTimIns DATETIME NULL DEFAULT(GETDATE()),
    RSMSUsrUpd INT NULL,
    RSMSTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 Table: tblCorporateType, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON 
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCorporateType(
	CorTID           INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CorTID ASC),
	CorTCodeAr       NVARCHAR(5) NULL,
	CorTCodeEn       NVARCHAR(5) NULL,
	CorTNameAr       NVARCHAR(30) NULL,
	CorTNameEn       NVARCHAR(30) NULL,
    CorTDis          BIT NOT NULL DEFAULT(0),
    CorTUsrIns       INT NULL,
    CorTTimIns       DATETIME NULL DEFAULT(GETDATE()),
    CorTUsrUpd       INT NULL ,
    CorTTimUpd       DATETIME NULL DEFAULT(GETDATE())
);
CREATE UNIQUE INDEX IX_CorporateTypeNameAr ON dbo.tblCorporateType(CorTNameEn);
CREATE UNIQUE INDEX IX_CorporateTypeNameEn ON dbo.tblCorporateType(CorTNameEn);
CREATE INDEX IX_CorporateType_Code ON dbo.tblCorporateType(CorTCodeAr, CorTCodeEn);
-- ================================================================================================
-- 📄 TABLE: tblCorporate, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCorporate(
	CorpID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CorpID ASC),
	CorpCodeAr nvarchar(50) NULL,
	CorpCodeEn nvarchar(50) NULL,
	CorpNameAr nvarchar(50) NULL,
	CorpNameEn nvarchar(50) NULL,
	CorpPhoneFirst nvarchar(50) NULL,
	CorpPhoneSecond nvarchar(50) NULL,
	CorpMobile nvarchar(50) NULL,
	CorpFaxFirst nvarchar(50) NULL,
	CorpManager nvarchar(150) NULL,
	CoprNatAddress int NULL,
	CorpArea nvarchar(150) NULL,
	Corpstreet nvarchar(150) NULL,
	Corphouse nvarchar(50) NULL,
	CorphomeNo nvarchar(50) NULL,
	CorpAddress nvarchar(max) NULL,
	CorpPostOffice nvarchar(50) NULL,
	CorpPostCode nvarchar(50) NULL,
    fkCtyID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCity(CtyID),
	fkGvnID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblGovernorate(GvnID),
	fkCorTID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporateType(CorTID),
    fkinsID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceProvider(insID),
    fkClssID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceClasses(ClssID),
	fkpayID   INT NOT NULL FOREIGN KEY REFERENCES dbo.tblRCMPayer(payID),
    fkinsPID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsurancePolicies(insPID),
    fkpmthID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPaymentMethods(pmthID),
	fkAcctID INT NOT NULL FOREIGN KEY REFERENCES tblAccountsTree(AcctID),
    fkEntID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblJournalEntryMain(EntID),
    fkccnID INT NULL FOREIGN KEY REFERENCES dbo.tblCostcenter(ccnID),                    
    fkCurrID INT NULL FOREIGN KEY REFERENCES dbo.tblCurrency(CurrID),
    fkdbtID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDebtor(dbtID),
	CorpIndebtednessLimit float NULL,
	CorpPaymentPeriod float NULL,
	CorpOpeningBlance float NULL,
	CorpFinancialManager nvarchar(150) NULL,
	CorpNotes nvarchar(max) NULL,
	Corpvernorate int NULL,
    CorpDis BIT NOT NULL DEFAULT(0),
    CorpUsrIns INT NULL,
    CorpTimIns DATETIME NULL DEFAULT(GETDATE()),
    CorpUsrUpd INT NULL,
    CorpTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblCorporateAccount, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCorporateAccount(
	CorAcctId int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CorAcctId ASC),
	fkCorpID int NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporate(CorpID),
	CorAcctTotalAccount float NULL,
    CorAcctDis BIT NOT NULL DEFAULT(0),
    CorAcctUsrIns INT NULL,
    CorAcctTimIns DATETIME NULL DEFAULT(GETDATE()),
    CorAcctUsrUpd INT NULL,
    CorAcctTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblCorporateContract, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCorporateContract(
	CorConID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CorConID ASC),
	CorConCode nvarchar(50) NULL,
	fkCorpID int NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporate(CorpID),
	CorConBeginDate datetime NULL,
	CorConEndDate datetime NULL,
	CorConActive int NULL,
	CorConEndContract int NULL,
	CorConEndContractDate datetime NULL,
	CorConWithDiscount int NULL,
	CorConDiscountType int NULL,
	CorConWithLimit int NULL,
	CorConLimitType int NULL,
	CorConWithLowLimit int NULL,
	CorConLowLimitType int NULL,
	CorConPatientLoadType int NULL,
    CorConDis BIT NOT NULL DEFAULT(0),
    CorConUsrIns INT NULL,
    CorConTimIns DATETIME NULL DEFAULT(GETDATE()),
    CorConUsrUpd INT NULL,
    CorConTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblCorporateJob, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCorporateJob(
	CorJID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CorJID ASC),
	fkCorpID int NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporate(CorpID),
	CorJCodeAr nvarchar(50) NULL,
	CorJCodeEn nvarchar(50) NULL,
	CorJNameAr nvarchar(50) NULL,
	CorJNameEn nvarchar(50) NULL,
    CorJDis BIT NOT NULL DEFAULT(0),
    CorJUsrIns INT NULL,
    CorJTimIns DATETIME NULL DEFAULT(GETDATE()),
    CorJUsrUpd INT NULL,
    CorJTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblCorporatePatientClass, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCorporatePatientClass(
	CorPatClID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CorPatClID ASC),
    fkClssID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceClasses(ClssID),
	fkCorpID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporate(CorpID),
    CorPatClDis BIT NOT NULL DEFAULT(0),
    CorPatClUsrIns INT NULL,
    CorPatClTimIns DATETIME NULL DEFAULT(GETDATE()),
    CorPatClUsrUpd INT NULL,
    CorPatClTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblContractAgreementService, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContractAgreementService(
	AgrServID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (AgrServID ASC),
	fkCorConID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporateContract(CorConID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    AgrServDis BIT NOT NULL DEFAULT(0),
    AgrServUsrIns INT NULL,
    AgrServTimIns DATETIME NULL DEFAULT(GETDATE()),
    AgrServUsrUpd INT NULL,
    AgrServTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblContractCashedService, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContractCashedService(
	CshServID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CshServID ASC),
	fkCorConID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporateContract(CorConID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
	CshServPrice int NULL,
    CshServDis BIT NOT NULL DEFAULT(0),
    CshServUsrIns INT NULL,
    CshServTimIns DATETIME NULL DEFAULT(GETDATE()),
    CshServUsrUpd INT NULL,
    CshServTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblContractDiscountClass, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContractDiscountClass(
	DisClsID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (DisClsID ASC),
	fkCorConID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporateContract(CorConID),
    fkClssID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceClasses(ClssID),
	DisClsDiscount float NULL,
    DisClsDis BIT NOT NULL DEFAULT(0),
    DisClsUsrIns INT NULL,
    DisClsTimIns DATETIME NULL DEFAULT(GETDATE()),
    DisClsUsrUpd INT NULL,
    DisClsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblContractDiscountService, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContractDiscountService(
	DisSrvID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (DisSrvID ASC),
	fkCorConID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporateContract(CorConID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    DisSrvDis BIT NOT NULL DEFAULT(0),
    DisSrvUsrIns INT NULL,
    DisSrvTimIns DATETIME NULL DEFAULT(GETDATE()),
    DisSrvUsrUpd INT NULL,
    DisSrvTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblContractDiscountServiceClass, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContractDiscountServiceClass(
	DisSrvClsID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (DisSrvClsID ASC),
    fkClssID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceClasses(ClssID),
	fkCorConID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporateContract(CorConID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
	DisSrvClsDiscount float NULL,
	DisSrvClsisCategory int NULL,
	DisSrvClsFileIcon varbinary(max) NULL,
	DisSrvClsisCatery int NULL,
    DisSrvClsDis BIT NOT NULL DEFAULT(0),
    DisSrvClsUsrIns INT NULL,
    DisSrvClsTimIns DATETIME NULL DEFAULT(GETDATE()),
    DisSrvClsUsrUpd INT NULL,
    DisSrvClsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblContractLimitClass, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContractLimitClass(
	LmtClsID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (LmtClsID ASC),
    fkClssID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceClasses(ClssID),
	fkCorConID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporateContract(CorConID),
	LmtClsLimitDay float NULL,
	LmtClsLimitWeek float NULL,
	LmtClsLimitMonth float NULL,
	LmtClsLimitYear float NULL,
    LmtClsDis BIT NOT NULL DEFAULT(0),
    LmtClsUsrIns INT NULL,
    LmtClsTimIns DATETIME NULL DEFAULT(GETDATE()),
    LmtClsUsrUpd INT NULL,
    LmtClsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblContractLimitService, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContractLimitService(
	LmtSrvID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (LmtSrvID ASC),
	fkCorConID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporateContract(CorConID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    LmtSrvDis BIT NOT NULL DEFAULT(0),
    LmtSrvUsrIns INT NULL,
    LmtSrvTimIns DATETIME NULL DEFAULT(GETDATE()),
    LmtSrvUsrUpd INT NULL,
    LmtSrvTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblContractLimitServiceClass, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContractLimitServiceClass(
	LmtSrvClsID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (LmtSrvClsID ASC),
    fkClssID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceClasses(ClssID),
	fkCorConID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporateContract(CorConID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
	LmtSrvClsLimitDay float NULL,
	LmtSrvClsLimitWeek float NULL,
	LmtSrvClsLimitMonth float NULL,
	LmtSrvClsLimitYear float NULL,
    LmtSrvClsDis BIT NOT NULL DEFAULT(0),
    LmtSrvClsUsrIns INT NULL,
    LmtSrvClsTimIns DATETIME NULL DEFAULT(GETDATE()),
    LmtSrvClsUsrUpd INT NULL,
    LmtSrvClsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblContractLowerLimitBillSumClass, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContractLowerLimitBillSumClass(
	LwrLmtID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (LwrLmtID ASC),
	fkCorConID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporateContract(CorConID),
    fkClssID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceClasses(ClssID),
	LwrLmtSum float NULL,
    LwrLmtDis BIT NOT NULL DEFAULT(0),
    LwrLmtUsrIns INT NULL,
    LwrLmtTimIns DATETIME NULL DEFAULT(GETDATE()),
    LwrLmtUsrUpd INT NULL,
    LwrLmtTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblContractLowerLimitClass, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContractLowerLimitClass(
	LmtClsID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (LmtClsID ASC),
	fkCorConID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporateContract(CorConID),
    fkClssID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceClasses(ClssID),
	LmtClsLowerLimit float NULL,
    LmtClsDis BIT NOT NULL DEFAULT(0),
    LmtClsUsrIns INT NULL,
    LmtClsTimIns DATETIME NULL DEFAULT(GETDATE()),
    LmtClsUsrUpd INT NULL,
    LmtClsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblContractLowerLimitService, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContractLowerLimitService(
	LwLmtSrvID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (LwLmtSrvID ASC),
	fkCorConID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporateContract(CorConID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
	fkLmtSrvID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblContractLimitService(LmtSrvID),
    LwLmtSrvDis BIT NOT NULL DEFAULT(0),
    LwLmtSrvUsrIns INT NULL,
    LwLmtSrvTimIns DATETIME NULL DEFAULT(GETDATE()),
    LwLmtSrvUsrUpd INT NULL,
    LwLmtSrvTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblContractLowerLimitServicesClass, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContractLowerLimitServicesClass(
	LmtSrClsID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (LmtSrClsID ASC),
    fkClssID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceClasses(ClssID),
	fkCorConID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporateContract(CorConID),
	LmtSrClsLowerLimit float NULL,
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
	fkLmtSrvID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblContractLimitService(LmtSrvID),
    LmtSrClsDis BIT NOT NULL DEFAULT(0),
    LmtSrClsUsrIns INT NULL,
    LmtSrClsTimIns DATETIME NULL DEFAULT(GETDATE()),
    LmtSrClsUsrUpd INT NULL,
    LmtSrClsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblContractNotCoveredCateryClass, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContractNotCoveredCateryClass(
	NtCvrClsID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (NtCvrClsID ASC),
    fkClssID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceClasses(ClssID),
	fkCorConID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporateContract(CorConID),
    fkitmCID INT NULL FOREIGN KEY REFERENCES dbo.tblItemCategories(itmCID),
	NtCvrClsDiscount float NULL,
    NtCvrClsDis BIT NOT NULL DEFAULT(0),
    NtCvrClsUsrIns INT NULL,
    NtCvrClsTimIns DATETIME NULL DEFAULT(GETDATE()),
    NtCvrClsUsrUpd INT NULL,
    NtCvrClsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblContractNotCoveredService, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContractNotCoveredService(
	NtCvrSrvID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (NtCvrSrvID ASC),
	fkCorConID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporateContract(CorConID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
    NtCvrSrvDis BIT NOT NULL DEFAULT(0),
    NtCvrSrvUsrIns INT NULL,
    NtCvrSrvTimIns DATETIME NULL DEFAULT(GETDATE()),
    NtCvrSrvUsrUpd INT NULL,
    NtCvrSrvTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblContractNotCoveredServicesClass, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblContractNotCoveredServicesClass(
	NtCvrSrClID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (NtCvrSrClID ASC),
    fkClssID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblInsuranceClasses(ClssID),
	fkCorConID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCorporateContract(CorConID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
	NtCvrSrClDiscount float NULL,
	NtCvrSrClIsCatery int NULL,
    NtCvrSrClDis BIT NOT NULL DEFAULT(0),
    NtCvrSrClUsrIns INT NULL,
    NtCvrSrClTimIns DATETIME NULL DEFAULT(GETDATE()),
    NtCvrSrClUsrUpd INT NULL,
    NtCvrSrClTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblBasedOn, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBasedOn(
	BsdOnId int NOT NULL PRIMARY KEY CLUSTERED (BsdOnId ASC),
	BsdOnName nvarchar(50) NULL,
    fkBllId INT NULL FOREIGN KEY REFERENCES tblSalesBillMain(BllId),
    BsdOnDis BIT NOT NULL DEFAULT(0),
    BsdOnUsrIns INT NULL,
    BsdOnTimIns DATETIME NULL DEFAULT(GETDATE()),
    BsdOnUsrUpd INT NULL,
    BsdOnTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblBillClassification, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblBillClassification(
	ClsfId int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ClsfId ASC),
	ClsfNameAR nvarchar(50) NULL,
	ClsfNameEN nvarchar(50) NULL,
	ClsfNameCodeAR nvarchar(50) NULL,
	ClsfNameCodeEN nvarchar(50) NULL,
    ClsfDis BIT NOT NULL DEFAULT(0),
    ClsfUsrIns INT NULL,
    ClsfTimIns DATETIME NULL DEFAULT(GETDATE()),
    ClsfUsrUpd INT NULL,
    ClsfTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblCollectingOrder, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCollectingOrder(
	CltOrdID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CltOrdID ASC),
	CltOrdNO nvarchar(50) NULL,
	CltOrdDate datetime NULL,
	CltOrdTime datetime NULL,
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
    fkdrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(drID),
	CltOrdIsUsed int NULL,
    CltOrdDis BIT NOT NULL DEFAULT(0),
    CltOrdUsrIns INT NULL,
    CltOrdTimIns DATETIME NULL DEFAULT(GETDATE()),
    CltOrdUsrUpd INT NULL,
    CltOrdTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblCollectingOrderDetails, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCollectingOrderDetails(
	CltOrdDtID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (CltOrdDtID ASC),
	fkCltOrdID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCollectingOrder(CltOrdID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
	CltOrdDtprice float NULL,
	CltOrdDtquantity float NULL,
	CltOrdDtDiscount float NULL,
	CltOrdDttotal float NULL,
	CltOrdDtUsedQuantity float NULL,
	CltOrdDtaddedValue float NULL,
    CltOrdDtDis BIT NOT NULL DEFAULT(0),
    CltOrdDtUsrIns INT NULL,
    CltOrdDtTimIns DATETIME NULL DEFAULT(GETDATE()),
    CltOrdDtUsrUpd INT NULL,
    CltOrdDtTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblCollectinrder, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCollectinrder(
	inrderID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (inrderID ASC),
	inrderNO nvarchar(50) NULL,
	inrderDate datetime NULL,
	inrderTime datetime NULL,
    fkdrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(drID),
    fkPatID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblPatients(PatID),
	inrderIsUsed int NULL,
    inrderDis BIT NOT NULL DEFAULT(0),
    inrderUsrIns INT NULL,
    inrderTimIns DATETIME NULL DEFAULT(GETDATE()),
    inrderUsrUpd INT NULL,
    inrderTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblCollectinrderDetails, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblCollectinrderDetails(
	inrderdtID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (inrderdtID ASC),
	fkinrderID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblCollectinrder(inrderID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
	inrderdtprice float NULL,
	inrderdtquantity float NULL,
	inrderdtDiscount float NULL,
	inrderdttotal float NULL,
	inrderdtUsedQuantity float NULL,
	inrderdtaddedValue float NULL,
    inrderdtDis BIT NOT NULL DEFAULT(0),
    inrderdtUsrIns INT NULL,
    inrderdtTimIns DATETIME NULL DEFAULT(GETDATE()),
    inrderdtUsrUpd INT NULL,
    inrderdtTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblComission, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblComission(
	ComsID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ComsID ASC),
    fkdrID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblDoctor(drID),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
	ComsRatio float NULL,
    ComsDis BIT NOT NULL DEFAULT(0),
    ComsUsrIns INT NULL,
    ComsTimIns DATETIME NULL DEFAULT(GETDATE()),
    ComsUsrUpd INT NULL,
    ComsTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblDealPersons, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblDealPersons(
	dlprid int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (dlprID ASC),
	dlprname nvarchar(50) NULL,
	dlprTel nvarchar(50) NULL,
	dlprMobile nvarchar(50) NULL,
	dlprjob int NULL,
	dlprAddress nvarchar(500) NULL,
	dlprnotes nvarchar(500) NULL,
    dlprDis BIT NOT NULL DEFAULT(0),
    dlprUsrIns INT NULL,
    dlprTimIns DATETIME NULL DEFAULT(GETDATE()),
    dlprUsrUpd INT NULL,
    dlprTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblServicesLabDetails, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblServicesLabDetails(
	SrLabDtID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (SrLabDtID ASC),
    fkItmID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblItems(ItmID),
	SrLabDtName nvarchar(50) NULL,
	SrLabDtNormal nvarchar(50) NULL,
	SrLabDtunit nvarchar(50) NULL,
	SrLabDtSexTypeId int NULL,
    SrLabDtDis BIT NOT NULL DEFAULT(0),
    SrLabDtUsrIns INT NULL,
    SrLabDtTimIns DATETIME NULL DEFAULT(GETDATE()),
    SrLabDtUsrUpd INT NULL,
    SrLabDtTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblServiceLeaveEntitlements, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblServiceLeaveEntitlements(
	SrvLveEnID int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (SrvLveEnID ASC),
	SrvLveEnNameAr nvarchar(50) NULL,
	SrvLveEnNameEn nvarchar(50) NULL,
    SrvLveEnDis BIT NOT NULL DEFAULT(0),
    SrvLveEnUsrIns INT NULL,
    SrvLveEnTimIns DATETIME NULL DEFAULT(GETDATE()),
    SrvLveEnUsrUpd INT NULL,
    ZtcConTimUpd DATETIME NULL DEFAULT(GETDATE())
);
-- ================================================================================================
-- 📄 TABLE: tblZatcaPhase, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblZatcaPhase(
	Phsid int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (Phsid ASC),
    fkCnrID INT NULL FOREIGN KEY REFERENCES dbo.tblCountry(CnrID),
    fkCtyID INT NULL FOREIGN KEY REFERENCES dbo.tblCity(CtyID),
	Phsregion nvarchar(50) NULL,
	Phsstreet nvarchar(max) NULL,
	Phspostalcode nvarchar(50) NULL,
	Phsbuildingno nvarchar(50) NULL,
	Phsaddiotionalno nvarchar(50) NULL,
	Phstoken nvarchar(max) NULL,
	Phssecret nvarchar(max) NULL,
	Phsissuer nvarchar(max) NULL,
	Phssn nvarchar(max) NULL,
	Phsprivatekey nvarchar(max) NULL,
	Phspublickey nvarchar(max) NULL,
	Phssignature nvarchar(max) NULL
);
-- ================================================================================================
-- 📄 TABLE: tblZatcaResponse, Script Date: 18/10/2026, Script By: Eng.Moamen Khedr
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET XACT_ABORT ON

CREATE TABLE dbo.tblZatcaResponse(
	ZtcResid int IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED (ZtcResid ASC),
    fkBllID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblSalesBillMain(BllID),
    fkZtcConfID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblZatcaConfiguration(ZtcConfID),
    fkEGSID INT NOT NULL FOREIGN KEY REFERENCES dbo.tblZatcaEGS(EGSID),
    ZtcReshash nvarchar(max) NULL,
	ZtcResinvoice nvarchar(max) NULL,
	ZtcResQR nvarchar(max) NULL,
	ZtcResRequest nvarchar(max) NULL,
	ZtcResRsponse nvarchar(max) NULL
);

-- ================================================================================================
-- 📂 PERFORMANCE INDEXES - FOREIGN KEY SUPPORT
-- Generated for FK columns not already covered by a leading index key.
-- ================================================================================================
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
GO
CREATE NONCLUSTERED INDEX [IX_tblAccessHoliday_fkaczId] ON dbo.[tblAccessHoliday] ([fkaczId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAccessHoliday_fkhldId] ON dbo.[tblAccessHoliday] ([fkhldId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAccessPrivilege_fkacgId] ON dbo.[tblAccessPrivilege] ([fkacgId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAccessTerminal_fkHldID] ON dbo.[tblAccessTerminal] ([fkHldID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAccountBox_fkCurrID] ON dbo.[tblAccountBox] ([fkCurrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAdmission_fkencID] ON dbo.[tblAdmission] ([fkencID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAdmission_fkhprID] ON dbo.[tblAdmission] ([fkhprID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAgreeMentClinical_fkClssID] ON dbo.[tblAgreeMentClinical] ([fkClssID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAgreeMentClinical_fkDrID] ON dbo.[tblAgreeMentClinical] ([fkDrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAgreeMentClinical_fkinsID] ON dbo.[tblAgreeMentClinical] ([fkinsID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAgreeMentClinical_fkPatID] ON dbo.[tblAgreeMentClinical] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAgreeMentClinicalDetails_fkitmID] ON dbo.[tblAgreeMentClinicalDetails] ([fkitmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAgreeMentClinicalDetails_fkPatID] ON dbo.[tblAgreeMentClinicalDetails] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAnalysis_fkAlyDcID] ON dbo.[tblAnalysis] ([fkAlyDcID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAnalysis_fkDrID] ON dbo.[tblAnalysis] ([fkDrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAnalysisDoc_fkDrID] ON dbo.[tblAnalysisDoc] ([fkDrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAnalysisDoc_fkItmID] ON dbo.[tblAnalysisDoc] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAnalysisDoc_fkPatID] ON dbo.[tblAnalysisDoc] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAnalysisDocDetails_fkAlyDcID] ON dbo.[tblAnalysisDocDetails] ([fkAlyDcID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAnalysisDocImage_fkAlyDcID] ON dbo.[tblAnalysisDocImage] ([fkAlyDcID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAnalysisDocImage_fkDOCTID] ON dbo.[tblAnalysisDocImage] ([fkDOCTID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAppointment_fkClncID] ON dbo.[tblAppointment] ([fkClncID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAppointment_fkdptID] ON dbo.[tblAppointment] ([fkdptID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAppointment_fkDrID] ON dbo.[tblAppointment] ([fkDrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAppointmentConfirmation_fkaptID] ON dbo.[tblAppointmentConfirmation] ([fkaptID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAppointmentConfirmation_fkDrID] ON dbo.[tblAppointmentConfirmation] ([fkDrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAppointmentService_fkaptID] ON dbo.[tblAppointmentService] ([fkaptID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAppointmentService_fksrvID] ON dbo.[tblAppointmentService] ([fksrvID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblApprovalRequest_fkDOCId] ON dbo.[tblApprovalRequest] ([fkDOCId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAssetAssignment_fkempID] ON dbo.[tblAssetAssignment] ([fkempID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceBreakTime_fkcomID] ON dbo.[tblAttendanceBreakTime] ([fkcomID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceBreakTime_fklossapcid] ON dbo.[tblAttendanceBreakTime] ([fklossapcid] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceBreakTime_fkprofitapcid] ON dbo.[tblAttendanceBreakTime] ([fkprofitapcid] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceDevice_fkStrID] ON dbo.[tblAttendanceDevice] ([fkStrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceGroup_fkcomID] ON dbo.[tblAttendanceGroup] ([fkcomID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceGroupPolicy_fkagrid] ON dbo.[tblAttendanceGroupPolicy] ([fkagrid] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceGroupPolicy_fkapcid] ON dbo.[tblAttendanceGroupPolicy] ([fkapcid] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceGroupPolicy_fkshfID] ON dbo.[tblAttendanceGroupPolicy] ([fkshfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceImportBuffer_fkComID] ON dbo.[tblAttendanceImportBuffer] ([fkComID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceImportBuffer_fkDevID] ON dbo.[tblAttendanceImportBuffer] ([fkDevID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceImportBuffer_fkempId] ON dbo.[tblAttendanceImportBuffer] ([fkempId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceImportBuffer_fkimpID] ON dbo.[tblAttendanceImportBuffer] ([fkimpID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceImportBuffer_fkStrID] ON dbo.[tblAttendanceImportBuffer] ([fkStrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceImportBuffer_fktwcid] ON dbo.[tblAttendanceImportBuffer] ([fktwcid] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceLeaveGroup_fkComId] ON dbo.[tblAttendanceLeaveGroup] ([fkComId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceLog_fkshfID] ON dbo.[tblAttendanceLog] ([fkshfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadAttCode_fkapcid] ON dbo.[tblAttendancePayloadAttCode] ([fkapcid] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadAttCode_fkptcid] ON dbo.[tblAttendancePayloadAttCode] ([fkptcid] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadAttCode_fkshfID] ON dbo.[tblAttendancePayloadAttCode] ([fkshfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadBase_fkaplotid] ON dbo.[tblAttendancePayloadBase] ([fkaplotid] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadBase_fkshfID] ON dbo.[tblAttendancePayloadBase] ([fkshfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadEffectPunch_fkshfId] ON dbo.[tblAttendancePayloadEffectPunch] ([fkshfId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadEffectPunch_fktmtid] ON dbo.[tblAttendancePayloadEffectPunch] ([fktmtid] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadMultiPunchSet_fkshfId] ON dbo.[tblAttendancePayloadMultiPunchSet] ([fkshfId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadMultiPunchSet_fktmtInid] ON dbo.[tblAttendancePayloadMultiPunchSet] ([fktmtInid] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadMultiPunchSet_fktmtOutid] ON dbo.[tblAttendancePayloadMultiPunchSet] ([fktmtOutid] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadPairing_fkapcid] ON dbo.[tblAttendancePayloadPairing] ([fkapcid] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadPairing_fkshfId] ON dbo.[tblAttendancePayloadPairing] ([fkshfId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadPairing_fktmtInid] ON dbo.[tblAttendancePayloadPairing] ([fktmtInid] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadPairing_fktmtOutid] ON dbo.[tblAttendancePayloadPairing] ([fktmtOutid] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadPayCode_fkshfID] ON dbo.[tblAttendancePayloadPayCode] ([fkshfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadPunch_fkaplbid] ON dbo.[tblAttendancePayloadPunch] ([fkaplbid] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadTimeCard_fkInTransId] ON dbo.[tblAttendancePayloadTimeCard] ([fkInTransId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadTimeCard_fkoutTransId] ON dbo.[tblAttendancePayloadTimeCard] ([fkoutTransId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendancePayloadTimeCard_fkshfID] ON dbo.[tblAttendancePayloadTimeCard] ([fkshfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceTempSchedule_atiId] ON dbo.[tblAttendanceTempSchedule] ([atiId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceTimeInterval_fkapcId] ON dbo.[tblAttendanceTimeInterval] ([fkapcId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblAttendanceTimeInterval_fkComId] ON dbo.[tblAttendanceTimeInterval] ([fkComId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblBankCharges_fkEntID] ON dbo.[tblBankCharges] ([fkEntID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblBankDeposit_fkEntID] ON dbo.[tblBankDeposit] ([fkEntID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblBankFile_fkbmlID] ON dbo.[tblBankFile] ([fkbmlID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblBankFile_fkCnrID] ON dbo.[tblBankFile] ([fkCnrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblBankInterest_fkEntID] ON dbo.[tblBankInterest] ([fkEntID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblBankLedger_fkDocID] ON dbo.[tblBankLedger] ([fkDocID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblBankTransfer_fkEntID] ON dbo.[tblBankTransfer] ([fkEntID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblBankTransfer_fkToLedgerID] ON dbo.[tblBankTransfer] ([fkToLedgerID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblBankWithdrawal_fkEntID] ON dbo.[tblBankWithdrawal] ([fkEntID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblBudgetDetail_fkBudID] ON dbo.[tblBudgetDetail] ([fkBudID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCatchReceipt_fkCashierID] ON dbo.[tblCatchReceipt] ([fkCashierID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCatchReceipt_fkCollectorID] ON dbo.[tblCatchReceipt] ([fkCollectorID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCatchReceipt_fkDocID] ON dbo.[tblCatchReceipt] ([fkDocID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCatchReceipt_fkEntID] ON dbo.[tblCatchReceipt] ([fkEntID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCheck_fkDocID] ON dbo.[tblCheck] ([fkDocID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCheck_fkEntID] ON dbo.[tblCheck] ([fkEntID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblClaims_fkinsPID] ON dbo.[tblClaims] ([fkinsPID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblClaims_fkItmID] ON dbo.[tblClaims] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblClaims_fkPatID] ON dbo.[tblClaims] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblClinic_fkshfID] ON dbo.[tblClinic] ([fkshfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblClinicalNote_fkhprID] ON dbo.[tblClinicalNote] ([fkhprID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblClinicalNote_ntoAmendsNoteID] ON dbo.[tblClinicalNote] ([ntoAmendsNoteID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblClinicSetting_fkClncID] ON dbo.[tblClinicSetting] ([fkClncID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCollectingOrder_fkdrID] ON dbo.[tblCollectingOrder] ([fkdrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCollectingOrder_fkPatID] ON dbo.[tblCollectingOrder] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCollectingOrderDetails_fkCltOrdID] ON dbo.[tblCollectingOrderDetails] ([fkCltOrdID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCollectingOrderDetails_fkItmID] ON dbo.[tblCollectingOrderDetails] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCollectinrder_fkdrID] ON dbo.[tblCollectinrder] ([fkdrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCollectinrder_fkPatID] ON dbo.[tblCollectinrder] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCollectinrderDetails_fkinrderID] ON dbo.[tblCollectinrderDetails] ([fkinrderID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCollectinrderDetails_fkItmID] ON dbo.[tblCollectinrderDetails] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblComission_fkdrID] ON dbo.[tblComission] ([fkdrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblComission_fkItmID] ON dbo.[tblComission] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblConsultation_fkClncID] ON dbo.[tblConsultation] ([fkClncID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblConsultation_fkdrID] ON dbo.[tblConsultation] ([fkdrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblConsultation_fkPatID] ON dbo.[tblConsultation] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractAgreementService_fkCorConID] ON dbo.[tblContractAgreementService] ([fkCorConID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractAgreementService_fkItmID] ON dbo.[tblContractAgreementService] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractCashedService_fkCorConID] ON dbo.[tblContractCashedService] ([fkCorConID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractCashedService_fkItmID] ON dbo.[tblContractCashedService] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractCompanyPricing_fkConComID] ON dbo.[tblContractCompanyPricing] ([fkConComID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractCompanyPricing_fkItmID] ON dbo.[tblContractCompanyPricing] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractDiscountClass_fkClssID] ON dbo.[tblContractDiscountClass] ([fkClssID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractDiscountClass_fkCorConID] ON dbo.[tblContractDiscountClass] ([fkCorConID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractDiscountService_fkCorConID] ON dbo.[tblContractDiscountService] ([fkCorConID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractDiscountService_fkItmID] ON dbo.[tblContractDiscountService] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractDiscountServiceClass_fkClssID] ON dbo.[tblContractDiscountServiceClass] ([fkClssID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractDiscountServiceClass_fkCorConID] ON dbo.[tblContractDiscountServiceClass] ([fkCorConID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractDiscountServiceClass_fkItmID] ON dbo.[tblContractDiscountServiceClass] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractLimitClass_fkClssID] ON dbo.[tblContractLimitClass] ([fkClssID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractLimitClass_fkCorConID] ON dbo.[tblContractLimitClass] ([fkCorConID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractLimitService_fkCorConID] ON dbo.[tblContractLimitService] ([fkCorConID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractLimitService_fkItmID] ON dbo.[tblContractLimitService] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractLimitServiceClass_fkClssID] ON dbo.[tblContractLimitServiceClass] ([fkClssID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractLimitServiceClass_fkCorConID] ON dbo.[tblContractLimitServiceClass] ([fkCorConID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractLimitServiceClass_fkItmID] ON dbo.[tblContractLimitServiceClass] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractLowerLimitBillSumClass_fkClssID] ON dbo.[tblContractLowerLimitBillSumClass] ([fkClssID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractLowerLimitBillSumClass_fkCorConID] ON dbo.[tblContractLowerLimitBillSumClass] ([fkCorConID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractLowerLimitClass_fkClssID] ON dbo.[tblContractLowerLimitClass] ([fkClssID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractLowerLimitClass_fkCorConID] ON dbo.[tblContractLowerLimitClass] ([fkCorConID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractLowerLimitService_fkCorConID] ON dbo.[tblContractLowerLimitService] ([fkCorConID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractLowerLimitService_fkItmID] ON dbo.[tblContractLowerLimitService] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractLowerLimitService_fkLmtSrvID] ON dbo.[tblContractLowerLimitService] ([fkLmtSrvID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractLowerLimitServicesClass_fkClssID] ON dbo.[tblContractLowerLimitServicesClass] ([fkClssID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractLowerLimitServicesClass_fkCorConID] ON dbo.[tblContractLowerLimitServicesClass] ([fkCorConID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractLowerLimitServicesClass_fkItmID] ON dbo.[tblContractLowerLimitServicesClass] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractLowerLimitServicesClass_fkLmtSrvID] ON dbo.[tblContractLowerLimitServicesClass] ([fkLmtSrvID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractNotCoveredCateryClass_fkClssID] ON dbo.[tblContractNotCoveredCateryClass] ([fkClssID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractNotCoveredCateryClass_fkCorConID] ON dbo.[tblContractNotCoveredCateryClass] ([fkCorConID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractNotCoveredCateryClass_fkitmCID] ON dbo.[tblContractNotCoveredCateryClass] ([fkitmCID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractNotCoveredService_fkCorConID] ON dbo.[tblContractNotCoveredService] ([fkCorConID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractNotCoveredService_fkItmID] ON dbo.[tblContractNotCoveredService] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractNotCoveredServicesClass_fkClssID] ON dbo.[tblContractNotCoveredServicesClass] ([fkClssID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractNotCoveredServicesClass_fkCorConID] ON dbo.[tblContractNotCoveredServicesClass] ([fkCorConID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblContractNotCoveredServicesClass_fkItmID] ON dbo.[tblContractNotCoveredServicesClass] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCorporate_fkccnID] ON dbo.[tblCorporate] ([fkccnID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCorporate_fkClssID] ON dbo.[tblCorporate] ([fkClssID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCorporate_fkCorTID] ON dbo.[tblCorporate] ([fkCorTID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCorporate_fkCtyID] ON dbo.[tblCorporate] ([fkCtyID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCorporate_fkCurrID] ON dbo.[tblCorporate] ([fkCurrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCorporate_fkdbtID] ON dbo.[tblCorporate] ([fkdbtID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCorporate_fkEntID] ON dbo.[tblCorporate] ([fkEntID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCorporate_fkGvnID] ON dbo.[tblCorporate] ([fkGvnID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCorporate_fkinsID] ON dbo.[tblCorporate] ([fkinsID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCorporate_fkinsPID] ON dbo.[tblCorporate] ([fkinsPID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCorporate_fkpayID] ON dbo.[tblCorporate] ([fkpayID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCorporate_fkpmthID] ON dbo.[tblCorporate] ([fkpmthID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCorporateAccount_fkCorpID] ON dbo.[tblCorporateAccount] ([fkCorpID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCorporateContract_fkCorpID] ON dbo.[tblCorporateContract] ([fkCorpID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCorporateJob_fkCorpID] ON dbo.[tblCorporateJob] ([fkCorpID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCorporatePatientClass_fkClssID] ON dbo.[tblCorporatePatientClass] ([fkClssID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCorporatePatientClass_fkCorpID] ON dbo.[tblCorporatePatientClass] ([fkCorpID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCreditor_fkbnfID] ON dbo.[tblCreditor] ([fkbnfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCreditorLedger_fkJesID] ON dbo.[tblCreditorLedger] ([fkJesID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCustomerCategory_fkCusID] ON dbo.[tblCustomerCategory] ([fkCusID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCustomerCategoryMap_fkCusCatID] ON dbo.[tblCustomerCategoryMap] ([fkCusCatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCustomers_fkCnrID] ON dbo.[tblCustomers] ([fkCnrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCustomers_fkCtyID] ON dbo.[tblCustomers] ([fkCtyID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCustomers_fkCurrID] ON dbo.[tblCustomers] ([fkCurrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCustomers_fkCusTID] ON dbo.[tblCustomers] ([fkCusTID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCustomers_fkpmthID] ON dbo.[tblCustomers] ([fkpmthID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblCustomers_fkstrID] ON dbo.[tblCustomers] ([fkstrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDailyCostCenter_fkAcctID] ON dbo.[tblDailyCostCenter] ([fkAcctID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDailyCostCenter_fkccnID] ON dbo.[tblDailyCostCenter] ([fkccnID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDailyCostCenter_fkDlyEntdtId] ON dbo.[tblDailyCostCenter] ([fkDlyEntdtId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDailyEntry_fkDlyEntTyId] ON dbo.[tblDailyEntry] ([fkDlyEntTyId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDailyEntryDetails_fkDlyEntdtId] ON dbo.[tblDailyEntryDetails] ([fkDlyEntdtId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDailyEntryDetails_fkDlyEntdtTyId] ON dbo.[tblDailyEntryDetails] ([fkDlyEntdtTyId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDailyEntryDocImage_fkDlyEntdtId] ON dbo.[tblDailyEntryDocImage] ([fkDlyEntdtId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDailyEntryDocImage_fkDocID] ON dbo.[tblDailyEntryDocImage] ([fkDocID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDailyEntryDocImage_fkDocTID] ON dbo.[tblDailyEntryDocImage] ([fkDocTID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDebtor_fkbnfID] ON dbo.[tblDebtor] ([fkbnfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDebtor_fkDOCTID] ON dbo.[tblDebtor] ([fkDOCTID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDebtorLedger_fkJesID] ON dbo.[tblDebtorLedger] ([fkJesID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDefaultAccountMap_fkAcctID] ON dbo.[tblDefaultAccountMap] ([fkAcctID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDelivery_fkempID] ON dbo.[tblDelivery] ([fkempID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryAssignment_fkDelvID] ON dbo.[tblDeliveryAssignment] ([fkDelvID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryAssignment_fkDrvID] ON dbo.[tblDeliveryAssignment] ([fkDrvID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryCompany_fkAcctID] ON dbo.[tblDeliveryCompany] ([fkAcctID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryCompany_fkstrID] ON dbo.[tblDeliveryCompany] ([fkstrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryDriver_fkStrID] ON dbo.[tblDeliveryDriver] ([fkStrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryInvoice_fkCusID] ON dbo.[tblDeliveryInvoice] ([fkCusID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryInvoice_fkdlcmID] ON dbo.[tblDeliveryInvoice] ([fkdlcmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryInvoice_fkdlzID] ON dbo.[tblDeliveryInvoice] ([fkdlzID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryInvoice_fkDocID] ON dbo.[tblDeliveryInvoice] ([fkDocID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryInvoice_fkDOCTID] ON dbo.[tblDeliveryInvoice] ([fkDOCTID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryInvoice_fkDrvID] ON dbo.[tblDeliveryInvoice] ([fkDrvID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryInvoice_fkEmpID] ON dbo.[tblDeliveryInvoice] ([fkEmpID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryInvoice_fksorID] ON dbo.[tblDeliveryInvoice] ([fksorID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryInvoice_fkStrID] ON dbo.[tblDeliveryInvoice] ([fkStrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryOrder_fkCusID] ON dbo.[tblDeliveryOrder] ([fkCusID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryOrder_fkdlcmID] ON dbo.[tblDeliveryOrder] ([fkdlcmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryOrder_fkdlzID] ON dbo.[tblDeliveryOrder] ([fkdlzID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryOrder_fkDocID] ON dbo.[tblDeliveryOrder] ([fkDocID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryOrder_fkDOCTID] ON dbo.[tblDeliveryOrder] ([fkDOCTID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryOrder_fkDrvID] ON dbo.[tblDeliveryOrder] ([fkDrvID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryOrder_fkEmpID] ON dbo.[tblDeliveryOrder] ([fkEmpID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryOrder_fkStrId] ON dbo.[tblDeliveryOrder] ([fkStrId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeliveryZone_fkStrID] ON dbo.[tblDeliveryZone] ([fkStrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDentalClinicImages_fkVstID] ON dbo.[tblDentalClinicImages] ([fkVstID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDentalClinicVisits_fkDenProID] ON dbo.[tblDentalClinicVisits] ([fkDenProID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDentalClinicVisits_fkdgnID] ON dbo.[tblDentalClinicVisits] ([fkdgnID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDentalClinicVisits_fkDrID] ON dbo.[tblDentalClinicVisits] ([fkDrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDentalClinicVisits_fkPatID] ON dbo.[tblDentalClinicVisits] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDepartment_fkComID] ON dbo.[tblDepartment] ([fkComID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDepartment_fkParentID] ON dbo.[tblDepartment] ([fkParentID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDepartmentAttendancePolicy_fkapcid] ON dbo.[tblDepartmentAttendancePolicy] ([fkapcid] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDepartmentAttendanceSchedule_fkshfID] ON dbo.[tblDepartmentAttendanceSchedule] ([fkshfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDevicePrivateMessage_fksumid] ON dbo.[tblDevicePrivateMessage] ([fksumid] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDevicePublicMessage_fksumid] ON dbo.[tblDevicePublicMessage] ([fksumid] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDeviceWorkCode_fkComId] ON dbo.[tblDeviceWorkCode] ([fkComId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDiagnosis_dgnParentID] ON dbo.[tblDiagnosis] ([dgnParentID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDocEffectDetails_fkDcEfID] ON dbo.[tblDocEffectDetails] ([fkDcEfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDoctor_fkAcctID] ON dbo.[tblDoctor] ([fkAcctID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDoctor_fkccnID] ON dbo.[tblDoctor] ([fkccnID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDoctor_fkClncID] ON dbo.[tblDoctor] ([fkClncID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDoctor_fkDiscountAcctID] ON dbo.[tblDoctor] ([fkDiscountAcctID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDoctor_fkdptID] ON dbo.[tblDoctor] ([fkdptID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDoctor_fkempID] ON dbo.[tblDoctor] ([fkempID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDoctor_fkgrdID] ON dbo.[tblDoctor] ([fkgrdID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDoctor_fkNatID] ON dbo.[tblDoctor] ([fkNatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDoctor_fkStrID] ON dbo.[tblDoctor] ([fkStrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDoctorSheet_fkDrID] ON dbo.[tblDoctorSheet] ([fkDrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblDocTypeAccount_fkAcctID] ON dbo.[tblDocTypeAccount] ([fkAcctID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployee_fkCtyID] ON dbo.[tblEmployee] ([fkCtyID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployee_fkempManagerID] ON dbo.[tblEmployee] ([fkempManagerID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployee_fkJobID] ON dbo.[tblEmployee] ([fkJobID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployee_fkNatID] ON dbo.[tblEmployee] ([fkNatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployee_fkposID] ON dbo.[tblEmployee] ([fkposID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployee_fkSuperiorID] ON dbo.[tblEmployee] ([fkSuperiorID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployeeAttendanceIdentity_fkDevID] ON dbo.[tblEmployeeAttendanceIdentity] ([fkDevID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployeeAttendanceSchedule_fkshfID] ON dbo.[tblEmployeeAttendanceSchedule] ([fkshfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployeeBankAccount_fkempID] ON dbo.[tblEmployeeBankAccount] ([fkempID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployeeContract_fkcntID] ON dbo.[tblEmployeeContract] ([fkcntID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployeeFamily_fkefrID] ON dbo.[tblEmployeeFamily] ([fkefrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployeeFamily_fkNatID] ON dbo.[tblEmployeeFamily] ([fkNatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployeeImport_fkdptID] ON dbo.[tblEmployeeImport] ([fkdptID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployeeImport_fkempID] ON dbo.[tblEmployeeImport] ([fkempID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployeeImport_fkStrId] ON dbo.[tblEmployeeImport] ([fkStrId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployeeInsurance_fkinsID] ON dbo.[tblEmployeeInsurance] ([fkinsID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployeeOvertime_eotApprovedBy] ON dbo.[tblEmployeeOvertime] ([eotApprovedBy] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployeeOvertime_fkadyID] ON dbo.[tblEmployeeOvertime] ([fkadyID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployeeWorkflowRole_fkwfrId] ON dbo.[tblEmployeeWorkflowRole] ([fkwfrId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployerSalaryDoc_fkAcpID] ON dbo.[tblEmployerSalaryDoc] ([fkAcpID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployerSalaryDoc_fkCurrID] ON dbo.[tblEmployerSalaryDoc] ([fkCurrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployerSalaryDoc_fkDocID] ON dbo.[tblEmployerSalaryDoc] ([fkDocID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployerSalaryDoc_fkdptID] ON dbo.[tblEmployerSalaryDoc] ([fkdptID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployerSalaryDocDetails_fkDepitAcctID] ON dbo.[tblEmployerSalaryDocDetails] ([fkDepitAcctID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployerSalaryDocDetails_fkDepitccnID] ON dbo.[tblEmployerSalaryDocDetails] ([fkDepitccnID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployerSalaryTerm_fkCreditAcctID] ON dbo.[tblEmployerSalaryTerm] ([fkCreditAcctID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployerSalaryTerm_fkCreditccnID] ON dbo.[tblEmployerSalaryTerm] ([fkCreditccnID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployerSalaryTerm_fkDepitAcctID] ON dbo.[tblEmployerSalaryTerm] ([fkDepitAcctID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployerSalaryTerm_fkDepitccnID] ON dbo.[tblEmployerSalaryTerm] ([fkDepitccnID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployerSalaryTerm_fkstatID] ON dbo.[tblEmployerSalaryTerm] ([fkstatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEmployerSalaryTerm_fkstID] ON dbo.[tblEmployerSalaryTerm] ([fkstID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEncounter_fkaptID] ON dbo.[tblEncounter] ([fkaptID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEncounter_fkdptID] ON dbo.[tblEncounter] ([fkdptID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEncounterDiagnosis_fkdgnID] ON dbo.[tblEncounterDiagnosis] ([fkdgnID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEncounterDiagnosis_fkencID] ON dbo.[tblEncounterDiagnosis] ([fkencID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEncounterService_fkhprID] ON dbo.[tblEncounterService] ([fkhprID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEncounterService_fkItmID] ON dbo.[tblEncounterService] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEyeClinicImages_fkEVstID] ON dbo.[tblEyeClinicImages] ([fkEVstID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEyeClinicVisits_fkdgnID] ON dbo.[tblEyeClinicVisits] ([fkdgnID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEyeClinicVisits_fkDrID] ON dbo.[tblEyeClinicVisits] ([fkDrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEyeClinicVisits_fkEyTstID] ON dbo.[tblEyeClinicVisits] ([fkEyTstID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblEyeClinicVisits_fkPatID] ON dbo.[tblEyeClinicVisits] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblFollowers_fkdrID] ON dbo.[tblFollowers] ([fkdrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblFollowers_fkFlwUpID] ON dbo.[tblFollowers] ([fkFlwUpID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblFollowUp_fkClncID] ON dbo.[tblFollowUp] ([fkClncID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblFollowUp_fkCnltID] ON dbo.[tblFollowUp] ([fkCnltID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblFollowUp_fkdrID] ON dbo.[tblFollowUp] ([fkdrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblFollowUp_fkencID] ON dbo.[tblFollowUp] ([fkencID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblFollowUp_fkFollowUpEncID] ON dbo.[tblFollowUp] ([fkFollowUpEncID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblFollowUp_fkhprID] ON dbo.[tblFollowUp] ([fkhprID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblFollowUp_fkPatID] ON dbo.[tblFollowUp] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblFormTabs_fkFrmID] ON dbo.[tblFormTabs] ([fkFrmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblFormTabsAuthentication_fkFrmTbId] ON dbo.[tblFormTabsAuthentication] ([fkFrmTbId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblFormTabsAuthentication_fkUsrId] ON dbo.[tblFormTabsAuthentication] ([fkUsrId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblGeneralLedger_fkCredID] ON dbo.[tblGeneralLedger] ([fkCredID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblGeneralLedger_fkJesID] ON dbo.[tblGeneralLedger] ([fkJesID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHISBed_fkBedTID] ON dbo.[tblHISBed] ([fkBedTID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHISBedAssignment_fkbedID] ON dbo.[tblHISBedAssignment] ([fkbedID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHISBedItem_fkbedID] ON dbo.[tblHISBedItem] ([fkbedID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHISBedItem_fkItmID] ON dbo.[tblHISBedItem] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHISBedServices_fkbedID] ON dbo.[tblHISBedServices] ([fkbedID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHISBedServices_fkItmID] ON dbo.[tblHISBedServices] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHISProvider_fkdptID] ON dbo.[tblHISProvider] ([fkdptID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHolidayAttendanceRule_fkagrId] ON dbo.[tblHolidayAttendanceRule] ([fkagrId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHotelFolio_fkCusID] ON dbo.[tblHotelFolio] ([fkCusID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHotelFolio_fkhrsID] ON dbo.[tblHotelFolio] ([fkhrsID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHotelFolioLine_fkhfoID] ON dbo.[tblHotelFolioLine] ([fkhfoID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHotelFolioLine_fkItmID] ON dbo.[tblHotelFolioLine] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHotelProperty_fkStrID] ON dbo.[tblHotelProperty] ([fkStrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHotelRatePlan_fkhrtID] ON dbo.[tblHotelRatePlan] ([fkhrtID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHotelRatePlan_fkhtlID] ON dbo.[tblHotelRatePlan] ([fkhtlID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHotelReservation_fkCusID] ON dbo.[tblHotelReservation] ([fkCusID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHotelReservation_fkhrmID] ON dbo.[tblHotelReservation] ([fkhrmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHotelReservation_fkhrpID] ON dbo.[tblHotelReservation] ([fkhrpID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHotelReservation_fkhrtID] ON dbo.[tblHotelReservation] ([fkhrtID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHotelReservation_fkhtlID] ON dbo.[tblHotelReservation] ([fkhtlID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHotelRoom_fkFlrID] ON dbo.[tblHotelRoom] ([fkFlrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHotelRoom_fkhrtID] ON dbo.[tblHotelRoom] ([fkhrtID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHotelRoom_fkhtlID] ON dbo.[tblHotelRoom] ([fkhtlID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHotelRoomType_fkhtlID] ON dbo.[tblHotelRoomType] ([fkhtlID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblHouses_fkFlrID] ON dbo.[tblHouses] ([fkFlrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblInstallmentCompanySettlement_fkpmthID] ON dbo.[tblInstallmentCompanySettlement] ([fkpmthID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblInstallmentCompanySettlementDetails_fkIctID] ON dbo.[tblInstallmentCompanySettlementDetails] ([fkIctID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblInsurancePolicies_fkClssID] ON dbo.[tblInsurancePolicies] ([fkClssID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblInsurancePolicies_fkinsID] ON dbo.[tblInsurancePolicies] ([fkinsID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblInsuranceProvider_fkpayID] ON dbo.[tblInsuranceProvider] ([fkpayID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblInsuranceSchemaPricing_fkinsID] ON dbo.[tblInsuranceSchemaPricing] ([fkinsID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblInsuranceSchemaPricing_fkItmID] ON dbo.[tblInsuranceSchemaPricing] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblInventoryBalanceing_fkempID] ON dbo.[tblInventoryBalanceing] ([fkempID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblItemCategories_ParentitmCID] ON dbo.[tblItemCategories] ([ParentitmCID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblItemComponents_fkItmUID] ON dbo.[tblItemComponents] ([fkItmUID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblItemCosts_fkItmUID] ON dbo.[tblItemCosts] ([fkItmUID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblItemExpirateQuan_fkItmID] ON dbo.[tblItemExpirateQuan] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblItemExpirateQuan_fkItmUID] ON dbo.[tblItemExpirateQuan] ([fkItmUID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblItemExpirateQuan_fkStrId] ON dbo.[tblItemExpirateQuan] ([fkStrId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblItemExpiredate_fkAcctID] ON dbo.[tblItemExpiredate] ([fkAcctID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblItemExpiredate_fkContID] ON dbo.[tblItemExpiredate] ([fkContID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblItemExpiredate_fkItmUID] ON dbo.[tblItemExpiredate] ([fkItmUID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblItemManufacturing_fkitmID] ON dbo.[tblItemManufacturing] ([fkitmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblItemOffers_fkItmUID] ON dbo.[tblItemOffers] ([fkItmUID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblItemPricePlans_fkPSTID] ON dbo.[tblItemPricePlans] ([fkPSTID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblItemPricing_fkItmID] ON dbo.[tblItemPricing] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblItemPricing_fkitppID] ON dbo.[tblItemPricing] ([fkitppID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblItemPricing_fkStrId] ON dbo.[tblItemPricing] ([fkStrId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblItemPricQuantity_fkItmID] ON dbo.[tblItemPricQuantity] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblItemPricQuantity_fkStrId] ON dbo.[tblItemPricQuantity] ([fkStrId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblItemService_fkitmID] ON dbo.[tblItemService] ([fkitmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblJournalEntryLinking_LnkfkEntID] ON dbo.[tblJournalEntryLinking] ([LnkfkEntID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblJournalEntryMain_fkCurrID] ON dbo.[tblJournalEntryMain] ([fkCurrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblJournalEntrySub_fkCurrID] ON dbo.[tblJournalEntrySub] ([fkCurrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblLabAnalysis_fkDrID] ON dbo.[tblLabAnalysis] ([fkDrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblLeaveRequest_fkempAppId] ON dbo.[tblLeaveRequest] ([fkempAppId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblLeaveRequest_fklvtID] ON dbo.[tblLeaveRequest] ([fklvtID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblLedgerAccountSummary_fkCurrID] ON dbo.[tblLedgerAccountSummary] ([fkCurrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblLedgerDailySummary_fkbnfID] ON dbo.[tblLedgerDailySummary] ([fkbnfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblLedgerDailySummary_fkCurrID] ON dbo.[tblLedgerDailySummary] ([fkCurrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblLedgerMonthlySummary_fkbnfID] ON dbo.[tblLedgerMonthlySummary] ([fkbnfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblLedgerMonthlySummary_fkCurrID] ON dbo.[tblLedgerMonthlySummary] ([fkCurrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblLedgerMonthlySummary_fkdbtID] ON dbo.[tblLedgerMonthlySummary] ([fkdbtID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblLicense_fkComID] ON dbo.[tblLicense] ([fkComID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblLicense_fkStrId] ON dbo.[tblLicense] ([fkStrId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblLoyaltypoints_fkBllID] ON dbo.[tblLoyaltypoints] ([fkBllID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblMachine_fkdptID] ON dbo.[tblMachine] ([fkdptID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblMedicationOrder_fkhprID] ON dbo.[tblMedicationOrder] ([fkhprID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblNotification_fkEntID] ON dbo.[tblNotification] ([fkEntID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblNotification_fkstrID] ON dbo.[tblNotification] ([fkstrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblNotification_fkSupID] ON dbo.[tblNotification] ([fkSupID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatientAccounts_fkAcctID] ON dbo.[tblPatientAccounts] ([fkAcctID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatientAccounts_fkPatID] ON dbo.[tblPatientAccounts] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatientCheckInOut_fkbedID] ON dbo.[tblPatientCheckInOut] ([fkbedID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatientCheckInOut_fkClncID] ON dbo.[tblPatientCheckInOut] ([fkClncID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatientCheckInOut_fkDrID] ON dbo.[tblPatientCheckInOut] ([fkDrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatientCheckInOut_fkPatID] ON dbo.[tblPatientCheckInOut] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatientProcedure_fkAuthrizedDrID] ON dbo.[tblPatientProcedure] ([fkAuthrizedDrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatientProcedure_fkckInOtID] ON dbo.[tblPatientProcedure] ([fkckInOtID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatientProcedure_fkDrID] ON dbo.[tblPatientProcedure] ([fkDrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatientProcedure_fkPatID] ON dbo.[tblPatientProcedure] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatientProcedure_fkProAppID] ON dbo.[tblPatientProcedure] ([fkProAppID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatientProcedure_fkProcID] ON dbo.[tblPatientProcedure] ([fkProcID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatientProcedure_fkProcItmID] ON dbo.[tblPatientProcedure] ([fkProcItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatients_fkAcctID] ON dbo.[tblPatients] ([fkAcctID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatients_fkccnID] ON dbo.[tblPatients] ([fkccnID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatients_fkClssID] ON dbo.[tblPatients] ([fkClssID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatients_fkConComID] ON dbo.[tblPatients] ([fkConComID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatients_fkCtyID] ON dbo.[tblPatients] ([fkCtyID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatients_fkEmpID] ON dbo.[tblPatients] ([fkEmpID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatients_fkinsID] ON dbo.[tblPatients] ([fkinsID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatients_fkinsPID] ON dbo.[tblPatients] ([fkinsPID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatients_fkNatID] ON dbo.[tblPatients] ([fkNatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatients_fkPatTID] ON dbo.[tblPatients] ([fkPatTID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatients_fkpayID] ON dbo.[tblPatients] ([fkpayID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatients_fkstrParentStoreId] ON dbo.[tblPatients] ([fkstrParentStoreId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPatients_fkTrmID] ON dbo.[tblPatients] ([fkTrmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPaymentAgreement_fkCusID] ON dbo.[tblPaymentAgreement] ([fkCusID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPaymentAgreement_fkDocID] ON dbo.[tblPaymentAgreement] ([fkDocID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPaymentAgreement_fkempID] ON dbo.[tblPaymentAgreement] ([fkempID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPaymentAgreement_fkPyPlnID] ON dbo.[tblPaymentAgreement] ([fkPyPlnID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPaymentAgreement_fkSupID] ON dbo.[tblPaymentAgreement] ([fkSupID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPaymentSchedule_fkPyAgID] ON dbo.[tblPaymentSchedule] ([fkPyAgID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPaymentTransaction_fkCusID] ON dbo.[tblPaymentTransaction] ([fkCusID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPaymentTransaction_fkempID] ON dbo.[tblPaymentTransaction] ([fkempID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPaymentTransaction_fkpmthID] ON dbo.[tblPaymentTransaction] ([fkpmthID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPaymentTransaction_fkSupID] ON dbo.[tblPaymentTransaction] ([fkSupID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPaymentVoucher_fkBoxID] ON dbo.[tblPaymentVoucher] ([fkBoxID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPaymentVoucher_fkCashierID] ON dbo.[tblPaymentVoucher] ([fkCashierID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPaymentVoucher_fkCurrID] ON dbo.[tblPaymentVoucher] ([fkCurrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPaymentVoucher_fkDocID] ON dbo.[tblPaymentVoucher] ([fkDocID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPaymentVoucher_fkempID] ON dbo.[tblPaymentVoucher] ([fkempID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPaymentVoucher_fkitmID] ON dbo.[tblPaymentVoucher] ([fkitmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPaymentVoucher_fkSupID] ON dbo.[tblPaymentVoucher] ([fkSupID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPaymentVoucher_fkTrsID] ON dbo.[tblPaymentVoucher] ([fkTrsID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPolicyDepartmentLimits_fkdptID] ON dbo.[tblPolicyDepartmentLimits] ([fkdptID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPolicyDepartmentLimits_fkinsPID] ON dbo.[tblPolicyDepartmentLimits] ([fkinsPID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPolicyDepartmentLimits_fkTrmID] ON dbo.[tblPolicyDepartmentLimits] ([fkTrmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPolicyTerms_fkinsPID] ON dbo.[tblPolicyTerms] ([fkinsPID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPOSCashMovement_fkshfID] ON dbo.[tblPOSCashMovement] ([fkshfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPOSCashMovement_fkUsrId] ON dbo.[tblPOSCashMovement] ([fkUsrId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPosition_fkgrdID] ON dbo.[tblPosition] ([fkgrdID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPosition_fkJobID] ON dbo.[tblPosition] ([fkJobID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPosition_fkParentID] ON dbo.[tblPosition] ([fkParentID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPosition_fkStrID] ON dbo.[tblPosition] ([fkStrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPOSPayment_fkDocID] ON dbo.[tblPOSPayment] ([fkDocID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPOSPayment_fkDOCTID] ON dbo.[tblPOSPayment] ([fkDOCTID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPOSPayment_fkpmthID] ON dbo.[tblPOSPayment] ([fkpmthID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPOSPayment_fkshfID] ON dbo.[tblPOSPayment] ([fkshfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPOSTerminal_fkAcctID] ON dbo.[tblPOSTerminal] ([fkAcctID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPOSTerminal_fkStrID] ON dbo.[tblPOSTerminal] ([fkStrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPrescription_fkDrID] ON dbo.[tblPrescription] ([fkDrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPrescription_fkPatID] ON dbo.[tblPrescription] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPrescription_fkSupID] ON dbo.[tblPrescription] ([fkSupID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPrescriptionAnalysis_fkAnalyID] ON dbo.[tblPrescriptionAnalysis] ([fkAnalyID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPrescriptionAnalysis_fkItmID] ON dbo.[tblPrescriptionAnalysis] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPrescriptionAnalysis_fkPatID] ON dbo.[tblPrescriptionAnalysis] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPrescriptionAnalysis_fkPresID] ON dbo.[tblPrescriptionAnalysis] ([fkPresID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPrescriptionComment_fkPresID] ON dbo.[tblPrescriptionComment] ([fkPresID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPrescriptionDiagnosis_fkdgnID] ON dbo.[tblPrescriptionDiagnosis] ([fkdgnID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPrescriptionDiagnosis_fkPresID] ON dbo.[tblPrescriptionDiagnosis] ([fkPresID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPrescriptionItem_fkItmID] ON dbo.[tblPrescriptionItem] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPrescriptionItem_fkPresID] ON dbo.[tblPrescriptionItem] ([fkPresID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPrescriptionRecomendation_fkPresID] ON dbo.[tblPrescriptionRecomendation] ([fkPresID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPrescriptionRecomendation_fkRecmID] ON dbo.[tblPrescriptionRecomendation] ([fkRecmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPrescriptionSymptom_fkPresID] ON dbo.[tblPrescriptionSymptom] ([fkPresID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPrescriptionXRays_fkPresID] ON dbo.[tblPrescriptionXRays] ([fkPresID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPrescriptionXRays_fkXRayID] ON dbo.[tblPrescriptionXRays] ([fkXRayID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblProcedure_fkClncID] ON dbo.[tblProcedure] ([fkClncID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblProcedure_fkDrID] ON dbo.[tblProcedure] ([fkDrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblProcedure_fkPatID] ON dbo.[tblProcedure] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblProcedure_fkProCatID] ON dbo.[tblProcedure] ([fkProCatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblProcedureAppointment_fkaptID] ON dbo.[tblProcedureAppointment] ([fkaptID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblProcedureAppointment_fkProcID] ON dbo.[tblProcedureAppointment] ([fkProcID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblProcedureItem_fkitmID] ON dbo.[tblProcedureItem] ([fkitmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblProcedureItem_fkProcID] ON dbo.[tblProcedureItem] ([fkProcID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblProcedureOrder_fkhprID] ON dbo.[tblProcedureOrder] ([fkhprID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblProcedureOrder_fkitmID] ON dbo.[tblProcedureOrder] ([fkitmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblPurchaseInvoice_fkDeptID] ON dbo.[tblPurchaseInvoice] ([fkDeptID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRaysDoc_fkDrID] ON dbo.[tblRaysDoc] ([fkDrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRaysDoc_fkItmID] ON dbo.[tblRaysDoc] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRaysDoc_fkPatID] ON dbo.[tblRaysDoc] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRaysDocImage_fkDOCTID] ON dbo.[tblRaysDocImage] ([fkDOCTID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRaysDocImage_fkRayID] ON dbo.[tblRaysDocImage] ([fkRayID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMAdjustment_fkclmID] ON dbo.[tblRCMAdjustment] ([fkclmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMAdjustment_fkinvID] ON dbo.[tblRCMAdjustment] ([fkinvID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMAdjustment_fkpatID] ON dbo.[tblRCMAdjustment] ([fkpatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMAuthorization_fkcovID] ON dbo.[tblRCMAuthorization] ([fkcovID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMAuthorization_fkencID] ON dbo.[tblRCMAuthorization] ([fkencID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMAuthorization_fkpayID] ON dbo.[tblRCMAuthorization] ([fkpayID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMCharge_fkcovID] ON dbo.[tblRCMCharge] ([fkcovID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMCharge_fkensID] ON dbo.[tblRCMCharge] ([fkensID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMCharge_fkItmID] ON dbo.[tblRCMCharge] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMCharge_fkpayID] ON dbo.[tblRCMCharge] ([fkpayID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMClaim_fkautID] ON dbo.[tblRCMClaim] ([fkautID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMClaim_fkcovID] ON dbo.[tblRCMClaim] ([fkcovID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMClaim_fkencID] ON dbo.[tblRCMClaim] ([fkencID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMClaimDetail_fkchgID] ON dbo.[tblRCMClaimDetail] ([fkchgID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMClaimDetail_fkdgnID] ON dbo.[tblRCMClaimDetail] ([fkdgnID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMClaimDetail_fkItmID] ON dbo.[tblRCMClaimDetail] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMDenial_fkcldID] ON dbo.[tblRCMDenial] ([fkcldID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMDenial_fkclmID] ON dbo.[tblRCMDenial] ([fkclmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMFeeSchedule_fkpayID] ON dbo.[tblRCMFeeSchedule] ([fkpayID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMFeeSchedule_fkpdlmID] ON dbo.[tblRCMFeeSchedule] ([fkpdlmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMInvoice_fkencID] ON dbo.[tblRCMInvoice] ([fkencID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMInvoice_fkpatID] ON dbo.[tblRCMInvoice] ([fkpatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMInvoiceDetail_fkchgID] ON dbo.[tblRCMInvoiceDetail] ([fkchgID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMInvoiceDetail_fkItmID] ON dbo.[tblRCMInvoiceDetail] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMPayer_fkCtyID] ON dbo.[tblRCMPayer] ([fkCtyID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMRemittance_fkpayID] ON dbo.[tblRCMRemittance] ([fkpayID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRCMRemittanceDetail_fkremID] ON dbo.[tblRCMRemittanceDetail] ([fkremID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRecomendation_fkDrID] ON dbo.[tblRecomendation] ([fkDrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRentcontract_fkAcctID] ON dbo.[tblRentcontract] ([fkAcctID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRentcontract_fkccnID] ON dbo.[tblRentcontract] ([fkccnID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRentcontract_fkCurrID] ON dbo.[tblRentcontract] ([fkCurrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRentcontract_fkEntID] ON dbo.[tblRentcontract] ([fkEntID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRentcontract_fkItmID] ON dbo.[tblRentcontract] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRentcontract_fkNatID1] ON dbo.[tblRentcontract] ([fkNatID1] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRentcontract_fkNatID2] ON dbo.[tblRentcontract] ([fkNatID2] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRentitems_fkItmID] ON dbo.[tblRentitems] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRentsmshist_fkCusID] ON dbo.[tblRentsmshist] ([fkCusID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRentsmshist_fkstrID] ON dbo.[tblRentsmshist] ([fkstrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRepresentative_fkCurrID] ON dbo.[tblRepresentative] ([fkCurrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRestaurantReservation_fkCusID] ON dbo.[tblRestaurantReservation] ([fkCusID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRestaurantReservation_fkrstID] ON dbo.[tblRestaurantReservation] ([fkrstID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRestaurantReservation_fkStrId] ON dbo.[tblRestaurantReservation] ([fkStrId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRestaurantTable_fkrttID] ON dbo.[tblRestaurantTable] ([fkrttID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRestaurantTable_fkstrID] ON dbo.[tblRestaurantTable] ([fkstrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRolePermission_fkcntId] ON dbo.[tblRolePermission] ([fkcntId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRoomRegister_fkbedID] ON dbo.[tblRoomRegister] ([fkbedID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRoomRegister_fkckInOtID] ON dbo.[tblRoomRegister] ([fkckInOtID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRoomRegister_fkhrmID] ON dbo.[tblRoomRegister] ([fkhrmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRoomRegister_fkhrtID] ON dbo.[tblRoomRegister] ([fkhrtID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRoomRegister_fkPatID] ON dbo.[tblRoomRegister] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRoomTransfer_fkckInOtID] ON dbo.[tblRoomTransfer] ([fkckInOtID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRoomTransfer_fkfrombedID] ON dbo.[tblRoomTransfer] ([fkfrombedID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRoomTransfer_fkfromhrmID] ON dbo.[tblRoomTransfer] ([fkfromhrmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRoomTransfer_fkhrtID] ON dbo.[tblRoomTransfer] ([fkhrtID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRoomTransfer_fkPatID] ON dbo.[tblRoomTransfer] ([fkPatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRoomTransfer_fktobedID] ON dbo.[tblRoomTransfer] ([fktobedID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblRoomTransfer_fktohrmID] ON dbo.[tblRoomTransfer] ([fktohrmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalaryTerms_fkCreditAcctID] ON dbo.[tblSalaryTerms] ([fkCreditAcctID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalaryTerms_fkCreditcccID] ON dbo.[tblSalaryTerms] ([fkCreditcccID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalaryTerms_fkCreditccnID] ON dbo.[tblSalaryTerms] ([fkCreditccnID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalaryTerms_fkCreditstatID] ON dbo.[tblSalaryTerms] ([fkCreditstatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalaryTerms_fkDepitAcctID] ON dbo.[tblSalaryTerms] ([fkDepitAcctID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalaryTerms_fkDepitcccID] ON dbo.[tblSalaryTerms] ([fkDepitcccID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalaryTerms_fkDepitccnID] ON dbo.[tblSalaryTerms] ([fkDepitccnID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalaryTerms_fkDepitstatID] ON dbo.[tblSalaryTerms] ([fkDepitstatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalaryTerms_fksigID] ON dbo.[tblSalaryTerms] ([fksigID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalaryTerms_fkslwID] ON dbo.[tblSalaryTerms] ([fkslwID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalaryTerms_fkstatID] ON dbo.[tblSalaryTerms] ([fkstatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalaryTerms_fkstfID] ON dbo.[tblSalaryTerms] ([fkstfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalaryTerms_fkstgID] ON dbo.[tblSalaryTerms] ([fkstgID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesBillDetails_fkccnID] ON dbo.[tblSalesBillDetails] ([fkccnID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesBillDetails_fkWarhID] ON dbo.[tblSalesBillDetails] ([fkWarhID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesBillMain_fkCurrID] ON dbo.[tblSalesBillMain] ([fkCurrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesBillMain_fkdbtID] ON dbo.[tblSalesBillMain] ([fkdbtID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesBillMain_fkDocID] ON dbo.[tblSalesBillMain] ([fkDocID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesBillMain_fkDrvID] ON dbo.[tblSalesBillMain] ([fkDrvID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesBillMain_fkEntID] ON dbo.[tblSalesBillMain] ([fkEntID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesBillMain_fkpoTID] ON dbo.[tblSalesBillMain] ([fkpoTID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesBillMain_fkrstID] ON dbo.[tblSalesBillMain] ([fkrstID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesBillMain_fkshfID] ON dbo.[tblSalesBillMain] ([fkshfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesBillMain_fkStrID] ON dbo.[tblSalesBillMain] ([fkStrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesCreditNote_fkBllID] ON dbo.[tblSalesCreditNote] ([fkBllID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesCreditNote_fkCusID] ON dbo.[tblSalesCreditNote] ([fkCusID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesDeliveryDetail_fkbatID] ON dbo.[tblSalesDeliveryDetail] ([fkbatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesDeliveryDetail_fkdelInvID] ON dbo.[tblSalesDeliveryDetail] ([fkdelInvID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesDeliveryDetail_fkItmID] ON dbo.[tblSalesDeliveryDetail] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesDeliveryDetail_fkitmvrID] ON dbo.[tblSalesDeliveryDetail] ([fkitmvrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesDeliveryDetail_fkserID] ON dbo.[tblSalesDeliveryDetail] ([fkserID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesOrder_fkrstID] ON dbo.[tblSalesOrder] ([fkrstID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesOrder_fkshfID] ON dbo.[tblSalesOrder] ([fkshfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesOrder_fksqtdID] ON dbo.[tblSalesOrder] ([fksqtdID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesOrderDetail_fkitmvrID] ON dbo.[tblSalesOrderDetail] ([fkitmvrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesQuotation_fkCurrID] ON dbo.[tblSalesQuotation] ([fkCurrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesQuotation_fkCusTID] ON dbo.[tblSalesQuotation] ([fkCusTID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesQuotation_fkstrID] ON dbo.[tblSalesQuotation] ([fkstrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesQuotationDetail_fkItmID] ON dbo.[tblSalesQuotationDetail] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesQuotationDetail_fkitmvrID] ON dbo.[tblSalesQuotationDetail] ([fkitmvrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesQuotationDetail_fksqtID] ON dbo.[tblSalesQuotationDetail] ([fksqtID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesReturn_fkBllID] ON dbo.[tblSalesReturn] ([fkBllID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesReturn_fkCusID] ON dbo.[tblSalesReturn] ([fkCusID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesReturn_fkStrID] ON dbo.[tblSalesReturn] ([fkStrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesReturnDetail_fkbatID] ON dbo.[tblSalesReturnDetail] ([fkbatID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesReturnDetail_fkItmID] ON dbo.[tblSalesReturnDetail] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesReturnDetail_fkitmvrID] ON dbo.[tblSalesReturnDetail] ([fkitmvrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesReturnDetail_fkserID] ON dbo.[tblSalesReturnDetail] ([fkserID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblSalesReturnDetail_fksrtID] ON dbo.[tblSalesReturnDetail] ([fksrtID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblServerInfo_fkComID] ON dbo.[tblServerInfo] ([fkComID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblServerInfo_fkStrID] ON dbo.[tblServerInfo] ([fkStrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblServicesLabDetails_fkItmID] ON dbo.[tblServicesLabDetails] ([fkItmID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblShift_fkpoTID] ON dbo.[tblShift] ([fkpoTID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblStoreImg_fkstrID] ON dbo.[tblStoreImg] ([fkstrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblStores_fkComID] ON dbo.[tblStores] ([fkComID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblStores_fkCtyID] ON dbo.[tblStores] ([fkCtyID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblStores_fkstrParentStoreId] ON dbo.[tblStores] ([fkstrParentStoreId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblTablereserve_fkrstID] ON dbo.[tblTablereserve] ([fkrstID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblTemporaryAttendanceSchedule_fkatiId] ON dbo.[tblTemporaryAttendanceSchedule] ([fkatiId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblTreasury_fkCurrID] ON dbo.[tblTreasury] ([fkCurrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblUserPermission_fkcntId] ON dbo.[tblUserPermission] ([fkcntId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblUserSecurity_fkUsrId] ON dbo.[tblUserSecurity] ([fkUsrId] ASC);
CREATE NONCLUSTERED INDEX [IX_tblVoucher_fkCurrID] ON dbo.[tblVoucher] ([fkCurrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblVoucherLoyalty_fkSupID] ON dbo.[tblVoucherLoyalty] ([fkSupID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblXRayMaster_fkDrID] ON dbo.[tblXRayMaster] ([fkDrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblXRays_fkDrID] ON dbo.[tblXRays] ([fkDrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblZatcaAddress_fkCnrID] ON dbo.[tblZatcaAddress] ([fkCnrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblZatcaEGS_fkZtcConfID] ON dbo.[tblZatcaEGS] ([fkZtcConfID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblZatcaInvoiceAddress_fkZtcInvID] ON dbo.[tblZatcaInvoiceAddress] ([fkZtcInvID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblZatcaInvoiceLine_fkItmUID] ON dbo.[tblZatcaInvoiceLine] ([fkItmUID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblZatcaInvoicePayment_fkCurrID] ON dbo.[tblZatcaInvoicePayment] ([fkCurrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblZatcaInvoicePayment_fkZtcPyMthdID] ON dbo.[tblZatcaInvoicePayment] ([fkZtcPyMthdID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblZatcaInvoiceReference_fkBllID] ON dbo.[tblZatcaInvoiceReference] ([fkBllID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblZatcaInvoiceReference_fkDocID] ON dbo.[tblZatcaInvoiceReference] ([fkDocID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblZatcaInvoiceTax_fkTaxMapID] ON dbo.[tblZatcaInvoiceTax] ([fkTaxMapID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblZatcaPaymentMethod_fkCurrID] ON dbo.[tblZatcaPaymentMethod] ([fkCurrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblZatcaPaymentMethod_fkpmthID] ON dbo.[tblZatcaPaymentMethod] ([fkpmthID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblZatcaPhase_fkCnrID] ON dbo.[tblZatcaPhase] ([fkCnrID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblZatcaPhase_fkCtyID] ON dbo.[tblZatcaPhase] ([fkCtyID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblZatcaResponse_fkBllID] ON dbo.[tblZatcaResponse] ([fkBllID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblZatcaResponse_fkEGSID] ON dbo.[tblZatcaResponse] ([fkEGSID] ASC);
CREATE NONCLUSTERED INDEX [IX_tblZatcaResponse_fkZtcConfID] ON dbo.[tblZatcaResponse] ([fkZtcConfID] ASC);

/* ================================================================================================
   APPENDED MISSING EXTERNAL PLATFORM INTEGRATION TABLES
================================================================================================ */
/* ================================================================================================
   AYSERDB - MISSING EXTERNAL / GOVERNMENT PLATFORM INTEGRATION LAYER
   Based on: FinalAYSERDB_Constraints_Indexes(1).sql
   SQL Server 2022

   Notes:
   - tblIntegrationSettings already exists and handles internal module-to-module integration.
   - ZATCA tables already exist (tblZatcaConfiguration, tblZatcaEGS, tblZatcaInvoice,
     tblZatcaInvoiceLog, and related tables). This script does not duplicate them.
   - Existing cash-box tables are tblBoxType and tblAccountBox.
   - Existing item packaging/unit conversion is represented by tblItemUnits and tblMeasureUnits.
   - This script adds the generic external-platform connection, mapping, synchronization,
     API logging, and webhook layer. Platform seed rows are catalogs only; credentials,
     endpoint URLs, and API activation must be configured from each authority's approved docs.
================================================================================================ */
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO

/* 1. External platform catalog */
IF OBJECT_ID('dbo.tblExternalPlatform','U') IS NULL
BEGIN
    CREATE TABLE dbo.tblExternalPlatform
    (
        EplID           INT IDENTITY(1,1) NOT NULL,
        EplCode         VARCHAR(50) NOT NULL,
        EplNameAr       NVARCHAR(200) NOT NULL,
        EplNameEn       NVARCHAR(200) NULL,
        EplCountryCode  CHAR(2) NOT NULL,
        EplAuthority    NVARCHAR(200) NULL,
        EplCategory     VARCHAR(40) NOT NULL,
        EplDescription  NVARCHAR(1000) NULL,
        EplIsActive     BIT NOT NULL CONSTRAINT DF_tblExternalPlatform_IsActive DEFAULT(1),
        EplDis          BIT NOT NULL CONSTRAINT DF_tblExternalPlatform_Dis DEFAULT(0),
        EplUsrIns       INT NULL,
        EplTimIns       DATETIME2(0) NOT NULL CONSTRAINT DF_tblExternalPlatform_TimIns DEFAULT(SYSDATETIME()),
        EplUsrUpd       INT NULL,
        EplTimUpd       DATETIME2(0) NULL,
        CONSTRAINT PK_tblExternalPlatform PRIMARY KEY CLUSTERED(EplID),
        CONSTRAINT UQ_tblExternalPlatform_Code UNIQUE(EplCode),
        CONSTRAINT CK_tblExternalPlatform_Category CHECK(EplCategory IN
            ('TAX','HEALTH','HR','SOCIAL_INSURANCE','IDENTITY','MUNICIPAL','REGULATORY','OTHER'))
    );
    CREATE INDEX IX_tblExternalPlatform_Country ON dbo.tblExternalPlatform(EplCountryCode,EplIsActive);
    CREATE INDEX IX_tblExternalPlatform_Category ON dbo.tblExternalPlatform(EplCategory,EplIsActive);
END;
GO

/* 2. Per-company / per-branch platform configuration */
IF OBJECT_ID('dbo.tblExternalPlatformConfig','U') IS NULL
BEGIN
    CREATE TABLE dbo.tblExternalPlatformConfig
    (
        EpcID           BIGINT IDENTITY(1,1) NOT NULL,
        fkEplID         INT NOT NULL,
        fkComID         INT NOT NULL,
        fkStrID         INT NULL,
        EpcEnvironment  TINYINT NOT NULL CONSTRAINT DF_tblExternalPlatformConfig_Environment DEFAULT(1),
        EpcStoreScope   AS ISNULL(fkStrID,-1) PERSISTED,
        EpcIsEnabled    BIT NOT NULL CONSTRAINT DF_tblExternalPlatformConfig_Enabled DEFAULT(0),
        EpcTenantCode   NVARCHAR(200) NULL,
        EpcClientCode   NVARCHAR(200) NULL,
        EpcOrganizationNo NVARCHAR(100) NULL,
        EpcTaxOrLicenseNo NVARCHAR(100) NULL,
        EpcBaseURL      NVARCHAR(1000) NULL,
        EpcTokenURL     NVARCHAR(1000) NULL,
        EpcTimeoutSeconds INT NOT NULL CONSTRAINT DF_tblExternalPlatformConfig_Timeout DEFAULT(60),
        EpcLastConnectAt DATETIME2(0) NULL,
        EpcLastConnectStatus VARCHAR(30) NULL,
        EpcNotes        NVARCHAR(1000) NULL,
        EpcDis          BIT NOT NULL CONSTRAINT DF_tblExternalPlatformConfig_Dis DEFAULT(0),
        EpcUsrIns       INT NULL,
        EpcTimIns       DATETIME2(0) NOT NULL CONSTRAINT DF_tblExternalPlatformConfig_TimIns DEFAULT(SYSDATETIME()),
        EpcUsrUpd       INT NULL,
        EpcTimUpd       DATETIME2(0) NULL,
        CONSTRAINT PK_tblExternalPlatformConfig PRIMARY KEY CLUSTERED(EpcID),
        CONSTRAINT FK_tblExternalPlatformConfig_Platform FOREIGN KEY(fkEplID) REFERENCES dbo.tblExternalPlatform(EplID),
        CONSTRAINT FK_tblExternalPlatformConfig_Company FOREIGN KEY(fkComID) REFERENCES dbo.tblCompany(ComID),
        CONSTRAINT FK_tblExternalPlatformConfig_Store FOREIGN KEY(fkStrID) REFERENCES dbo.tblStores(StrID),
        CONSTRAINT CK_tblExternalPlatformConfig_Environment CHECK(EpcEnvironment IN(1,2,3)),
        CONSTRAINT CK_tblExternalPlatformConfig_Timeout CHECK(EpcTimeoutSeconds BETWEEN 1 AND 600),
        CONSTRAINT CK_tblExternalPlatformConfig_ConnectStatus CHECK(EpcLastConnectStatus IS NULL OR EpcLastConnectStatus IN('SUCCESS','FAILED','NOT_TESTED'))
    );
    CREATE UNIQUE INDEX UX_tblExternalPlatformConfig_Scope
        ON dbo.tblExternalPlatformConfig(fkEplID,fkComID,EpcEnvironment,EpcStoreScope);
    CREATE INDEX IX_tblExternalPlatformConfig_Company ON dbo.tblExternalPlatformConfig(fkComID,fkStrID,EpcIsEnabled);
    CREATE INDEX IX_tblExternalPlatformConfig_Platform ON dbo.tblExternalPlatformConfig(fkEplID,EpcIsEnabled);
END;
GO

/* 3. Platform endpoints / API operations */
IF OBJECT_ID('dbo.tblExternalPlatformEndpoint','U') IS NULL
BEGIN
    CREATE TABLE dbo.tblExternalPlatformEndpoint
    (
        EpeID           INT IDENTITY(1,1) NOT NULL,
        fkEplID         INT NOT NULL,
        EpeCode         VARCHAR(100) NOT NULL,
        EpeName         NVARCHAR(200) NOT NULL,
        EpeOperation    VARCHAR(20) NOT NULL,
        EpePath         NVARCHAR(1000) NOT NULL,
        EpeContentType  VARCHAR(100) NULL,
        EpeAuthType     VARCHAR(30) NULL,
        EpeIsActive     BIT NOT NULL CONSTRAINT DF_tblExternalPlatformEndpoint_Active DEFAULT(1),
        EpeDescription  NVARCHAR(1000) NULL,
        EpeDis          BIT NOT NULL CONSTRAINT DF_tblExternalPlatformEndpoint_Dis DEFAULT(0),
        EpeUsrIns       INT NULL,
        EpeTimIns       DATETIME2(0) NOT NULL CONSTRAINT DF_tblExternalPlatformEndpoint_TimIns DEFAULT(SYSDATETIME()),
        EpeUsrUpd       INT NULL,
        EpeTimUpd       DATETIME2(0) NULL,
        CONSTRAINT PK_tblExternalPlatformEndpoint PRIMARY KEY CLUSTERED(EpeID),
        CONSTRAINT FK_tblExternalPlatformEndpoint_Platform FOREIGN KEY(fkEplID) REFERENCES dbo.tblExternalPlatform(EplID),
        CONSTRAINT UQ_tblExternalPlatformEndpoint_Code UNIQUE(fkEplID,EpeCode),
        CONSTRAINT CK_tblExternalPlatformEndpoint_Operation CHECK(EpeOperation IN('GET','POST','PUT','PATCH','DELETE','SOAP'))
    );
    CREATE INDEX IX_tblExternalPlatformEndpoint_Active ON dbo.tblExternalPlatformEndpoint(fkEplID,EpeIsActive);
END;
GO

/* 4. Encrypted credentials and certificates. Store encrypted bytes, never plaintext secrets. */
IF OBJECT_ID('dbo.tblExternalPlatformCredential','U') IS NULL
BEGIN
    CREATE TABLE dbo.tblExternalPlatformCredential
    (
        EcrID           BIGINT IDENTITY(1,1) NOT NULL,
        fkEpcID         BIGINT NOT NULL,
        EcrCredentialType VARCHAR(40) NOT NULL,
        EcrName         NVARCHAR(200) NOT NULL,
        EcrClientID     NVARCHAR(500) NULL,
        EcrSecretEncrypted VARBINARY(MAX) NULL,
        EcrTokenEncrypted VARBINARY(MAX) NULL,
        EcrCertificate VARBINARY(MAX) NULL,
        EcrCertificatePasswordEncrypted VARBINARY(MAX) NULL,
        EcrThumbprint   NVARCHAR(200) NULL,
        EcrValidFrom    DATETIME2(0) NULL,
        EcrValidTo      DATETIME2(0) NULL,
        EcrIsActive     BIT NOT NULL CONSTRAINT DF_tblExternalPlatformCredential_Active DEFAULT(1),
        EcrDis          BIT NOT NULL CONSTRAINT DF_tblExternalPlatformCredential_Dis DEFAULT(0),
        EcrUsrIns       INT NULL,
        EcrTimIns       DATETIME2(0) NOT NULL CONSTRAINT DF_tblExternalPlatformCredential_TimIns DEFAULT(SYSDATETIME()),
        EcrUsrUpd       INT NULL,
        EcrTimUpd       DATETIME2(0) NULL,
        CONSTRAINT PK_tblExternalPlatformCredential PRIMARY KEY CLUSTERED(EcrID),
        CONSTRAINT FK_tblExternalPlatformCredential_Config FOREIGN KEY(fkEpcID) REFERENCES dbo.tblExternalPlatformConfig(EpcID),
        CONSTRAINT CK_tblExternalPlatformCredential_Type CHECK(EcrCredentialType IN('OAUTH2','API_KEY','BASIC','CERTIFICATE','CLIENT_CERTIFICATE','OTHER')),
        CONSTRAINT CK_tblExternalPlatformCredential_Dates CHECK(EcrValidTo IS NULL OR EcrValidFrom IS NULL OR EcrValidTo >= EcrValidFrom)
    );
    CREATE INDEX IX_tblExternalPlatformCredential_Config ON dbo.tblExternalPlatformCredential(fkEpcID,EcrIsActive);
    CREATE INDEX IX_tblExternalPlatformCredential_Expiry ON dbo.tblExternalPlatformCredential(EcrValidTo) WHERE EcrIsActive=1;
END;
GO

/* 5. Mapping between AYSER entities/codes and authority codes */
IF OBJECT_ID('dbo.tblExternalEntityMapping','U') IS NULL
BEGIN
    CREATE TABLE dbo.tblExternalEntityMapping
    (
        EemID           BIGINT IDENTITY(1,1) NOT NULL,
        fkEplID         INT NOT NULL,
        EemEntityType   VARCHAR(60) NOT NULL,
        EemLocalTable   SYSNAME NOT NULL,
        EemLocalKey     NVARCHAR(128) NOT NULL,
        EemLocalCode    NVARCHAR(200) NULL,
        EemExternalCode NVARCHAR(200) NOT NULL,
        EemExternalName NVARCHAR(500) NULL,
        EemExtraData    NVARCHAR(MAX) NULL,
        EemIsActive     BIT NOT NULL CONSTRAINT DF_tblExternalEntityMapping_Active DEFAULT(1),
        EemDis          BIT NOT NULL CONSTRAINT DF_tblExternalEntityMapping_Dis DEFAULT(0),
        EemUsrIns       INT NULL,
        EemTimIns       DATETIME2(0) NOT NULL CONSTRAINT DF_tblExternalEntityMapping_TimIns DEFAULT(SYSDATETIME()),
        EemUsrUpd       INT NULL,
        EemTimUpd       DATETIME2(0) NULL,
        CONSTRAINT PK_tblExternalEntityMapping PRIMARY KEY CLUSTERED(EemID),
        CONSTRAINT FK_tblExternalEntityMapping_Platform FOREIGN KEY(fkEplID) REFERENCES dbo.tblExternalPlatform(EplID)
    );
    CREATE UNIQUE INDEX UX_tblExternalEntityMapping_Local
        ON dbo.tblExternalEntityMapping(fkEplID,EemEntityType,EemLocalTable,EemLocalKey);
    CREATE INDEX IX_tblExternalEntityMapping_ExternalCode
        ON dbo.tblExternalEntityMapping(fkEplID,EemEntityType,EemExternalCode);
END;
GO

/* 6. Integration jobs / scheduled synchronization */
IF OBJECT_ID('dbo.tblExternalSyncJob','U') IS NULL
BEGIN
    CREATE TABLE dbo.tblExternalSyncJob
    (
        EsjID           BIGINT IDENTITY(1,1) NOT NULL,
        fkEpcID         BIGINT NOT NULL,
        fkEpeID         INT NULL,
        EsjCode         VARCHAR(100) NOT NULL,
        EsjName         NVARCHAR(200) NOT NULL,
        EsjDirection    VARCHAR(20) NOT NULL,
        EsjEntityType   VARCHAR(60) NOT NULL,
        EsjScheduleType VARCHAR(20) NOT NULL CONSTRAINT DF_tblExternalSyncJob_ScheduleType DEFAULT('MANUAL'),
        EsjCronExpression NVARCHAR(200) NULL,
        EsjIsEnabled    BIT NOT NULL CONSTRAINT DF_tblExternalSyncJob_Enabled DEFAULT(0),
        EsjLastRunAt    DATETIME2(0) NULL,
        EsjNextRunAt    DATETIME2(0) NULL,
        EsjLastStatus   VARCHAR(20) NULL,
        EsjDis          BIT NOT NULL CONSTRAINT DF_tblExternalSyncJob_Dis DEFAULT(0),
        EsjUsrIns       INT NULL,
        EsjTimIns       DATETIME2(0) NOT NULL CONSTRAINT DF_tblExternalSyncJob_TimIns DEFAULT(SYSDATETIME()),
        EsjUsrUpd       INT NULL,
        EsjTimUpd       DATETIME2(0) NULL,
        CONSTRAINT PK_tblExternalSyncJob PRIMARY KEY CLUSTERED(EsjID),
        CONSTRAINT FK_tblExternalSyncJob_Config FOREIGN KEY(fkEpcID) REFERENCES dbo.tblExternalPlatformConfig(EpcID),
        CONSTRAINT FK_tblExternalSyncJob_Endpoint FOREIGN KEY(fkEpeID) REFERENCES dbo.tblExternalPlatformEndpoint(EpeID),
        CONSTRAINT UQ_tblExternalSyncJob_Code UNIQUE(fkEpcID,EsjCode),
        CONSTRAINT CK_tblExternalSyncJob_Direction CHECK(EsjDirection IN('OUTBOUND','INBOUND','BIDIRECTIONAL')),
        CONSTRAINT CK_tblExternalSyncJob_Schedule CHECK(EsjScheduleType IN('MANUAL','INTERVAL','CRON','EVENT')),
        CONSTRAINT CK_tblExternalSyncJob_Status CHECK(EsjLastStatus IS NULL OR EsjLastStatus IN('SUCCESS','FAILED','RUNNING','PARTIAL'))
    );
    CREATE INDEX IX_tblExternalSyncJob_Due ON dbo.tblExternalSyncJob(EsjIsEnabled,EsjNextRunAt);
    CREATE INDEX IX_tblExternalSyncJob_Config ON dbo.tblExternalSyncJob(fkEpcID,EsjIsEnabled);
END;
GO

/* 7. Full API request / response audit */
IF OBJECT_ID('dbo.tblExternalApiLog','U') IS NULL
BEGIN
    CREATE TABLE dbo.tblExternalApiLog
    (
        EalID           BIGINT IDENTITY(1,1) NOT NULL,
        fkEpcID         BIGINT NOT NULL,
        fkEpeID         INT NULL,
        fkEsjID         BIGINT NULL,
        EalCorrelationID UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_tblExternalApiLog_Correlation DEFAULT(NEWID()),
        EalDirection    VARCHAR(10) NOT NULL,
        EalHTTPMethod   VARCHAR(10) NULL,
        EalRequestURL   NVARCHAR(2000) NULL,
        EalRequestHeaders NVARCHAR(MAX) NULL,
        EalRequestBody  NVARCHAR(MAX) NULL,
        EalResponseStatus INT NULL,
        EalResponseHeaders NVARCHAR(MAX) NULL,
        EalResponseBody NVARCHAR(MAX) NULL,
        EalStartedAt    DATETIME2(3) NOT NULL CONSTRAINT DF_tblExternalApiLog_Started DEFAULT(SYSDATETIME()),
        EalCompletedAt  DATETIME2(3) NULL,
        EalDurationMs   INT NULL,
        EalIsSuccess    BIT NOT NULL CONSTRAINT DF_tblExternalApiLog_Success DEFAULT(0),
        EalErrorCode    NVARCHAR(100) NULL,
        EalErrorMessage NVARCHAR(MAX) NULL,
        EalDis          BIT NOT NULL CONSTRAINT DF_tblExternalApiLog_Dis DEFAULT(0),
        CONSTRAINT PK_tblExternalApiLog PRIMARY KEY CLUSTERED(EalID),
        CONSTRAINT FK_tblExternalApiLog_Config FOREIGN KEY(fkEpcID) REFERENCES dbo.tblExternalPlatformConfig(EpcID),
        CONSTRAINT FK_tblExternalApiLog_Endpoint FOREIGN KEY(fkEpeID) REFERENCES dbo.tblExternalPlatformEndpoint(EpeID),
        CONSTRAINT FK_tblExternalApiLog_Job FOREIGN KEY(fkEsjID) REFERENCES dbo.tblExternalSyncJob(EsjID),
        CONSTRAINT CK_tblExternalApiLog_Direction CHECK(EalDirection IN('IN','OUT')),
        CONSTRAINT CK_tblExternalApiLog_Duration CHECK(EalDurationMs IS NULL OR EalDurationMs>=0)
    );
    CREATE INDEX IX_tblExternalApiLog_Config_Date ON dbo.tblExternalApiLog(fkEpcID,EalStartedAt DESC);
    CREATE INDEX IX_tblExternalApiLog_Correlation ON dbo.tblExternalApiLog(EalCorrelationID);
    CREATE INDEX IX_tblExternalApiLog_Status_Date ON dbo.tblExternalApiLog(EalIsSuccess,EalStartedAt DESC);
END;
GO

/* 8. Webhook inbox for authority-initiated callbacks */
IF OBJECT_ID('dbo.tblExternalWebhook','U') IS NULL
BEGIN
    CREATE TABLE dbo.tblExternalWebhook
    (
        EwhID           BIGINT IDENTITY(1,1) NOT NULL,
        fkEpcID         BIGINT NOT NULL,
        EwhEventID      NVARCHAR(200) NULL,
        EwhEventType    NVARCHAR(200) NOT NULL,
        EwhReceivedAt   DATETIME2(3) NOT NULL CONSTRAINT DF_tblExternalWebhook_Received DEFAULT(SYSDATETIME()),
        EwhHeaders      NVARCHAR(MAX) NULL,
        EwhPayload      NVARCHAR(MAX) NOT NULL,
        EwhSignature    NVARCHAR(1000) NULL,
        EwhProcessingStatus VARCHAR(20) NOT NULL CONSTRAINT DF_tblExternalWebhook_Status DEFAULT('PENDING'),
        EwhProcessedAt  DATETIME2(3) NULL,
        EwhErrorMessage NVARCHAR(MAX) NULL,
        CONSTRAINT PK_tblExternalWebhook PRIMARY KEY CLUSTERED(EwhID),
        CONSTRAINT FK_tblExternalWebhook_Config FOREIGN KEY(fkEpcID) REFERENCES dbo.tblExternalPlatformConfig(EpcID),
        CONSTRAINT CK_tblExternalWebhook_Status CHECK(EwhProcessingStatus IN('PENDING','PROCESSING','PROCESSED','FAILED','IGNORED'))
    );
    CREATE INDEX IX_tblExternalWebhook_Queue ON dbo.tblExternalWebhook(EwhProcessingStatus,EwhReceivedAt);
    CREATE INDEX IX_tblExternalWebhook_Event ON dbo.tblExternalWebhook(fkEpcID,EwhEventID);
END;
GO

/* 9. Seed authority/platform directory. No endpoint or live API assumptions are inserted. */
MERGE dbo.tblExternalPlatform AS T
USING (VALUES
 ('SA-ZATCA',       N'هيئة الزكاة والضريبة والجمارك - فاتورة', N'ZATCA E-Invoicing', 'SA', N'ZATCA', 'TAX'),
 ('SA-NPHIES',      N'نفيس', N'NPHIES', 'SA', N'Council of Health Insurance / NPHIES', 'HEALTH'),
 ('SA-GOSI',        N'التأمينات الاجتماعية', N'GOSI', 'SA', N'General Organization for Social Insurance', 'SOCIAL_INSURANCE'),
 ('SA-QIWA',        N'قوى', N'Qiwa', 'SA', N'Ministry of Human Resources and Social Development', 'HR'),
 ('SA-MUDAD',       N'مدد', N'Mudad', 'SA', N'Mudad', 'HR'),
 ('SA-MUQEEM',      N'مقيم', N'Muqeem', 'SA', N'Muqeem', 'IDENTITY'),
 ('SA-ABSHEER-B',   N'أبشر أعمال', N'Absher Business', 'SA', N'Ministry of Interior', 'IDENTITY'),
 ('SA-BALADY',      N'بلدي', N'Balady', 'SA', N'Ministry of Municipalities and Housing', 'MUNICIPAL'),
 ('SA-RASD',        N'رصد', N'Rasd', 'SA', N'Rasd - authority to be confirmed', 'REGULATORY'),
 ('EG-ETA-EINV',    N'مصلحة الضرائب المصرية - الفاتورة الإلكترونية', N'Egyptian ETA E-Invoice', 'EG', N'Egyptian Tax Authority', 'TAX'),
 ('EG-ETA-ERECEIPT',N'مصلحة الضرائب المصرية - الإيصال الإلكتروني', N'Egyptian ETA E-Receipt', 'EG', N'Egyptian Tax Authority', 'TAX'),
 ('EG-GAHAR',       N'الهيئة العامة للاعتماد والرقابة الصحية', N'GAHAR', 'EG', N'GAHAR', 'HEALTH'),
 ('EG-UHI',         N'منظومة التأمين الصحي الشامل', N'Egypt Universal Health Insurance', 'EG', N'Universal Health Insurance Authority', 'HEALTH'),
 ('EG-NRA',         N'مصلحة الضرائب العقارية', N'Egyptian Real Estate Tax Authority', 'EG', N'Real Estate Tax Authority', 'TAX')
) AS S(EplCode,EplNameAr,EplNameEn,EplCountryCode,EplAuthority,EplCategory)
ON T.EplCode=S.EplCode
WHEN MATCHED THEN UPDATE SET
 T.EplNameAr=S.EplNameAr,T.EplNameEn=S.EplNameEn,T.EplCountryCode=S.EplCountryCode,
 T.EplAuthority=S.EplAuthority,T.EplCategory=S.EplCategory
WHEN NOT MATCHED THEN INSERT(EplCode,EplNameAr,EplNameEn,EplCountryCode,EplAuthority,EplCategory)
 VALUES(S.EplCode,S.EplNameAr,S.EplNameEn,S.EplCountryCode,S.EplAuthority,S.EplCategory);
GO

/* 10. Confirmed existing foundations - informational result */
SELECT 'Existing cash-box master' AS ObjectPurpose, 'dbo.tblBoxType' AS ObjectName
UNION ALL SELECT 'Existing cash-box/account mapping','dbo.tblAccountBox'
UNION ALL SELECT 'Existing item units / pack conversion','dbo.tblItemUnits'
UNION ALL SELECT 'Existing unit master','dbo.tblMeasureUnits'
UNION ALL SELECT 'Existing internal module integration settings','dbo.tblIntegrationSettings'
UNION ALL SELECT 'Existing ZATCA integration','dbo.tblZatcaConfiguration / dbo.tblZatcaEGS / dbo.tblZatcaInvoice / dbo.tblZatcaInvoiceLog';
GO
-- ================================================================================================
-- AYSERDB - PACS / RIS and LIS Device Integration
-- Additive extension for radiology imaging devices and laboratory analyzers.
-- Existing HIS tables are reused; no existing tables are dropped or modified.
-- SQL Server 2022
-- ================================================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO

-- ================================================================================================
-- PACS / RIS: Radiology modalities and imaging devices
-- ================================================================================================
IF OBJECT_ID('dbo.tblPACSDevice', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblPACSDevice
    (
        PACSDeviceID       INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblPACSDevice PRIMARY KEY,
        DeviceCode         NVARCHAR(50) NOT NULL,
        DeviceName         NVARCHAR(150) NOT NULL,
        ModalityCode       NVARCHAR(10) NOT NULL,
        Manufacturer       NVARCHAR(100) NULL,
        ModelName          NVARCHAR(100) NULL,
        SerialNumber       NVARCHAR(100) NULL,
        AETitle            NVARCHAR(64) NULL,
        HostAddress        NVARCHAR(255) NULL,
        PortNumber         INT NULL,
        DepartmentID       INT NULL,
        IsEnabled          BIT NOT NULL CONSTRAINT DF_tblPACSDevice_IsEnabled DEFAULT (1),
        LastConnectionAt   DATETIME2(0) NULL,
        Notes              NVARCHAR(500) NULL,
        CreatedAt          DATETIME2(0) NOT NULL CONSTRAINT DF_tblPACSDevice_CreatedAt DEFAULT (SYSDATETIME()),
        UpdatedAt          DATETIME2(0) NULL,
        CONSTRAINT UQ_tblPACSDevice_DeviceCode UNIQUE (DeviceCode),
        CONSTRAINT CK_tblPACSDevice_Port CHECK (PortNumber IS NULL OR PortNumber BETWEEN 1 AND 65535)
    );
    CREATE UNIQUE INDEX UX_tblPACSDevice_AETitle ON dbo.tblPACSDevice(AETitle) WHERE AETitle IS NOT NULL;
    CREATE INDEX IX_tblPACSDevice_Modality_Enabled ON dbo.tblPACSDevice(ModalityCode, IsEnabled);
END;
GO

-- Radiology order/worklist: links an existing patient and existing radiology request.
IF OBJECT_ID('dbo.tblPACSWorklist', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblPACSWorklist
    (
        PACSWorklistID     BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblPACSWorklist PRIMARY KEY,
        fkRayID            INT NULL,
        fkPatID            INT NOT NULL,
        fkDrID             INT NULL,
        PACSAccessionNo    NVARCHAR(64) NOT NULL,
        RequestedProcedureID NVARCHAR(64) NULL,
        RequestedProcedureName NVARCHAR(200) NULL,
        ModalityCode       NVARCHAR(10) NOT NULL,
        ScheduledAt        DATETIME2(0) NULL,
        WorklistStatus     TINYINT NOT NULL CONSTRAINT DF_tblPACSWorklist_Status DEFAULT (0),
        ExternalOrderUID   NVARCHAR(128) NULL,
        CreatedAt          DATETIME2(0) NOT NULL CONSTRAINT DF_tblPACSWorklist_CreatedAt DEFAULT (SYSDATETIME()),
        UpdatedAt          DATETIME2(0) NULL,
        CONSTRAINT FK_tblPACSWorklist_RaysDoc FOREIGN KEY (fkRayID) REFERENCES dbo.tblRaysDoc(RayID),
        CONSTRAINT FK_tblPACSWorklist_Patient FOREIGN KEY (fkPatID) REFERENCES dbo.tblPatients(PatID),
        CONSTRAINT FK_tblPACSWorklist_Doctor FOREIGN KEY (fkDrID) REFERENCES dbo.tblDoctor(DrID),
        CONSTRAINT UQ_tblPACSWorklist_Accession UNIQUE (PACSAccessionNo),
        CONSTRAINT CK_tblPACSWorklist_Status CHECK (WorklistStatus BETWEEN 0 AND 7)
    );
    CREATE INDEX IX_tblPACSWorklist_Patient_Scheduled ON dbo.tblPACSWorklist(fkPatID, ScheduledAt);
    CREATE INDEX IX_tblPACSWorklist_Status_Modality ON dbo.tblPACSWorklist(WorklistStatus, ModalityCode);
    CREATE INDEX IX_tblPACSWorklist_RayID ON dbo.tblPACSWorklist(fkRayID) WHERE fkRayID IS NOT NULL;
END;
GO

IF OBJECT_ID('dbo.tblPACSStudy', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblPACSStudy
    (
        PACSStudyID        BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblPACSStudy PRIMARY KEY,
        PACSWorklistID     BIGINT NULL,
        PACSDeviceID       INT NULL,
        fkRayID            INT NULL,
        fkPatID            INT NOT NULL,
        StudyInstanceUID   NVARCHAR(128) NOT NULL,
        AccessionNo        NVARCHAR(64) NULL,
        StudyDateTime      DATETIME2(0) NULL,
        ModalityCode       NVARCHAR(10) NULL,
        StudyDescription   NVARCHAR(250) NULL,
        ReferringPhysician NVARCHAR(150) NULL,
        StudyStatus        TINYINT NOT NULL CONSTRAINT DF_tblPACSStudy_Status DEFAULT (0),
        StorageServer      NVARCHAR(255) NULL,
        StudyStoragePath   NVARCHAR(1000) NULL,
        IsArchived         BIT NOT NULL CONSTRAINT DF_tblPACSStudy_IsArchived DEFAULT (0),
        CreatedAt          DATETIME2(0) NOT NULL CONSTRAINT DF_tblPACSStudy_CreatedAt DEFAULT (SYSDATETIME()),
        CONSTRAINT FK_tblPACSStudy_Worklist FOREIGN KEY (PACSWorklistID) REFERENCES dbo.tblPACSWorklist(PACSWorklistID),
        CONSTRAINT FK_tblPACSStudy_Device FOREIGN KEY (PACSDeviceID) REFERENCES dbo.tblPACSDevice(PACSDeviceID),
        CONSTRAINT FK_tblPACSStudy_RaysDoc FOREIGN KEY (fkRayID) REFERENCES dbo.tblRaysDoc(RayID),
        CONSTRAINT FK_tblPACSStudy_Patient FOREIGN KEY (fkPatID) REFERENCES dbo.tblPatients(PatID),
        CONSTRAINT UQ_tblPACSStudy_StudyUID UNIQUE (StudyInstanceUID),
        CONSTRAINT CK_tblPACSStudy_Status CHECK (StudyStatus BETWEEN 0 AND 7)
    );
    CREATE INDEX IX_tblPACSStudy_Patient_Date ON dbo.tblPACSStudy(fkPatID, StudyDateTime DESC);
    CREATE INDEX IX_tblPACSStudy_Accession ON dbo.tblPACSStudy(AccessionNo) WHERE AccessionNo IS NOT NULL;
    CREATE INDEX IX_tblPACSStudy_RayID ON dbo.tblPACSStudy(fkRayID) WHERE fkRayID IS NOT NULL;
END;
GO

IF OBJECT_ID('dbo.tblPACSSeries', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblPACSSeries
    (
        PACSSeriesID       BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblPACSSeries PRIMARY KEY,
        PACSStudyID        BIGINT NOT NULL,
        SeriesInstanceUID  NVARCHAR(128) NOT NULL,
        ModalityCode       NVARCHAR(10) NULL,
        SeriesNumber       INT NULL,
        SeriesDescription  NVARCHAR(250) NULL,
        CreatedAt          DATETIME2(0) NOT NULL CONSTRAINT DF_tblPACSSeries_CreatedAt DEFAULT (SYSDATETIME()),
        CONSTRAINT FK_tblPACSSeries_Study FOREIGN KEY (PACSStudyID) REFERENCES dbo.tblPACSStudy(PACSStudyID),
        CONSTRAINT UQ_tblPACSSeries_UID UNIQUE (SeriesInstanceUID)
    );
    CREATE INDEX IX_tblPACSSeries_Study ON dbo.tblPACSSeries(PACSStudyID);
END;
GO

IF OBJECT_ID('dbo.tblPACSImageInstance', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblPACSImageInstance
    (
        PACSImageID        BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblPACSImageInstance PRIMARY KEY,
        PACSSeriesID       BIGINT NOT NULL,
        SOPInstanceUID     NVARCHAR(128) NOT NULL,
        InstanceNumber     INT NULL,
        TransferSyntaxUID  NVARCHAR(128) NULL,
        MimeType           NVARCHAR(100) NULL,
        StorageURI         NVARCHAR(1000) NOT NULL,
        FileSizeBytes      BIGINT NULL,
        ImageRows          INT NULL,
        ImageColumns       INT NULL,
        CreatedAt          DATETIME2(0) NOT NULL CONSTRAINT DF_tblPACSImageInstance_CreatedAt DEFAULT (SYSDATETIME()),
        CONSTRAINT FK_tblPACSImageInstance_Series FOREIGN KEY (PACSSeriesID) REFERENCES dbo.tblPACSSeries(PACSSeriesID),
        CONSTRAINT UQ_tblPACSImageInstance_SOPUID UNIQUE (SOPInstanceUID),
        CONSTRAINT CK_tblPACSImageInstance_FileSize CHECK (FileSizeBytes IS NULL OR FileSizeBytes >= 0)
    );
    CREATE INDEX IX_tblPACSImageInstance_Series ON dbo.tblPACSImageInstance(PACSSeriesID);
END;
GO

IF OBJECT_ID('dbo.tblPACSReport', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblPACSReport
    (
        PACSReportID       BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblPACSReport PRIMARY KEY,
        PACSStudyID        BIGINT NOT NULL,
        fkDrID             INT NULL,
        ReportVersion      INT NOT NULL CONSTRAINT DF_tblPACSReport_Version DEFAULT (1),
        ReportText         NVARCHAR(MAX) NULL,
        ReportStatus       TINYINT NOT NULL CONSTRAINT DF_tblPACSReport_Status DEFAULT (0),
        ReportedAt         DATETIME2(0) NULL,
        ApprovedAt         DATETIME2(0) NULL,
        ApprovedBy         INT NULL,
        CreatedAt          DATETIME2(0) NOT NULL CONSTRAINT DF_tblPACSReport_CreatedAt DEFAULT (SYSDATETIME()),
        CONSTRAINT FK_tblPACSReport_Study FOREIGN KEY (PACSStudyID) REFERENCES dbo.tblPACSStudy(PACSStudyID),
        CONSTRAINT FK_tblPACSReport_Doctor FOREIGN KEY (fkDrID) REFERENCES dbo.tblDoctor(DrID),
        CONSTRAINT UQ_tblPACSReport_Study_Version UNIQUE (PACSStudyID, ReportVersion),
        CONSTRAINT CK_tblPACSReport_Status CHECK (ReportStatus BETWEEN 0 AND 5)
    );
    CREATE INDEX IX_tblPACSReport_Study_Status ON dbo.tblPACSReport(PACSStudyID, ReportStatus);
END;
GO

IF OBJECT_ID('dbo.tblPACSInterfaceLog', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblPACSInterfaceLog
    (
        PACSLogID          BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblPACSInterfaceLog PRIMARY KEY,
        PACSDeviceID       INT NULL,
        PACSStudyID        BIGINT NULL,
        MessageType        NVARCHAR(40) NOT NULL,
        Direction          CHAR(1) NOT NULL,
        MessageControlID   NVARCHAR(128) NULL,
        IsSuccess          BIT NOT NULL CONSTRAINT DF_tblPACSInterfaceLog_IsSuccess DEFAULT (0),
        ErrorCode          NVARCHAR(100) NULL,
        ErrorMessage       NVARCHAR(MAX) NULL,
        Payload            NVARCHAR(MAX) NULL,
        CreatedAt          DATETIME2(0) NOT NULL CONSTRAINT DF_tblPACSInterfaceLog_CreatedAt DEFAULT (SYSDATETIME()),
        CONSTRAINT FK_tblPACSInterfaceLog_Device FOREIGN KEY (PACSDeviceID) REFERENCES dbo.tblPACSDevice(PACSDeviceID),
        CONSTRAINT FK_tblPACSInterfaceLog_Study FOREIGN KEY (PACSStudyID) REFERENCES dbo.tblPACSStudy(PACSStudyID),
        CONSTRAINT CK_tblPACSInterfaceLog_Direction CHECK (Direction IN ('I','O'))
    );
    CREATE INDEX IX_tblPACSInterfaceLog_CreatedAt ON dbo.tblPACSInterfaceLog(CreatedAt DESC);
    CREATE INDEX IX_tblPACSInterfaceLog_Device_Success ON dbo.tblPACSInterfaceLog(PACSDeviceID, IsSuccess, CreatedAt DESC);
END;
GO

-- ================================================================================================
-- LIS: Laboratory analyzers, test mapping, specimens, orders and results
-- Existing tblCollectingOrder / Details and tblServicesLabDetails are reused.
-- ================================================================================================
IF OBJECT_ID('dbo.tblLISDevice', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblLISDevice
    (
        LISDeviceID        INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblLISDevice PRIMARY KEY,
        DeviceCode         NVARCHAR(50) NOT NULL,
        DeviceName         NVARCHAR(150) NOT NULL,
        Manufacturer       NVARCHAR(100) NULL,
        ModelName          NVARCHAR(100) NULL,
        SerialNumber       NVARCHAR(100) NULL,
        Protocol           NVARCHAR(30) NOT NULL,
        HostAddress        NVARCHAR(255) NULL,
        PortNumber         INT NULL,
        DepartmentID       INT NULL,
        IsEnabled          BIT NOT NULL CONSTRAINT DF_tblLISDevice_IsEnabled DEFAULT (1),
        LastConnectionAt   DATETIME2(0) NULL,
        Notes              NVARCHAR(500) NULL,
        CreatedAt          DATETIME2(0) NOT NULL CONSTRAINT DF_tblLISDevice_CreatedAt DEFAULT (SYSDATETIME()),
        CONSTRAINT UQ_tblLISDevice_DeviceCode UNIQUE (DeviceCode),
        CONSTRAINT CK_tblLISDevice_Protocol CHECK (Protocol IN ('HL7v2','ASTM','TCP','HTTP','API','FILE','OTHER')),
        CONSTRAINT CK_tblLISDevice_Port CHECK (PortNumber IS NULL OR PortNumber BETWEEN 1 AND 65535)
    );
    CREATE INDEX IX_tblLISDevice_Enabled ON dbo.tblLISDevice(IsEnabled);
END;
GO

IF OBJECT_ID('dbo.tblLISTestMapping', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblLISTestMapping
    (
        LISTestMappingID   BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblLISTestMapping PRIMARY KEY,
        LISDeviceID        INT NOT NULL,
        fkItmID            INT NOT NULL,
        SrLabDtID          INT NULL,
        DeviceTestCode     NVARCHAR(100) NOT NULL,
        DeviceTestName     NVARCHAR(200) NULL,
        SpecimenType       NVARCHAR(100) NULL,
        ResultDataType     NVARCHAR(30) NOT NULL CONSTRAINT DF_tblLISTestMapping_DataType DEFAULT ('TEXT'),
        IsEnabled          BIT NOT NULL CONSTRAINT DF_tblLISTestMapping_IsEnabled DEFAULT (1),
        CreatedAt          DATETIME2(0) NOT NULL CONSTRAINT DF_tblLISTestMapping_CreatedAt DEFAULT (SYSDATETIME()),
        CONSTRAINT FK_tblLISTestMapping_Device FOREIGN KEY (LISDeviceID) REFERENCES dbo.tblLISDevice(LISDeviceID),
        CONSTRAINT FK_tblLISTestMapping_Item FOREIGN KEY (fkItmID) REFERENCES dbo.tblItems(ItmID),
        CONSTRAINT FK_tblLISTestMapping_ServiceLab FOREIGN KEY (SrLabDtID) REFERENCES dbo.tblServicesLabDetails(SrLabDtID),
        CONSTRAINT UQ_tblLISTestMapping_Device_Code UNIQUE (LISDeviceID, DeviceTestCode),
        CONSTRAINT CK_tblLISTestMapping_DataType CHECK (ResultDataType IN ('TEXT','NUMBER','INTEGER','DATE','DATETIME','BOOLEAN'))
    );
    CREATE INDEX IX_tblLISTestMapping_Item ON dbo.tblLISTestMapping(fkItmID, IsEnabled);
    CREATE INDEX IX_tblLISTestMapping_ServiceLab ON dbo.tblLISTestMapping(SrLabDtID) WHERE SrLabDtID IS NOT NULL;
END;
GO

IF OBJECT_ID('dbo.tblLISWorkOrder', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblLISWorkOrder
    (
        LISWorkOrderID     BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblLISWorkOrder PRIMARY KEY,
        CltOrdDtID         INT NULL,
        fkCltOrdID         INT NULL,
        fkPatID             INT NOT NULL,
        fkDrID              INT NULL,
        LISOrderNo         NVARCHAR(64) NOT NULL,
        OrderedAt          DATETIME2(0) NOT NULL CONSTRAINT DF_tblLISWorkOrder_OrderedAt DEFAULT (SYSDATETIME()),
        PriorityCode       TINYINT NOT NULL CONSTRAINT DF_tblLISWorkOrder_Priority DEFAULT (0),
        OrderStatus        TINYINT NOT NULL CONSTRAINT DF_tblLISWorkOrder_Status DEFAULT (0),
        ClinicalNotes      NVARCHAR(1000) NULL,
        CreatedAt          DATETIME2(0) NOT NULL CONSTRAINT DF_tblLISWorkOrder_CreatedAt DEFAULT (SYSDATETIME()),
        CONSTRAINT FK_tblLISWorkOrder_CollectingDetail FOREIGN KEY (CltOrdDtID) REFERENCES dbo.tblCollectingOrderDetails(CltOrdDtID),
        CONSTRAINT FK_tblLISWorkOrder_CollectingOrder FOREIGN KEY (fkCltOrdID) REFERENCES dbo.tblCollectingOrder(CltOrdID),
        CONSTRAINT FK_tblLISWorkOrder_Patient FOREIGN KEY (fkPatID) REFERENCES dbo.tblPatients(PatID),
        CONSTRAINT FK_tblLISWorkOrder_Doctor FOREIGN KEY (fkDrID) REFERENCES dbo.tblDoctor(DrID),
        CONSTRAINT UQ_tblLISWorkOrder_OrderNo UNIQUE (LISOrderNo),
        CONSTRAINT CK_tblLISWorkOrder_Priority CHECK (PriorityCode BETWEEN 0 AND 4),
        CONSTRAINT CK_tblLISWorkOrder_Status CHECK (OrderStatus BETWEEN 0 AND 8),
        CONSTRAINT CK_tblLISWorkOrder_Source CHECK (CltOrdDtID IS NOT NULL OR fkCltOrdID IS NOT NULL)
    );
    CREATE INDEX IX_tblLISWorkOrder_Patient_Date ON dbo.tblLISWorkOrder(fkPatID, OrderedAt DESC);
    CREATE INDEX IX_tblLISWorkOrder_Status_Date ON dbo.tblLISWorkOrder(OrderStatus, OrderedAt);
    CREATE INDEX IX_tblLISWorkOrder_CollectingDetail ON dbo.tblLISWorkOrder(CltOrdDtID) WHERE CltOrdDtID IS NOT NULL;
END;
GO

IF OBJECT_ID('dbo.tblLISSpecimen', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblLISSpecimen
    (
        LISSpecimenID      BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblLISSpecimen PRIMARY KEY,
        LISWorkOrderID     BIGINT NOT NULL,
        SpecimenNo         NVARCHAR(64) NOT NULL,
        Barcode            NVARCHAR(100) NOT NULL,
        SpecimenType       NVARCHAR(100) NOT NULL,
        ContainerType      NVARCHAR(100) NULL,
        CollectedAt        DATETIME2(0) NULL,
        CollectedBy        INT NULL,
        ReceivedAt         DATETIME2(0) NULL,
        ReceivedBy         INT NULL,
        RejectedAt         DATETIME2(0) NULL,
        RejectionReason    NVARCHAR(500) NULL,
        SpecimenStatus     TINYINT NOT NULL CONSTRAINT DF_tblLISSpecimen_Status DEFAULT (0),
        CreatedAt          DATETIME2(0) NOT NULL CONSTRAINT DF_tblLISSpecimen_CreatedAt DEFAULT (SYSDATETIME()),
        CONSTRAINT FK_tblLISSpecimen_WorkOrder FOREIGN KEY (LISWorkOrderID) REFERENCES dbo.tblLISWorkOrder(LISWorkOrderID),
        CONSTRAINT UQ_tblLISSpecimen_SpecimenNo UNIQUE (SpecimenNo),
        CONSTRAINT UQ_tblLISSpecimen_Barcode UNIQUE (Barcode),
        CONSTRAINT CK_tblLISSpecimen_Status CHECK (SpecimenStatus BETWEEN 0 AND 7)
    );
    CREATE INDEX IX_tblLISSpecimen_WorkOrder ON dbo.tblLISSpecimen(LISWorkOrderID, SpecimenStatus);
END;
GO

IF OBJECT_ID('dbo.tblLISResult', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblLISResult
    (
        LISResultID        BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblLISResult PRIMARY KEY,
        LISWorkOrderID     BIGINT NOT NULL,
        LISSpecimenID      BIGINT NULL,
        LISTestMappingID   BIGINT NULL,
        fkItmID            INT NOT NULL,
        ResultCode         NVARCHAR(100) NULL,
        ResultName         NVARCHAR(200) NULL,
        ResultValue        NVARCHAR(1000) NULL,
        NumericValue       DECIMAL(19,6) NULL,
        UnitCode           NVARCHAR(50) NULL,
        ReferenceRange     NVARCHAR(250) NULL,
        AbnormalFlag       NVARCHAR(20) NULL,
        ResultStatus       TINYINT NOT NULL CONSTRAINT DF_tblLISResult_Status DEFAULT (0),
        AnalyzerResultID   NVARCHAR(128) NULL,
        ResultedAt         DATETIME2(0) NULL,
        VerifiedAt         DATETIME2(0) NULL,
        VerifiedBy         INT NULL,
        CreatedAt          DATETIME2(0) NOT NULL CONSTRAINT DF_tblLISResult_CreatedAt DEFAULT (SYSDATETIME()),
        CONSTRAINT FK_tblLISResult_WorkOrder FOREIGN KEY (LISWorkOrderID) REFERENCES dbo.tblLISWorkOrder(LISWorkOrderID),
        CONSTRAINT FK_tblLISResult_Specimen FOREIGN KEY (LISSpecimenID) REFERENCES dbo.tblLISSpecimen(LISSpecimenID),
        CONSTRAINT FK_tblLISResult_Mapping FOREIGN KEY (LISTestMappingID) REFERENCES dbo.tblLISTestMapping(LISTestMappingID),
        CONSTRAINT FK_tblLISResult_Item FOREIGN KEY (fkItmID) REFERENCES dbo.tblItems(ItmID),
        CONSTRAINT CK_tblLISResult_Status CHECK (ResultStatus BETWEEN 0 AND 6)
    );
    CREATE UNIQUE INDEX UX_tblLISResult_Order_Item_Code ON dbo.tblLISResult(LISWorkOrderID, fkItmID, ResultCode) WHERE ResultCode IS NOT NULL;
    CREATE INDEX IX_tblLISResult_WorkOrder_Status ON dbo.tblLISResult(LISWorkOrderID, ResultStatus);
    CREATE INDEX IX_tblLISResult_Specimen ON dbo.tblLISResult(LISSpecimenID) WHERE LISSpecimenID IS NOT NULL;
END;
GO

IF OBJECT_ID('dbo.tblLISResultHistory', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblLISResultHistory
    (
        LISResultHistoryID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblLISResultHistory PRIMARY KEY,
        LISResultID        BIGINT NOT NULL,
        OldResultValue     NVARCHAR(1000) NULL,
        NewResultValue     NVARCHAR(1000) NULL,
        OldNumericValue    DECIMAL(19,6) NULL,
        NewNumericValue    DECIMAL(19,6) NULL,
        ChangeReason       NVARCHAR(500) NULL,
        ChangedBy          INT NULL,
        ChangedAt          DATETIME2(0) NOT NULL CONSTRAINT DF_tblLISResultHistory_ChangedAt DEFAULT (SYSDATETIME()),
        CONSTRAINT FK_tblLISResultHistory_Result FOREIGN KEY (LISResultID) REFERENCES dbo.tblLISResult(LISResultID)
    );
    CREATE INDEX IX_tblLISResultHistory_Result_Date ON dbo.tblLISResultHistory(LISResultID, ChangedAt DESC);
END;
GO

IF OBJECT_ID('dbo.tblLISInterfaceLog', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblLISInterfaceLog
    (
        LISLogID            BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblLISInterfaceLog PRIMARY KEY,
        LISDeviceID         INT NULL,
        LISWorkOrderID      BIGINT NULL,
        MessageType         NVARCHAR(40) NOT NULL,
        Direction           CHAR(1) NOT NULL,
        MessageControlID    NVARCHAR(128) NULL,
        IsSuccess           BIT NOT NULL CONSTRAINT DF_tblLISInterfaceLog_IsSuccess DEFAULT (0),
        ErrorCode           NVARCHAR(100) NULL,
        ErrorMessage        NVARCHAR(MAX) NULL,
        Payload             NVARCHAR(MAX) NULL,
        CreatedAt           DATETIME2(0) NOT NULL CONSTRAINT DF_tblLISInterfaceLog_CreatedAt DEFAULT (SYSDATETIME()),
        CONSTRAINT FK_tblLISInterfaceLog_Device FOREIGN KEY (LISDeviceID) REFERENCES dbo.tblLISDevice(LISDeviceID),
        CONSTRAINT FK_tblLISInterfaceLog_WorkOrder FOREIGN KEY (LISWorkOrderID) REFERENCES dbo.tblLISWorkOrder(LISWorkOrderID),
        CONSTRAINT CK_tblLISInterfaceLog_Direction CHECK (Direction IN ('I','O'))
    );
    CREATE INDEX IX_tblLISInterfaceLog_CreatedAt ON dbo.tblLISInterfaceLog(CreatedAt DESC);
    CREATE INDEX IX_tblLISInterfaceLog_Device_Success ON dbo.tblLISInterfaceLog(LISDeviceID, IsSuccess, CreatedAt DESC);
END;
GO

-- NOTE: DICOM image binaries remain in PACS storage; SQL stores DICOM UIDs and StorageURI.
-- NOTE: Device-specific codes are maintained in tblLISTestMapping, not hard-coded in procedures.
-- NOTE: Actual HL7/ASTM/DICOM transport, vendor drivers, certificates and endpoints are configured per site/device.
-- ================================================================================================
-- END PACS / LIS EXTENSION
-- ================================================================================================



/* ================================================================================================
   AYSERDB - REGULATORY / GOVERNMENT INTEGRATION EXTENSION
   Covers Saudi Arabia and Egypt: pharmacy track & trace, healthcare/business licensing,
   worker medical fitness and health certificates, inspections and regulatory applications.
   Existing generic integration tables are reused:
   tblExternalPlatform, tblExternalPlatformConfig, tblExternalPlatformCredential,
   tblExternalPlatformEndpoint, tblExternalApiLog, tblExternalEntityMapping,
   tblExternalSyncJob, tblExternalWebhook.
   ================================================================================================ */
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO

/* 1. Regulatory license types per authority/platform */
IF OBJECT_ID('dbo.tblRegulatoryLicenseType','U') IS NULL
BEGIN
    CREATE TABLE dbo.tblRegulatoryLicenseType
    (
        RltID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblRegulatoryLicenseType PRIMARY KEY,
        fkEplID INT NOT NULL,
        RltCode NVARCHAR(60) NOT NULL,
        RltNameAr NVARCHAR(200) NOT NULL,
        RltNameEn NVARCHAR(200) NULL,
        RltCountryCode CHAR(2) NOT NULL,
        RltSubjectType VARCHAR(30) NOT NULL,
        RltRenewalRequired BIT NOT NULL CONSTRAINT DF_tblRegulatoryLicenseType_Renewal DEFAULT(1),
        RltValidityMonths SMALLINT NULL,
        RltIsActive BIT NOT NULL CONSTRAINT DF_tblRegulatoryLicenseType_Active DEFAULT(1),
        RltDis BIT NOT NULL CONSTRAINT DF_tblRegulatoryLicenseType_Dis DEFAULT(0),
        RltUsrIns INT NULL,
        RltTimIns DATETIME2(0) NOT NULL CONSTRAINT DF_tblRegulatoryLicenseType_TimIns DEFAULT(SYSDATETIME()),
        RltUsrUpd INT NULL,
        RltTimUpd DATETIME2(0) NULL,
        CONSTRAINT FK_tblRegulatoryLicenseType_Platform FOREIGN KEY(fkEplID) REFERENCES dbo.tblExternalPlatform(EplID),
        CONSTRAINT UQ_tblRegulatoryLicenseType_Code UNIQUE(fkEplID,RltCode),
        CONSTRAINT CK_tblRegulatoryLicenseType_Subject CHECK(RltSubjectType IN('COMPANY','FACILITY','BRANCH','EMPLOYEE','PROFESSIONAL','PRODUCT','VEHICLE','OTHER')),
        CONSTRAINT CK_tblRegulatoryLicenseType_Validity CHECK(RltValidityMonths IS NULL OR RltValidityMonths>0)
    );
    CREATE INDEX IX_tblRegulatoryLicenseType_Country ON dbo.tblRegulatoryLicenseType(RltCountryCode,RltSubjectType,RltIsActive);
END;
GO

/* 2. Actual government / regulatory licenses. tblLicense in the source is the AYSER product license, not this table. */
IF OBJECT_ID('dbo.tblRegulatoryLicense','U') IS NULL
BEGIN
    CREATE TABLE dbo.tblRegulatoryLicense
    (
        RlcID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblRegulatoryLicense PRIMARY KEY,
        fkRltID INT NOT NULL,
        fkEpcID BIGINT NULL,
        fkComID INT NOT NULL,
        fkStrID INT NULL,
        RlcSubjectType VARCHAR(30) NOT NULL,
        RlcSubjectID BIGINT NULL,
        RlcLicenseNo NVARCHAR(150) NULL,
        RlcExternalReference NVARCHAR(200) NULL,
        RlcIssueDate DATE NULL,
        RlcStartDate DATE NULL,
        RlcExpiryDate DATE NULL,
        RlcStatus VARCHAR(25) NOT NULL CONSTRAINT DF_tblRegulatoryLicense_Status DEFAULT('PENDING'),
        RlcLastVerifiedAt DATETIME2(0) NULL,
        RlcVerificationStatus VARCHAR(20) NULL,
        RlcDocumentURL NVARCHAR(1000) NULL,
        RlcNotes NVARCHAR(1000) NULL,
        RlcDis BIT NOT NULL CONSTRAINT DF_tblRegulatoryLicense_Dis DEFAULT(0),
        RlcUsrIns INT NULL,
        RlcTimIns DATETIME2(0) NOT NULL CONSTRAINT DF_tblRegulatoryLicense_TimIns DEFAULT(SYSDATETIME()),
        RlcUsrUpd INT NULL,
        RlcTimUpd DATETIME2(0) NULL,
        CONSTRAINT FK_tblRegulatoryLicense_Type FOREIGN KEY(fkRltID) REFERENCES dbo.tblRegulatoryLicenseType(RltID),
        CONSTRAINT FK_tblRegulatoryLicense_Config FOREIGN KEY(fkEpcID) REFERENCES dbo.tblExternalPlatformConfig(EpcID),
        CONSTRAINT FK_tblRegulatoryLicense_Company FOREIGN KEY(fkComID) REFERENCES dbo.tblCompany(ComID),
        CONSTRAINT FK_tblRegulatoryLicense_Store FOREIGN KEY(fkStrID) REFERENCES dbo.tblStores(StrID),
        CONSTRAINT CK_tblRegulatoryLicense_Subject CHECK(RlcSubjectType IN('COMPANY','FACILITY','BRANCH','EMPLOYEE','PROFESSIONAL','PRODUCT','VEHICLE','OTHER')),
        CONSTRAINT CK_tblRegulatoryLicense_Status CHECK(RlcStatus IN('DRAFT','PENDING','UNDER_REVIEW','ACTIVE','REJECTED','SUSPENDED','EXPIRED','CANCELLED')),
        CONSTRAINT CK_tblRegulatoryLicense_Verification CHECK(RlcVerificationStatus IS NULL OR RlcVerificationStatus IN('VERIFIED','NOT_VERIFIED','FAILED')),
        CONSTRAINT CK_tblRegulatoryLicense_Dates CHECK(RlcExpiryDate IS NULL OR RlcStartDate IS NULL OR RlcExpiryDate>=RlcStartDate)
    );
    CREATE INDEX IX_tblRegulatoryLicense_Company ON dbo.tblRegulatoryLicense(fkComID,fkStrID,RlcStatus);
    CREATE INDEX IX_tblRegulatoryLicense_Expiry ON dbo.tblRegulatoryLicense(RlcExpiryDate,RlcStatus);
    CREATE INDEX IX_tblRegulatoryLicense_Subject ON dbo.tblRegulatoryLicense(RlcSubjectType,RlcSubjectID);
END;
GO

/* 3. Government applications: issue, renew, amend, transfer, cancel and other workflows */
IF OBJECT_ID('dbo.tblRegulatoryApplication','U') IS NULL
BEGIN
    CREATE TABLE dbo.tblRegulatoryApplication
    (
        RgaID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblRegulatoryApplication PRIMARY KEY,
        fkRltID INT NOT NULL,
        fkEpcID BIGINT NULL,
        fkComID INT NOT NULL,
        fkStrID INT NULL,
        fkEmpID INT NULL,
        fkRlcID BIGINT NULL,
        RgaApplicationNo NVARCHAR(150) NULL,
        RgaExternalReference NVARCHAR(200) NULL,
        RgaAction VARCHAR(20) NOT NULL,
        RgaSubmittedAt DATETIME2(0) NULL,
        RgaDecisionAt DATETIME2(0) NULL,
        RgaStatus VARCHAR(25) NOT NULL CONSTRAINT DF_tblRegulatoryApplication_Status DEFAULT('DRAFT'),
        RgaRejectionReason NVARCHAR(1000) NULL,
        RgaFees DECIMAL(18,2) NULL,
        RgaCurrencyCode CHAR(3) NULL,
        RgaLastSyncAt DATETIME2(0) NULL,
        RgaNotes NVARCHAR(1000) NULL,
        RgaDis BIT NOT NULL CONSTRAINT DF_tblRegulatoryApplication_Dis DEFAULT(0),
        RgaUsrIns INT NULL,
        RgaTimIns DATETIME2(0) NOT NULL CONSTRAINT DF_tblRegulatoryApplication_TimIns DEFAULT(SYSDATETIME()),
        RgaUsrUpd INT NULL,
        RgaTimUpd DATETIME2(0) NULL,
        CONSTRAINT FK_tblRegulatoryApplication_Type FOREIGN KEY(fkRltID) REFERENCES dbo.tblRegulatoryLicenseType(RltID),
        CONSTRAINT FK_tblRegulatoryApplication_Config FOREIGN KEY(fkEpcID) REFERENCES dbo.tblExternalPlatformConfig(EpcID),
        CONSTRAINT FK_tblRegulatoryApplication_Company FOREIGN KEY(fkComID) REFERENCES dbo.tblCompany(ComID),
        CONSTRAINT FK_tblRegulatoryApplication_Store FOREIGN KEY(fkStrID) REFERENCES dbo.tblStores(StrID),
        CONSTRAINT FK_tblRegulatoryApplication_Employee FOREIGN KEY(fkEmpID) REFERENCES dbo.tblEmployee(empID),
        CONSTRAINT FK_tblRegulatoryApplication_License FOREIGN KEY(fkRlcID) REFERENCES dbo.tblRegulatoryLicense(RlcID),
        CONSTRAINT CK_tblRegulatoryApplication_Action CHECK(RgaAction IN('ISSUE','RENEW','AMEND','TRANSFER','CANCEL','REPLACE','OTHER')),
        CONSTRAINT CK_tblRegulatoryApplication_Status CHECK(RgaStatus IN('DRAFT','READY','SUBMITTED','UNDER_REVIEW','NEED_INFO','APPROVED','REJECTED','CANCELLED','FAILED')),
        CONSTRAINT CK_tblRegulatoryApplication_Fees CHECK(RgaFees IS NULL OR RgaFees>=0)
    );
    CREATE INDEX IX_tblRegulatoryApplication_CompanyStatus ON dbo.tblRegulatoryApplication(fkComID,fkStrID,RgaStatus);
    CREATE INDEX IX_tblRegulatoryApplication_ExternalRef ON dbo.tblRegulatoryApplication(RgaExternalReference);
    CREATE INDEX IX_tblRegulatoryApplication_SubmittedAt ON dbo.tblRegulatoryApplication(RgaSubmittedAt);
END;
GO

/* 4. Documents required by license/application authorities */
IF OBJECT_ID('dbo.tblRegulatoryApplicationDocument','U') IS NULL
BEGIN
    CREATE TABLE dbo.tblRegulatoryApplicationDocument
    (
        RadID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblRegulatoryApplicationDocument PRIMARY KEY,
        fkRgaID BIGINT NOT NULL,
        RadDocumentType NVARCHAR(80) NOT NULL,
        RadDocumentNo NVARCHAR(150) NULL,
        RadIssueDate DATE NULL,
        RadExpiryDate DATE NULL,
        RadFileName NVARCHAR(260) NULL,
        RadFilePath NVARCHAR(1000) NULL,
        RadMimeType NVARCHAR(100) NULL,
        RadExternalDocumentID NVARCHAR(200) NULL,
        RadReviewStatus VARCHAR(20) NOT NULL CONSTRAINT DF_tblRegulatoryApplicationDocument_Status DEFAULT('PENDING'),
        RadReviewNotes NVARCHAR(1000) NULL,
        RadDis BIT NOT NULL CONSTRAINT DF_tblRegulatoryApplicationDocument_Dis DEFAULT(0),
        RadUsrIns INT NULL,
        RadTimIns DATETIME2(0) NOT NULL CONSTRAINT DF_tblRegulatoryApplicationDocument_TimIns DEFAULT(SYSDATETIME()),
        CONSTRAINT FK_tblRegulatoryApplicationDocument_Application FOREIGN KEY(fkRgaID) REFERENCES dbo.tblRegulatoryApplication(RgaID),
        CONSTRAINT CK_tblRegulatoryApplicationDocument_Status CHECK(RadReviewStatus IN('PENDING','ACCEPTED','REJECTED','EXPIRED')),
        CONSTRAINT CK_tblRegulatoryApplicationDocument_Dates CHECK(RadExpiryDate IS NULL OR RadIssueDate IS NULL OR RadExpiryDate>=RadIssueDate)
    );
    CREATE INDEX IX_tblRegulatoryApplicationDocument_Application ON dbo.tblRegulatoryApplicationDocument(fkRgaID,RadReviewStatus);
END;
GO

/* 5. Regulatory inspections and audit visits */
IF OBJECT_ID('dbo.tblRegulatoryInspection','U') IS NULL
BEGIN
    CREATE TABLE dbo.tblRegulatoryInspection
    (
        RgiID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblRegulatoryInspection PRIMARY KEY,
        fkEpcID BIGINT NULL,
        fkComID INT NOT NULL,
        fkStrID INT NULL,
        fkRlcID BIGINT NULL,
        fkRgaID BIGINT NULL,
        RgiInspectionNo NVARCHAR(150) NULL,
        RgiType NVARCHAR(60) NOT NULL,
        RgiScheduledAt DATETIME2(0) NULL,
        RgiConductedAt DATETIME2(0) NULL,
        RgiResult VARCHAR(25) NULL,
        RgiScore DECIMAL(6,2) NULL,
        RgiNextInspectionDate DATE NULL,
        RgiExternalReference NVARCHAR(200) NULL,
        RgiNotes NVARCHAR(1000) NULL,
        RgiDis BIT NOT NULL CONSTRAINT DF_tblRegulatoryInspection_Dis DEFAULT(0),
        RgiUsrIns INT NULL,
        RgiTimIns DATETIME2(0) NOT NULL CONSTRAINT DF_tblRegulatoryInspection_TimIns DEFAULT(SYSDATETIME()),
        CONSTRAINT FK_tblRegulatoryInspection_Config FOREIGN KEY(fkEpcID) REFERENCES dbo.tblExternalPlatformConfig(EpcID),
        CONSTRAINT FK_tblRegulatoryInspection_Company FOREIGN KEY(fkComID) REFERENCES dbo.tblCompany(ComID),
        CONSTRAINT FK_tblRegulatoryInspection_Store FOREIGN KEY(fkStrID) REFERENCES dbo.tblStores(StrID),
        CONSTRAINT FK_tblRegulatoryInspection_License FOREIGN KEY(fkRlcID) REFERENCES dbo.tblRegulatoryLicense(RlcID),
        CONSTRAINT FK_tblRegulatoryInspection_Application FOREIGN KEY(fkRgaID) REFERENCES dbo.tblRegulatoryApplication(RgaID),
        CONSTRAINT CK_tblRegulatoryInspection_Result CHECK(RgiResult IS NULL OR RgiResult IN('PASS','FAIL','CONDITIONAL','PENDING')),
        CONSTRAINT CK_tblRegulatoryInspection_Score CHECK(RgiScore IS NULL OR RgiScore BETWEEN 0 AND 100)
    );
    CREATE INDEX IX_tblRegulatoryInspection_StoreDate ON dbo.tblRegulatoryInspection(fkStrID,RgiConductedAt DESC);
    CREATE INDEX IX_tblRegulatoryInspection_CompanyResult ON dbo.tblRegulatoryInspection(fkComID,RgiResult);
END;
GO

IF OBJECT_ID('dbo.tblRegulatoryInspectionFinding','U') IS NULL
BEGIN
    CREATE TABLE dbo.tblRegulatoryInspectionFinding
    (
        RgfID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblRegulatoryInspectionFinding PRIMARY KEY,
        fkRgiID BIGINT NOT NULL,
        RgfFindingCode NVARCHAR(80) NULL,
        RgfFindingText NVARCHAR(1000) NOT NULL,
        RgfSeverity VARCHAR(15) NOT NULL CONSTRAINT DF_tblRegulatoryInspectionFinding_Severity DEFAULT('MEDIUM'),
        RgfCorrectiveAction NVARCHAR(1000) NULL,
        RgfDueDate DATE NULL,
        RgfClosedAt DATETIME2(0) NULL,
        RgfStatus VARCHAR(20) NOT NULL CONSTRAINT DF_tblRegulatoryInspectionFinding_Status DEFAULT('OPEN'),
        RgfDis BIT NOT NULL CONSTRAINT DF_tblRegulatoryInspectionFinding_Dis DEFAULT(0),
        CONSTRAINT FK_tblRegulatoryInspectionFinding_Inspection FOREIGN KEY(fkRgiID) REFERENCES dbo.tblRegulatoryInspection(RgiID),
        CONSTRAINT CK_tblRegulatoryInspectionFinding_Severity CHECK(RgfSeverity IN('LOW','MEDIUM','HIGH','CRITICAL')),
        CONSTRAINT CK_tblRegulatoryInspectionFinding_Status CHECK(RgfStatus IN('OPEN','IN_PROGRESS','CLOSED','OVERDUE','WAIVED'))
    );
    CREATE INDEX IX_tblRegulatoryInspectionFinding_Inspection ON dbo.tblRegulatoryInspectionFinding(fkRgiID,RgfStatus);
    CREATE INDEX IX_tblRegulatoryInspectionFinding_DueDate ON dbo.tblRegulatoryInspectionFinding(RgfDueDate,RgfStatus);
END;
GO

/* 6. Employee medical fitness / residency / occupational exams / municipal health certificate workflow */
IF OBJECT_ID('dbo.tblWorkerMedicalExamination','U') IS NULL
BEGIN
    CREATE TABLE dbo.tblWorkerMedicalExamination
    (
        WmeID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblWorkerMedicalExamination PRIMARY KEY,
        fkEmpID INT NOT NULL,
        fkComID INT NOT NULL,
        fkStrID INT NULL,
        fkEpcID BIGINT NULL,
        WmeExamType VARCHAR(35) NOT NULL,
        WmeRequestNo NVARCHAR(150) NULL,
        WmeExternalReference NVARCHAR(200) NULL,
        WmeRequestedAt DATETIME2(0) NULL,
        WmeAppointmentAt DATETIME2(0) NULL,
        WmeExaminedAt DATETIME2(0) NULL,
        WmeResult VARCHAR(20) NOT NULL CONSTRAINT DF_tblWorkerMedicalExamination_Result DEFAULT('PENDING'),
        WmeCertificateNo NVARCHAR(150) NULL,
        WmeCertificateIssueDate DATE NULL,
        WmeCertificateExpiryDate DATE NULL,
        WmeReportReference NVARCHAR(500) NULL,
        WmeLastSyncAt DATETIME2(0) NULL,
        WmeNotes NVARCHAR(1000) NULL,
        WmeDis BIT NOT NULL CONSTRAINT DF_tblWorkerMedicalExamination_Dis DEFAULT(0),
        WmeUsrIns INT NULL,
        WmeTimIns DATETIME2(0) NOT NULL CONSTRAINT DF_tblWorkerMedicalExamination_TimIns DEFAULT(SYSDATETIME()),
        WmeUsrUpd INT NULL,
        WmeTimUpd DATETIME2(0) NULL,
        CONSTRAINT FK_tblWorkerMedicalExamination_Employee FOREIGN KEY(fkEmpID) REFERENCES dbo.tblEmployee(empID),
        CONSTRAINT FK_tblWorkerMedicalExamination_Company FOREIGN KEY(fkComID) REFERENCES dbo.tblCompany(ComID),
        CONSTRAINT FK_tblWorkerMedicalExamination_Store FOREIGN KEY(fkStrID) REFERENCES dbo.tblStores(StrID),
        CONSTRAINT FK_tblWorkerMedicalExamination_Config FOREIGN KEY(fkEpcID) REFERENCES dbo.tblExternalPlatformConfig(EpcID),
        CONSTRAINT CK_tblWorkerMedicalExamination_Type CHECK(WmeExamType IN('OCCUPATIONAL','RESIDENCY','WORK_PERMIT','MUNICIPAL_HEALTH','FOOD_HANDLER','DRIVER','PRE_EMPLOYMENT','PERIODIC','OTHER')),
        CONSTRAINT CK_tblWorkerMedicalExamination_Result CHECK(WmeResult IN('PENDING','FIT','UNFIT','CONDITIONAL','REJECTED','CANCELLED')),
        CONSTRAINT CK_tblWorkerMedicalExamination_Dates CHECK(WmeCertificateExpiryDate IS NULL OR WmeCertificateIssueDate IS NULL OR WmeCertificateExpiryDate>=WmeCertificateIssueDate)
    );
    CREATE INDEX IX_tblWorkerMedicalExamination_Employee ON dbo.tblWorkerMedicalExamination(fkEmpID,WmeExamType,WmeExaminedAt DESC);
    CREATE INDEX IX_tblWorkerMedicalExamination_Expiry ON dbo.tblWorkerMedicalExamination(WmeCertificateExpiryDate,WmeResult);
    CREATE INDEX IX_tblWorkerMedicalExamination_Company ON dbo.tblWorkerMedicalExamination(fkComID,fkStrID,WmeResult);
END;
GO

/* 7. SFDA RSD / Egypt EPTTS pharmaceutical traceability events (EPCIS-oriented event ledger) */
IF OBJECT_ID('dbo.tblPharmacyTraceEvent','U') IS NULL
BEGIN
    CREATE TABLE dbo.tblPharmacyTraceEvent
    (
        PteID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblPharmacyTraceEvent PRIMARY KEY,
        fkEpcID BIGINT NOT NULL,
        fkStrID INT NOT NULL,
        PteEventUUID UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_tblPharmacyTraceEvent_UUID DEFAULT(NEWID()),
        PtePlatformEventID NVARCHAR(200) NULL,
        PteEventType VARCHAR(30) NOT NULL,
        PteBusinessStep NVARCHAR(120) NULL,
        PteDisposition NVARCHAR(120) NULL,
        PteEventTime DATETIME2(3) NOT NULL,
        PteReadPointGLN NVARCHAR(20) NULL,
        PteBusinessLocationGLN NVARCHAR(20) NULL,
        PteSourceGLN NVARCHAR(20) NULL,
        PteDestinationGLN NVARCHAR(20) NULL,
        PteDocumentRef NVARCHAR(150) NULL,
        PteStatus VARCHAR(20) NOT NULL CONSTRAINT DF_tblPharmacyTraceEvent_Status DEFAULT('PENDING'),
        PteSubmittedAt DATETIME2(0) NULL,
        PteAcknowledgedAt DATETIME2(0) NULL,
        PteResponseCode NVARCHAR(100) NULL,
        PteResponseMessage NVARCHAR(1000) NULL,
        PtePayload NVARCHAR(MAX) NULL,
        PteDis BIT NOT NULL CONSTRAINT DF_tblPharmacyTraceEvent_Dis DEFAULT(0),
        PteUsrIns INT NULL,
        PteTimIns DATETIME2(0) NOT NULL CONSTRAINT DF_tblPharmacyTraceEvent_TimIns DEFAULT(SYSDATETIME()),
        CONSTRAINT FK_tblPharmacyTraceEvent_Config FOREIGN KEY(fkEpcID) REFERENCES dbo.tblExternalPlatformConfig(EpcID),
        CONSTRAINT FK_tblPharmacyTraceEvent_Store FOREIGN KEY(fkStrID) REFERENCES dbo.tblStores(StrID),
        CONSTRAINT UQ_tblPharmacyTraceEvent_UUID UNIQUE(PteEventUUID),
        CONSTRAINT CK_tblPharmacyTraceEvent_Type CHECK(PteEventType IN('COMMISSION','DECOMMISSION','PACK','UNPACK','AGGREGATE','DISAGGREGATE','SHIP','RECEIVE','SALE','DISPENSE','RETURN','DESTROY','RECALL','TRANSFER','OTHER')),
        CONSTRAINT CK_tblPharmacyTraceEvent_Status CHECK(PteStatus IN('PENDING','QUEUED','SUBMITTED','ACCEPTED','REJECTED','FAILED','CANCELLED'))
    );
    CREATE INDEX IX_tblPharmacyTraceEvent_StoreTime ON dbo.tblPharmacyTraceEvent(fkStrID,PteEventTime DESC);
    CREATE INDEX IX_tblPharmacyTraceEvent_Status ON dbo.tblPharmacyTraceEvent(PteStatus,PteEventTime);
    CREATE INDEX IX_tblPharmacyTraceEvent_PlatformRef ON dbo.tblPharmacyTraceEvent(fkEpcID,PtePlatformEventID);
END;
GO

IF OBJECT_ID('dbo.tblPharmacyTraceEventItem','U') IS NULL
BEGIN
    CREATE TABLE dbo.tblPharmacyTraceEventItem
    (
        PtiID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblPharmacyTraceEventItem PRIMARY KEY,
        fkPteID BIGINT NOT NULL,
        fkItmID INT NULL,
        PtiGTIN NVARCHAR(14) NOT NULL,
        PtiSerialNo NVARCHAR(100) NULL,
        PtiBatchNo NVARCHAR(100) NULL,
        PtiExpiryDate DATE NULL,
        PtiQuantity DECIMAL(18,4) NOT NULL CONSTRAINT DF_tblPharmacyTraceEventItem_Qty DEFAULT(1),
        PtiUnitCode NVARCHAR(20) NULL,
        PtiParentSSCC NVARCHAR(30) NULL,
        PtiChildSSCC NVARCHAR(30) NULL,
        PtiDis BIT NOT NULL CONSTRAINT DF_tblPharmacyTraceEventItem_Dis DEFAULT(0),
        CONSTRAINT FK_tblPharmacyTraceEventItem_Event FOREIGN KEY(fkPteID) REFERENCES dbo.tblPharmacyTraceEvent(PteID),
        CONSTRAINT FK_tblPharmacyTraceEventItem_Item FOREIGN KEY(fkItmID) REFERENCES dbo.tblItems(ItmID),
        CONSTRAINT CK_tblPharmacyTraceEventItem_Qty CHECK(PtiQuantity>0)
    );
    CREATE INDEX IX_tblPharmacyTraceEventItem_Event ON dbo.tblPharmacyTraceEventItem(fkPteID);
    CREATE INDEX IX_tblPharmacyTraceEventItem_GTINSerial ON dbo.tblPharmacyTraceEventItem(PtiGTIN,PtiSerialNo);
    CREATE INDEX IX_tblPharmacyTraceEventItem_Batch ON dbo.tblPharmacyTraceEventItem(PtiGTIN,PtiBatchNo,PtiExpiryDate);
END;
GO

/* 8. Seed authority/platform catalog. Presence in catalog does not assert that public API access is granted. */
;WITH PlatformSeed AS
(
    SELECT * FROM (VALUES
      ('SA-RSD','نظام رصد للأدوية','SFDA RSD','SA','SFDA','REGULATORY'),
      ('SA-BALADY','منصة بلدي','Balady','SA','Ministry of Municipalities and Housing','MUNICIPAL'),
      ('SA-SEHA','منصة صحة','Seha','SA','Ministry of Health','HEALTH'),
      ('SA-SEHHATY','تطبيق صحتي','Sehhaty','SA','Ministry of Health','HEALTH'),
      ('SA-MOH','وزارة الصحة والخدمات الصحية','Saudi Ministry of Health','SA','Ministry of Health','HEALTH'),
      ('SA-SCFHS','الهيئة السعودية للتخصصات الصحية','SCFHS','SA','Saudi Commission for Health Specialties','HEALTH'),
      ('SA-NPHIES','منصة نفيس','NPHIES','SA','Council of Health Insurance','HEALTH'),
      ('SA-SFDA','الهيئة العامة للغذاء والدواء','SFDA','SA','Saudi Food and Drug Authority','REGULATORY'),
      ('SA-GOSI','التأمينات الاجتماعية','GOSI','SA','General Organization for Social Insurance','SOCIAL_INSURANCE'),
      ('SA-QIWA','منصة قوى','Qiwa','SA','Ministry of Human Resources and Social Development','HR'),
      ('SA-MUDAD','منصة مدد','Mudad','SA','Ministry of Human Resources and Social Development','HR'),
      ('SA-MUQEEM','مقيم','Muqeem','SA','Elm / Government Residency Services','IDENTITY'),
      ('SA-EFAA','منصة إيفاء','Efaa','SA','National Violations Platform','REGULATORY'),
      ('EG-EPTTS','المنظومة المصرية للتتبع الدوائي','Egyptian Pharmaceutical Track and Trace','EG','Egyptian Drug Authority','REGULATORY'),
      ('EG-EDA','هيئة الدواء المصرية','Egyptian Drug Authority','EG','Egyptian Drug Authority','REGULATORY'),
      ('EG-ETA-EINV','الفاتورة الإلكترونية المصرية','Egyptian eInvoicing','EG','Egyptian Tax Authority','TAX'),
      ('EG-ETA-EREC','الإيصال الإلكتروني المصري','Egyptian eReceipt','EG','Egyptian Tax Authority','TAX'),
      ('EG-GAHAR','جهار','GAHAR','EG','General Authority for Healthcare Accreditation and Regulation','HEALTH'),
      ('EG-MOHP','وزارة الصحة والسكان المصرية','Egyptian Ministry of Health and Population','EG','Ministry of Health and Population','HEALTH')
    ) v(EplCode,EplNameAr,EplNameEn,EplCountryCode,EplAuthority,EplCategory)
)
INSERT INTO dbo.tblExternalPlatform(EplCode,EplNameAr,EplNameEn,EplCountryCode,EplAuthority,EplCategory,EplDescription,EplIsActive)
SELECT s.EplCode,s.EplNameAr,s.EplNameEn,s.EplCountryCode,s.EplAuthority,s.EplCategory,
       N'Catalog entry only. Configure approved credentials, endpoint specifications and legal authorization before enabling integration.',1
FROM PlatformSeed s
WHERE NOT EXISTS(SELECT 1 FROM dbo.tblExternalPlatform p WHERE p.EplCode=s.EplCode);
GO

/* 9. Seed common license types, keyed by platform code; editable and extensible by each deployment. */
;WITH LicenseSeed AS
(
    SELECT * FROM (VALUES
      ('SA-BALADY','MUN-HEALTH-CERT','شهادة صحية للعاملين','Worker Health Certificate','EMPLOYEE','SA'),
      ('SA-BALADY','MUN-BUSINESS-LICENSE','رخصة نشاط / منشأة بلدية','Municipal Business License','FACILITY','SA'),
      ('SA-SEHA','HEALTH-FACILITY-LICENSE','ترخيص منشأة صحية','Healthcare Facility License','FACILITY','SA'),
      ('SA-SCFHS','PROFESSIONAL-REGISTRATION','تصنيف وتسجيل مهني صحي','Healthcare Professional Registration','PROFESSIONAL','SA'),
      ('SA-SFDA','PHARMACY-FACILITY-LICENSE','ترخيص منشأة صيدلية','Pharmaceutical Establishment License','FACILITY','SA'),
      ('EG-EDA','EG-PHARMACY-LICENSE','ترخيص صيدلية / منشأة صيدلية','Pharmacy Establishment License','FACILITY','EG'),
      ('EG-GAHAR','EG-HEALTH-ACCREDITATION','اعتماد منشأة صحية','Healthcare Facility Accreditation','FACILITY','EG')
    ) v(PlatformCode,LicenseCode,NameAr,NameEn,SubjectType,CountryCode)
)
INSERT INTO dbo.tblRegulatoryLicenseType(fkEplID,RltCode,RltNameAr,RltNameEn,RltCountryCode,RltSubjectType)
SELECT p.EplID,s.LicenseCode,s.NameAr,s.NameEn,s.CountryCode,s.SubjectType
FROM LicenseSeed s
JOIN dbo.tblExternalPlatform p ON p.EplCode=s.PlatformCode
WHERE NOT EXISTS(SELECT 1 FROM dbo.tblRegulatoryLicenseType t WHERE t.fkEplID=p.EplID AND t.RltCode=s.LicenseCode);
GO

-- ================================================================================================
-- 📦 AYSERDB | SUPPLEMENTAL MODULES
-- Author: <Eng.Moamen Khedr>
-- Purpose: Additional module tables absent from the original 571-table schema.
-- Compatibility: SQL Server 2022
-- NOTE: Original schema above is preserved; supplemental objects are appended below.
-- ================================================================================================
USE [AyserDB];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO

IF OBJECT_ID(N'dbo.tblCompanyActivity', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblCompanyActivity
    (
        tblCompanyActivityID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblCompanyActivity PRIMARY KEY,
        CompanyID INT NULL,
        ActivityID INT NULL,
        IsPrimary BIT NOT NULL DEFAULT(0),
        IsActive BIT NOT NULL DEFAULT(1),
        EffectiveFrom DATE NULL,
        EffectiveTo DATE NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblActivityModule', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblActivityModule
    (
        tblActivityModuleID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblActivityModule PRIMARY KEY,
        ActivityID INT NULL,
        ModuleID INT NULL,
        IsRequired BIT NOT NULL DEFAULT(1),
        IsEnabled BIT NOT NULL DEFAULT(1)
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblActivityForm', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblActivityForm
    (
        tblActivityFormID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblActivityForm PRIMARY KEY,
        ActivityID INT NULL,
        ModuleID INT NULL,
        FormCode NVARCHAR(80) NOT NULL,
        FormNameAR NVARCHAR(200) NULL,
        FormNameEN NVARCHAR(200) NULL,
        FormPath NVARCHAR(500) NULL,
        IsEnabled BIT NOT NULL DEFAULT(1)
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblActivityWorkflow', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblActivityWorkflow
    (
        tblActivityWorkflowID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblActivityWorkflow PRIMARY KEY,
        ActivityID INT NULL,
        ModuleID INT NULL,
        WorkflowCode NVARCHAR(80) NOT NULL,
        WorkflowName NVARCHAR(200) NULL,
        DefinitionJSON NVARCHAR(MAX) NULL,
        IsEnabled BIT NOT NULL DEFAULT(1)
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblWorkflowInstance', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblWorkflowInstance
    (
        tblWorkflowInstanceID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblWorkflowInstance PRIMARY KEY,
        WorkflowCode NVARCHAR(80) NOT NULL,
        EntityName NVARCHAR(128) NOT NULL,
        EntityID BIGINT NOT NULL,
        CurrentStep INT NOT NULL DEFAULT(1),
        State NVARCHAR(30) NOT NULL DEFAULT(N'Pending'),
        StartedBy INT NULL,
        StartedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
        CompletedAt DATETIME2 NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblWorkflowTask', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblWorkflowTask
    (
        tblWorkflowTaskID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblWorkflowTask PRIMARY KEY,
        WorkflowInstanceID BIGINT NOT NULL,
        StepNo INT NOT NULL,
        TaskName NVARCHAR(200) NULL,
        AssignedUserID INT NULL,
        AssignedRoleID INT NULL,
        TaskStatus NVARCHAR(30) NOT NULL DEFAULT(N'Pending'),
        DueAt DATETIME2 NULL,
        CompletedAt DATETIME2 NULL,
        Decision NVARCHAR(30) NULL,
        Comments NVARCHAR(1000) NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblBudgetHeader', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblBudgetHeader
    (
        tblBudgetHeaderID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblBudgetHeader PRIMARY KEY,
        BudgetCode NVARCHAR(50) NOT NULL,
        BudgetName NVARCHAR(200) NULL,
        FiscalYear INT NOT NULL,
        CompanyID INT NULL,
        BranchID INT NULL,
        BudgetStatus NVARCHAR(30) NOT NULL DEFAULT(N'Draft'),
        ApprovedBy INT NULL,
        ApprovedAt DATETIME2 NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblBudgetLine', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblBudgetLine
    (
        tblBudgetLineID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblBudgetLine PRIMARY KEY,
        BudgetID BIGINT NOT NULL,
        AccountID INT NULL,
        CostCenterID INT NULL,
        BudgetAmount DECIMAL(19,4) NOT NULL DEFAULT(0),
        CommittedAmount DECIMAL(19,4) NOT NULL DEFAULT(0),
        ActualAmount DECIMAL(19,4) NOT NULL DEFAULT(0),
        PeriodFrom DATE NULL,
        PeriodTo DATE NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblBudgetControl', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblBudgetControl
    (
        tblBudgetControlID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblBudgetControl PRIMARY KEY,
        BudgetID BIGINT NULL,
        ControlCode NVARCHAR(50) NOT NULL,
        ControlName NVARCHAR(200) NULL,
        ControlType NVARCHAR(30) NOT NULL DEFAULT(N'Warning'),
        TolerancePercent DECIMAL(9,4) NULL,
        IsActive BIT NOT NULL DEFAULT(1)
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblFinancialPeriodClose', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblFinancialPeriodClose
    (
        tblFinancialPeriodCloseID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblFinancialPeriodClose PRIMARY KEY,
        CompanyID INT NULL,
        FiscalYear INT NOT NULL,
        PeriodNo INT NOT NULL,
        CloseStatus NVARCHAR(30) NOT NULL DEFAULT(N'Open'),
        ClosedBy INT NULL,
        ClosedAt DATETIME2 NULL,
        ReopenedBy INT NULL,
        ReopenedAt DATETIME2 NULL,
        Notes NVARCHAR(1000) NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblAssetDepreciationRun', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblAssetDepreciationRun
    (
        tblAssetDepreciationRunID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblAssetDepreciationRun PRIMARY KEY,
        CompanyID INT NULL,
        PeriodID BIGINT NULL,
        RunDate DATE NOT NULL,
        RunStatus NVARCHAR(30) NOT NULL DEFAULT(N'Draft'),
        TotalDepreciation DECIMAL(19,4) NOT NULL DEFAULT(0),
        CreatedBy INT NULL,
        PostedBy INT NULL,
        PostedAt DATETIME2 NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblAssetDepreciationDetail', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblAssetDepreciationDetail
    (
        tblAssetDepreciationDetailID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblAssetDepreciationDetail PRIMARY KEY,
        RunID BIGINT NOT NULL,
        AssetID INT NULL,
        DepreciationAmount DECIMAL(19,4) NOT NULL DEFAULT(0),
        AccumulatedAmount DECIMAL(19,4) NOT NULL DEFAULT(0),
        BookValue DECIMAL(19,4) NOT NULL DEFAULT(0),
        JournalID BIGINT NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblBankReconciliationLine', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblBankReconciliationLine
    (
        tblBankReconciliationLineID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblBankReconciliationLine PRIMARY KEY,
        ReconciliationID BIGINT NOT NULL,
        StatementLineNo INT NULL,
        TransactionDate DATE NULL,
        Description NVARCHAR(500) NULL,
        Amount DECIMAL(19,4) NOT NULL DEFAULT(0),
        MatchedEntity NVARCHAR(100) NULL,
        MatchedEntityID BIGINT NULL,
        IsMatched BIT NOT NULL DEFAULT(0)
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblProcurementApproval', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblProcurementApproval
    (
        tblProcurementApprovalID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblProcurementApproval PRIMARY KEY,
        PurchaseRequestID BIGINT NULL,
        PurchaseOrderID BIGINT NULL,
        ApprovalLevel INT NOT NULL,
        ApproverID INT NULL,
        ApprovalStatus NVARCHAR(30) NOT NULL DEFAULT(N'Pending'),
        DecisionDate DATETIME2 NULL,
        Comments NVARCHAR(1000) NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblInventoryReservation', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblInventoryReservation
    (
        tblInventoryReservationID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblInventoryReservation PRIMARY KEY,
        ItemID INT NULL,
        WarehouseID INT NULL,
        ReferenceType NVARCHAR(50) NOT NULL,
        ReferenceID BIGINT NOT NULL,
        Quantity DECIMAL(19,4) NOT NULL,
        ReservationStatus NVARCHAR(30) NOT NULL DEFAULT(N'Active'),
        ExpiresAt DATETIME2 NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblInventoryReplenishment', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblInventoryReplenishment
    (
        tblInventoryReplenishmentID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblInventoryReplenishment PRIMARY KEY,
        ItemID INT NULL,
        WarehouseID INT NULL,
        MinQuantity DECIMAL(19,4) NOT NULL DEFAULT(0),
        MaxQuantity DECIMAL(19,4) NULL,
        ReorderQuantity DECIMAL(19,4) NULL,
        LeadDays INT NULL,
        IsActive BIT NOT NULL DEFAULT(1)
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblCostAllocationRun', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblCostAllocationRun
    (
        tblCostAllocationRunID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblCostAllocationRun PRIMARY KEY,
        CompanyID INT NULL,
        PeriodID BIGINT NULL,
        RunDate DATE NOT NULL,
        RunStatus NVARCHAR(30) NOT NULL DEFAULT(N'Draft'),
        Method NVARCHAR(50) NULL,
        PostedAt DATETIME2 NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblCRMCustomerInteraction', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblCRMCustomerInteraction
    (
        tblCRMCustomerInteractionID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblCRMCustomerInteraction PRIMARY KEY,
        CustomerID INT NULL,
        InteractionType NVARCHAR(50) NOT NULL,
        Subject NVARCHAR(200) NULL,
        InteractionDate DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
        Channel NVARCHAR(50) NULL,
        EmployeeID INT NULL,
        Details NVARCHAR(MAX) NULL,
        NextActionAt DATETIME2 NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblCRMSLA', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblCRMSLA
    (
        tblCRMSLAID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblCRMSLA PRIMARY KEY,
        SLAName NVARCHAR(200) NOT NULL,
        CaseType NVARCHAR(50) NULL,
        Priority NVARCHAR(30) NULL,
        ResponseMinutes INT NULL,
        ResolutionMinutes INT NULL,
        EscalationRuleJSON NVARCHAR(MAX) NULL,
        IsActive BIT NOT NULL DEFAULT(1)
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblCRMMarketingAutomation', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblCRMMarketingAutomation
    (
        tblCRMMarketingAutomationID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblCRMMarketingAutomation PRIMARY KEY,
        CampaignID INT NULL,
        TriggerCode NVARCHAR(80) NOT NULL,
        RuleJSON NVARCHAR(MAX) NULL,
        IsActive BIT NOT NULL DEFAULT(1),
        LastRunAt DATETIME2 NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblCRMLoyaltyAccount', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblCRMLoyaltyAccount
    (
        tblCRMLoyaltyAccountID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblCRMLoyaltyAccount PRIMARY KEY,
        CustomerID INT NOT NULL,
        ProgramID INT NULL,
        PointsBalance DECIMAL(19,4) NOT NULL DEFAULT(0),
        LifetimePoints DECIMAL(19,4) NOT NULL DEFAULT(0),
        Status NVARCHAR(30) NOT NULL DEFAULT(N'Active')
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblCRMLoyaltyTransaction', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblCRMLoyaltyTransaction
    (
        tblCRMLoyaltyTransactionID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblCRMLoyaltyTransaction PRIMARY KEY,
        AccountID BIGINT NOT NULL,
        TransactionType NVARCHAR(30) NOT NULL,
        Points DECIMAL(19,4) NOT NULL,
        ReferenceType NVARCHAR(50) NULL,
        ReferenceID BIGINT NULL,
        TransactionDate DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
        ExpiryDate DATE NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblNursingTask', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblNursingTask
    (
        tblNursingTaskID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblNursingTask PRIMARY KEY,
        EncounterID BIGINT NULL,
        PatientID INT NULL,
        TaskCode NVARCHAR(50) NOT NULL,
        TaskName NVARCHAR(200) NULL,
        AssignedNurseID INT NULL,
        ScheduledAt DATETIME2 NULL,
        CompletedAt DATETIME2 NULL,
        Status NVARCHAR(30) NOT NULL DEFAULT(N'Pending'),
        Notes NVARCHAR(1000) NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblEmergencyVisit', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblEmergencyVisit
    (
        tblEmergencyVisitID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblEmergencyVisit PRIMARY KEY,
        PatientID INT NULL,
        ArrivalAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
        TriageLevel NVARCHAR(30) NULL,
        ChiefComplaint NVARCHAR(1000) NULL,
        AssignedProviderID INT NULL,
        Disposition NVARCHAR(50) NULL,
        DepartedAt DATETIME2 NULL,
        Status NVARCHAR(30) NOT NULL DEFAULT(N'Open')
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblOperatingRoomSchedule', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblOperatingRoomSchedule
    (
        tblOperatingRoomScheduleID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblOperatingRoomSchedule PRIMARY KEY,
        EncounterID BIGINT NULL,
        PatientID INT NULL,
        ProcedureID INT NULL,
        OperatingRoomID INT NULL,
        SurgeonID INT NULL,
        StartAt DATETIME2 NOT NULL,
        EndAt DATETIME2 NULL,
        Status NVARCHAR(30) NOT NULL DEFAULT(N'Scheduled')
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblMedicationAdministration', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblMedicationAdministration
    (
        tblMedicationAdministrationID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblMedicationAdministration PRIMARY KEY,
        EncounterID BIGINT NULL,
        PatientID INT NULL,
        PrescriptionID BIGINT NULL,
        MedicationID INT NULL,
        Dose NVARCHAR(100) NULL,
        Route NVARCHAR(50) NULL,
        AdministeredAt DATETIME2 NULL,
        AdministeredBy INT NULL,
        Status NVARCHAR(30) NOT NULL DEFAULT(N'Pending'),
        ReasonNotGiven NVARCHAR(500) NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblClinicalOrder', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblClinicalOrder
    (
        tblClinicalOrderID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblClinicalOrder PRIMARY KEY,
        EncounterID BIGINT NULL,
        PatientID INT NULL,
        OrderType NVARCHAR(50) NOT NULL,
        OrderCode NVARCHAR(100) NULL,
        OrderName NVARCHAR(200) NULL,
        OrderedBy INT NULL,
        OrderedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
        Priority NVARCHAR(30) NULL,
        Status NVARCHAR(30) NOT NULL DEFAULT(N'Ordered'),
        ResultID BIGINT NULL,
        Notes NVARCHAR(MAX) NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblDischargeWorkflow', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblDischargeWorkflow
    (
        tblDischargeWorkflowID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblDischargeWorkflow PRIMARY KEY,
        EncounterID BIGINT NOT NULL,
        PatientID INT NULL,
        DischargeType NVARCHAR(50) NULL,
        DischargeSummary NVARCHAR(MAX) NULL,
        MedicationReconciliation NVARCHAR(MAX) NULL,
        FollowUpDate DATE NULL,
        DischargedBy INT NULL,
        DischargedAt DATETIME2 NULL,
        Status NVARCHAR(30) NOT NULL DEFAULT(N'Pending')
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblRCMClaimBatch', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblRCMClaimBatch
    (
        tblRCMClaimBatchID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblRCMClaimBatch PRIMARY KEY,
        CompanyID INT NULL,
        PayerID INT NULL,
        BatchNo NVARCHAR(50) NOT NULL,
        BatchDate DATE NOT NULL,
        ClaimCount INT NOT NULL DEFAULT(0),
        BatchStatus NVARCHAR(30) NOT NULL DEFAULT(N'Draft'),
        SubmittedAt DATETIME2 NULL,
        ExternalBatchID NVARCHAR(100) NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblRCMClaimValidation', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblRCMClaimValidation
    (
        tblRCMClaimValidationID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblRCMClaimValidation PRIMARY KEY,
        ClaimID BIGINT NOT NULL,
        RuleCode NVARCHAR(100) NOT NULL,
        ValidationMessage NVARCHAR(1000) NULL,
        Severity NVARCHAR(30) NOT NULL DEFAULT(N'Error'),
        ValidatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
        Resolved BIT NOT NULL DEFAULT(0)
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblRCMRemittanceLine', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblRCMRemittanceLine
    (
        tblRCMRemittanceLineID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblRCMRemittanceLine PRIMARY KEY,
        RemittanceID BIGINT NOT NULL,
        ClaimID BIGINT NULL,
        InvoiceID BIGINT NULL,
        PaidAmount DECIMAL(19,4) NOT NULL DEFAULT(0),
        AdjustmentAmount DECIMAL(19,4) NOT NULL DEFAULT(0),
        DenialCode NVARCHAR(50) NULL,
        DenialReason NVARCHAR(1000) NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblRCMDenialAppeal', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblRCMDenialAppeal
    (
        tblRCMDenialAppealID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblRCMDenialAppeal PRIMARY KEY,
        ClaimID BIGINT NOT NULL,
        DenialCode NVARCHAR(50) NULL,
        AppealLevel INT NOT NULL DEFAULT(1),
        AppealText NVARCHAR(MAX) NULL,
        SubmittedAt DATETIME2 NULL,
        DueAt DATETIME2 NULL,
        Status NVARCHAR(30) NOT NULL DEFAULT(N'Draft'),
        Outcome NVARCHAR(1000) NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblRCMPayerSettlement', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblRCMPayerSettlement
    (
        tblRCMPayerSettlementID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblRCMPayerSettlement PRIMARY KEY,
        PayerID INT NULL,
        SettlementDate DATE NOT NULL,
        SettlementAmount DECIMAL(19,4) NOT NULL DEFAULT(0),
        BankTransactionID BIGINT NULL,
        Status NVARCHAR(30) NOT NULL DEFAULT(N'Pending'),
        SettledAt DATETIME2 NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblHotelGuest', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblHotelGuest
    (
        tblHotelGuestID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblHotelGuest PRIMARY KEY,
        GuestCode NVARCHAR(50) NULL,
        GuestName NVARCHAR(200) NOT NULL,
        Phone NVARCHAR(50) NULL,
        Email NVARCHAR(200) NULL,
        NationalID NVARCHAR(100) NULL,
        NationalityID INT NULL,
        Notes NVARCHAR(1000) NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblHotelHousekeepingTask', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblHotelHousekeepingTask
    (
        tblHotelHousekeepingTaskID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblHotelHousekeepingTask PRIMARY KEY,
        PropertyID INT NULL,
        RoomID INT NULL,
        ReservationID BIGINT NULL,
        TaskType NVARCHAR(50) NOT NULL DEFAULT(N'Cleaning'),
        AssignedTo INT NULL,
        ScheduledAt DATETIME2 NULL,
        CompletedAt DATETIME2 NULL,
        Status NVARCHAR(30) NOT NULL DEFAULT(N'Pending'),
        InspectionNotes NVARCHAR(1000) NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblHotelMaintenanceRequest', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblHotelMaintenanceRequest
    (
        tblHotelMaintenanceRequestID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblHotelMaintenanceRequest PRIMARY KEY,
        PropertyID INT NULL,
        RoomID INT NULL,
        RequestType NVARCHAR(50) NOT NULL,
        Description NVARCHAR(MAX) NULL,
        Priority NVARCHAR(30) NOT NULL DEFAULT(N'Normal'),
        AssignedTo INT NULL,
        OpenedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
        ClosedAt DATETIME2 NULL,
        Status NVARCHAR(30) NOT NULL DEFAULT(N'Open')
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblHotelNightAudit', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblHotelNightAudit
    (
        tblHotelNightAuditID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblHotelNightAudit PRIMARY KEY,
        PropertyID INT NULL,
        AuditDate DATE NOT NULL,
        StartedAt DATETIME2 NULL,
        CompletedAt DATETIME2 NULL,
        AuditedBy INT NULL,
        Status NVARCHAR(30) NOT NULL DEFAULT(N'Pending'),
        Notes NVARCHAR(1000) NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblRestaurantRecipe', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblRestaurantRecipe
    (
        tblRestaurantRecipeID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblRestaurantRecipe PRIMARY KEY,
        ItemID INT NULL,
        RecipeCode NVARCHAR(50) NOT NULL,
        RecipeName NVARCHAR(200) NOT NULL,
        YieldQuantity DECIMAL(19,4) NOT NULL DEFAULT(1),
        YieldUnit NVARCHAR(30) NULL,
        CostCalculatedAt DATETIME2 NULL,
        IsActive BIT NOT NULL DEFAULT(1)
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblRestaurantRecipeLine', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblRestaurantRecipeLine
    (
        tblRestaurantRecipeLineID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblRestaurantRecipeLine PRIMARY KEY,
        RecipeID BIGINT NOT NULL,
        IngredientItemID INT NOT NULL,
        Quantity DECIMAL(19,4) NOT NULL,
        UnitID INT NULL,
        WastePercent DECIMAL(9,4) NOT NULL DEFAULT(0)
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblKitchenProduction', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblKitchenProduction
    (
        tblKitchenProductionID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblKitchenProduction PRIMARY KEY,
        RecipeID BIGINT NULL,
        ProductionNo NVARCHAR(50) NOT NULL,
        PlannedQuantity DECIMAL(19,4) NOT NULL,
        ActualQuantity DECIMAL(19,4) NULL,
        ProductionDate DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
        WarehouseID INT NULL,
        Status NVARCHAR(30) NOT NULL DEFAULT(N'Planned'),
        ProducedBy INT NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblRentalContractRenewal', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblRentalContractRenewal
    (
        tblRentalContractRenewalID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblRentalContractRenewal PRIMARY KEY,
        RentalContractID BIGINT NOT NULL,
        PreviousEndDate DATE NULL,
        NewEndDate DATE NOT NULL,
        RenewalAmount DECIMAL(19,4) NULL,
        ApprovedBy INT NULL,
        RenewalDate DATE NOT NULL DEFAULT(CONVERT(date,SYSDATETIME())),
        Status NVARCHAR(30) NOT NULL DEFAULT(N'Pending')
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblRentalEvictionWorkflow', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblRentalEvictionWorkflow
    (
        tblRentalEvictionWorkflowID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblRentalEvictionWorkflow PRIMARY KEY,
        RentalContractID BIGINT NOT NULL,
        Reason NVARCHAR(1000) NULL,
        NoticeDate DATE NULL,
        NoticeExpiry DATE NULL,
        LegalReference NVARCHAR(200) NULL,
        Status NVARCHAR(30) NOT NULL DEFAULT(N'Draft'),
        ClosedAt DATETIME2 NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblRetailPOSSession', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblRetailPOSSession
    (
        tblRetailPOSSessionID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblRetailPOSSession PRIMARY KEY,
        StoreID INT NULL,
        TerminalID INT NULL,
        CashierID INT NULL,
        OpenedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
        OpeningCash DECIMAL(19,4) NOT NULL DEFAULT(0),
        ClosedAt DATETIME2 NULL,
        ClosingCash DECIMAL(19,4) NULL,
        Status NVARCHAR(30) NOT NULL DEFAULT(N'Open')
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblRetailPromotion', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblRetailPromotion
    (
        tblRetailPromotionID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblRetailPromotion PRIMARY KEY,
        PromotionCode NVARCHAR(50) NOT NULL,
        PromotionName NVARCHAR(200) NULL,
        StartDate DATE NOT NULL,
        EndDate DATE NOT NULL,
        RuleJSON NVARCHAR(MAX) NULL,
        IsActive BIT NOT NULL DEFAULT(1)
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblGovernmentIntegrationProfile', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblGovernmentIntegrationProfile
    (
        tblGovernmentIntegrationProfileID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblGovernmentIntegrationProfile PRIMARY KEY,
        CountryCode CHAR(2) NOT NULL,
        PlatformCode NVARCHAR(80) NOT NULL,
        PlatformName NVARCHAR(200) NULL,
        EntityType NVARCHAR(80) NULL,
        ConfigJSON NVARCHAR(MAX) NULL,
        IsEnabled BIT NOT NULL DEFAULT(0),
        LastTestAt DATETIME2 NULL,
        LastTestStatus NVARCHAR(30) NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblGovernmentSubmission', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblGovernmentSubmission
    (
        tblGovernmentSubmissionID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblGovernmentSubmission PRIMARY KEY,
        PlatformCode NVARCHAR(80) NOT NULL,
        EntityType NVARCHAR(80) NOT NULL,
        EntityID BIGINT NOT NULL,
        PayloadJSON NVARCHAR(MAX) NOT NULL,
        SubmittedAt DATETIME2 NULL,
        ExternalID NVARCHAR(200) NULL,
        Status NVARCHAR(30) NOT NULL DEFAULT(N'Queued'),
        ResponseJSON NVARCHAR(MAX) NULL,
        RetryCount INT NOT NULL DEFAULT(0)
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblGovernmentSubmissionLog', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblGovernmentSubmissionLog
    (
        tblGovernmentSubmissionLogID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblGovernmentSubmissionLog PRIMARY KEY,
        SubmissionID BIGINT NOT NULL,
        EventAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
        EventType NVARCHAR(50) NOT NULL,
        HttpStatus INT NULL,
        Message NVARCHAR(MAX) NULL,
        ResponseJSON NVARCHAR(MAX) NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblSystemAuditEvent', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblSystemAuditEvent
    (
        tblSystemAuditEventID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblSystemAuditEvent PRIMARY KEY,
        UserID INT NULL,
        CompanyID INT NULL,
        BranchID INT NULL,
        EventType NVARCHAR(50) NOT NULL,
        EntityName NVARCHAR(128) NOT NULL,
        EntityID BIGINT NULL,
        EventAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME()),
        ClientIP NVARCHAR(50) NULL,
        DetailsJSON NVARCHAR(MAX) NULL
        ,CreatedAt DATETIME2 NOT NULL DEFAULT(SYSDATETIME())
        ,UpdatedAt DATETIME2 NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.tblCompanyActivity', N'U') IS NOT NULL AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.tblCompanyActivity') AND name=N'IX_tblCompanyActivity_Lookup')
    CREATE INDEX IX_tblCompanyActivity_Lookup ON dbo.tblCompanyActivity (CreatedAt) INCLUDE (UpdatedAt);
GO
IF OBJECT_ID(N'dbo.tblActivityModule', N'U') IS NOT NULL AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.tblActivityModule') AND name=N'IX_tblActivityModule_Lookup')
    CREATE INDEX IX_tblActivityModule_Lookup ON dbo.tblActivityModule (CreatedAt) INCLUDE (UpdatedAt);
GO
IF OBJECT_ID(N'dbo.tblActivityForm', N'U') IS NOT NULL AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.tblActivityForm') AND name=N'IX_tblActivityForm_Lookup')
    CREATE INDEX IX_tblActivityForm_Lookup ON dbo.tblActivityForm (CreatedAt) INCLUDE (UpdatedAt);
GO
IF OBJECT_ID(N'dbo.tblActivityWorkflow', N'U') IS NOT NULL AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.tblActivityWorkflow') AND name=N'IX_tblActivityWorkflow_Lookup')
    CREATE INDEX IX_tblActivityWorkflow_Lookup ON dbo.tblActivityWorkflow (CreatedAt) INCLUDE (UpdatedAt);
GO
IF OBJECT_ID(N'dbo.tblWorkflowInstance', N'U') IS NOT NULL AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.tblWorkflowInstance') AND name=N'IX_tblWorkflowInstance_Lookup')
    CREATE INDEX IX_tblWorkflowInstance_Lookup ON dbo.tblWorkflowInstance (CreatedAt) INCLUDE (UpdatedAt);
GO
IF OBJECT_ID(N'dbo.tblWorkflowTask', N'U') IS NOT NULL AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.tblWorkflowTask') AND name=N'IX_tblWorkflowTask_Lookup')
    CREATE INDEX IX_tblWorkflowTask_Lookup ON dbo.tblWorkflowTask (CreatedAt) INCLUDE (UpdatedAt);
GO
IF OBJECT_ID(N'dbo.tblBudgetHeader', N'U') IS NOT NULL AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.tblBudgetHeader') AND name=N'IX_tblBudgetHeader_Lookup')
    CREATE INDEX IX_tblBudgetHeader_Lookup ON dbo.tblBudgetHeader (CreatedAt) INCLUDE (UpdatedAt);
GO
IF OBJECT_ID(N'dbo.tblBudgetLine', N'U') IS NOT NULL AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.tblBudgetLine') AND name=N'IX_tblBudgetLine_Lookup')
    CREATE INDEX IX_tblBudgetLine_Lookup ON dbo.tblBudgetLine (CreatedAt) INCLUDE (UpdatedAt);
GO
IF OBJECT_ID(N'dbo.tblBankReconciliationLine', N'U') IS NOT NULL AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.tblBankReconciliationLine') AND name=N'IX_tblBankReconciliationLine_Lookup')
    CREATE INDEX IX_tblBankReconciliationLine_Lookup ON dbo.tblBankReconciliationLine (CreatedAt) INCLUDE (UpdatedAt);
GO
IF OBJECT_ID(N'dbo.tblInventoryReservation', N'U') IS NOT NULL AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.tblInventoryReservation') AND name=N'IX_tblInventoryReservation_Lookup')
    CREATE INDEX IX_tblInventoryReservation_Lookup ON dbo.tblInventoryReservation (CreatedAt) INCLUDE (UpdatedAt);
GO
IF OBJECT_ID(N'dbo.tblClinicalOrder', N'U') IS NOT NULL AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.tblClinicalOrder') AND name=N'IX_tblClinicalOrder_Lookup')
    CREATE INDEX IX_tblClinicalOrder_Lookup ON dbo.tblClinicalOrder (CreatedAt) INCLUDE (UpdatedAt);
GO
IF OBJECT_ID(N'dbo.tblRCMClaimBatch', N'U') IS NOT NULL AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.tblRCMClaimBatch') AND name=N'IX_tblRCMClaimBatch_Lookup')
    CREATE INDEX IX_tblRCMClaimBatch_Lookup ON dbo.tblRCMClaimBatch (CreatedAt) INCLUDE (UpdatedAt);
GO
IF OBJECT_ID(N'dbo.tblGovernmentSubmission', N'U') IS NOT NULL AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.tblGovernmentSubmission') AND name=N'IX_tblGovernmentSubmission_Lookup')
    CREATE INDEX IX_tblGovernmentSubmission_Lookup ON dbo.tblGovernmentSubmission (CreatedAt) INCLUDE (UpdatedAt);
GO
-- Activity configuration summary view (supplemental tables only)
IF OBJECT_ID(N'dbo.vwAYSERDBActivityConfiguration',N'V') IS NULL EXEC(N'CREATE VIEW dbo.vwAYSERDBActivityConfiguration AS SELECT ca.CompanyActivityID, ca.CompanyID, ca.ActivityID, ca.IsPrimary, ca.IsActive, am.ModuleID, am.IsRequired, am.IsEnabled FROM dbo.tblCompanyActivity ca LEFT JOIN dbo.tblActivityModule am ON am.ActivityID=ca.ActivityID');
GO

-- Basic workflow state transition helper. Caller validates permissions and business rules.
IF OBJECT_ID(N'dbo.uspAYSERDBWorkflowTaskDecision',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.uspAYSERDBWorkflowTaskDecision @TaskID BIGINT, @Decision NVARCHAR(30), @Comments NVARCHAR(1000)=NULL, @UserID INT=NULL AS BEGIN SET NOCOUNT ON; UPDATE dbo.tblWorkflowTask SET TaskStatus=@Decision, Decision=@Decision, Comments=@Comments, CompletedAt=SYSDATETIME() WHERE tblWorkflowTaskID=@TaskID AND TaskStatus=N''Pending''; IF @@ROWCOUNT=0 THROW 51001, N''Task not found or no longer pending'', 1; END');
GO
