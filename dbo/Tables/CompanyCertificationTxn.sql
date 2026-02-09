CREATE TABLE [dbo].[CompanyCertificationTxn] (
    [CompanyCertificationTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CertificationsID]          INT              NOT NULL,
    [CompanyID]                 INT              NOT NULL,
    [CreatedBy]                 INT              NULL,
    [CreatedDate]               DATETIME         NULL,
    [ModifiedBy]                INT              NULL,
    [ModifiedDate]              DATETIME         NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL
);


GO

