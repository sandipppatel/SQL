CREATE TABLE [dbo].[TAUserCompanyTxn] (
    [UserCompanyTxnID]    INT              NOT NULL,
    [UserID]              INT              NOT NULL,
    [ClientAccountTypeID] INT              NOT NULL,
    [FromEmailID]         INT              NOT NULL,
    [IsActive]            BIT              NOT NULL,
    [IsDefaultLogin]      BIT              NOT NULL,
    [CompanyID]           TINYINT          NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL
);


GO

