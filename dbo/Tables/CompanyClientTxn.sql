CREATE TABLE [dbo].[CompanyClientTxn] (
    [CompanyClientTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CompanyID]          TINYINT          NULL,
    [ClientID]           INT              NOT NULL,
    [CreatedDate]        DATETIME         NOT NULL,
    [CreatedBy]          INT              NOT NULL,
    [IsActive]           BIT              NOT NULL,
    [ModifiedBy]         INT              NULL,
    [ModifiedDate]       DATETIME         NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL
);


GO

