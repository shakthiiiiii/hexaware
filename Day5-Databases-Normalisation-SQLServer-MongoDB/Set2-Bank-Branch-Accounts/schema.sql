-- Day5 | Shakthi | Adapted practice assignment
-- Day 5 - Set 2: Bank Branch Accounts Schema (SQL Server 2025)

CREATE DATABASE BankBranchDB;
GO

USE BankBranchDB;
GO

CREATE TABLE Branches (
    branch_id   INT IDENTITY(1,1) PRIMARY KEY,
    branch_code VARCHAR(15)  NOT NULL UNIQUE,
    branch_name VARCHAR(120) NOT NULL,
    city        VARCHAR(80)  NOT NULL
);

CREATE TABLE RelationshipManagers (
    rm_id     INT IDENTITY(1,1) PRIMARY KEY,
    emp_code  VARCHAR(20)  NOT NULL UNIQUE,
    full_name VARCHAR(120) NOT NULL,
    branch_id INT          NOT NULL,
    CONSTRAINT FK_RM_Branch FOREIGN KEY (branch_id)
        REFERENCES Branches(branch_id) ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE Customers (
    customer_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name   VARCHAR(120) NOT NULL,
    address     VARCHAR(250) NOT NULL,
    pan_number  VARCHAR(15)  NOT NULL UNIQUE
);

CREATE TABLE Accounts (
    account_id     INT IDENTITY(1,1) PRIMARY KEY,
    account_number VARCHAR(20)    NOT NULL UNIQUE,
    customer_id    INT            NOT NULL,
    branch_id      INT            NOT NULL,
    rm_id          INT            NOT NULL,
    account_type   VARCHAR(20)    NOT NULL,
    balance        DECIMAL(14, 2) NOT NULL CONSTRAINT DF_Accounts_Balance DEFAULT (0.00),
    opened_date    DATE           NOT NULL CONSTRAINT DF_Accounts_Opened DEFAULT (CAST(GETDATE() AS DATE)),
    CONSTRAINT CHK_Accounts_Type CHECK (account_type IN ('Savings', 'Current', 'Salary')),
    CONSTRAINT CHK_Accounts_Savings_Balance CHECK (
        (account_type = 'Savings' AND balance >= 0) OR (account_type <> 'Savings')
    ),
    -- ON DELETE NO ACTION protects financial audit history from accidental cascade deletes
    CONSTRAINT FK_Accounts_Customer FOREIGN KEY (customer_id)
        REFERENCES Customers(customer_id) ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT FK_Accounts_Branch FOREIGN KEY (branch_id)
        REFERENCES Branches(branch_id) ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT FK_Accounts_RM FOREIGN KEY (rm_id)
        REFERENCES RelationshipManagers(rm_id) ON UPDATE NO ACTION ON DELETE NO ACTION
);

CREATE TABLE Transactions (
    tx_id       INT IDENTITY(1,1) PRIMARY KEY,
    account_id  INT            NOT NULL,
    tx_date     DATETIME2      NOT NULL CONSTRAINT DF_Tx_Date DEFAULT (SYSDATETIME()),
    tx_type     VARCHAR(10)    NOT NULL CHECK (tx_type IN ('CREDIT', 'DEBIT')),
    amount      DECIMAL(14, 2) NOT NULL CHECK (amount > 0),
    description VARCHAR(200)   NOT NULL,
    -- Composite candidate/lookup index on (account_id, tx_date)
    CONSTRAINT FK_Tx_Account FOREIGN KEY (account_id)
        REFERENCES Accounts(account_id) ON UPDATE CASCADE ON DELETE CASCADE
);
GO
