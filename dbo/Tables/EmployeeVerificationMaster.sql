CREATE TABLE [dbo].[EmployeeVerificationMaster] (
    [EmployeeVerificationID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmployeeID]             INT              NULL,
    [AgencyName]             VARCHAR (100)    NOT NULL,
    [AgencyEmail]            VARCHAR (100)    NOT NULL,
    [EmployeeDtl]            VARCHAR (500)    NULL,
    [isPaymentDone]          BIT              NULL,
    [PaymentAmt]             NUMERIC (18, 2)  NULL,
    [CreatedDate]            DATETIME         NULL,
    [ModifiedDate]           DATETIME         NULL,
    [ModifiedUser]           INT              NULL,
    [VerificationStatus]     INT              CONSTRAINT [DF_EmployeeVerificationMaster_VerificationStatus] DEFAULT ((0)) NULL,
    [FirstName]              VARCHAR (200)    NULL,
    [LastName]               VARCHAR (200)    NULL,
    [IsApproved]             INT              CONSTRAINT [DF_EmployeeVerificationMaste_IsApproved] DEFAULT ((0)) NOT NULL,
    [File1]                  VARCHAR (200)    NULL,
    [File2]                  VARCHAR (200)    NULL,
    [CompanyID]              TINYINT          CONSTRAINT [DF_EmployeeVerificationMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmployeeVerificationMaste] PRIMARY KEY CLUSTERED ([EmployeeVerificationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

