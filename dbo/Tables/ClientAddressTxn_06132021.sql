CREATE TABLE [dbo].[ClientAddressTxn_06132021] (
    [ClientAddressTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]           INT              NOT NULL,
    [AddressID]          INT              NOT NULL,
    [CompanyID]          TINYINT          NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL
);


GO

