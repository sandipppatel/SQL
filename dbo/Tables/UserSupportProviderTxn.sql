CREATE TABLE [dbo].[UserSupportProviderTxn] (
    [UserSupportProviderTxnID] INT IDENTITY (1, 1) NOT NULL,
    [UserID]                   INT NULL,
    [FromEmailID]              INT NULL,
    [IsActive]                 BIT NULL,
    [IsDefaultLogin]           BIT NULL,
    [SupportProviderID]        INT NULL,
    [ClientAccountTypeID]      INT NULL,
    PRIMARY KEY CLUSTERED ([UserSupportProviderTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

