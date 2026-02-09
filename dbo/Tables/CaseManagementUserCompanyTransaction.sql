CREATE TABLE [dbo].[CaseManagementUserCompanyTransaction] (
    [TransactionID] INT      IDENTITY (1, 1) NOT NULL,
    [UserID]        INT      NOT NULL,
    [ClientID]      INT      NOT NULL,
    [StartDate]     DATETIME NOT NULL,
    [EndDate]       DATETIME NOT NULL,
    [IsActive]      BIT      CONSTRAINT [DF_UserCompanyTransaction_IsActive] DEFAULT ((1)) NOT NULL,
    CONSTRAINT [PK_CaseManagementUserCompanyTransaction] PRIMARY KEY CLUSTERED ([TransactionID] ASC) WITH (FILLFACTOR = 90)
);


GO

