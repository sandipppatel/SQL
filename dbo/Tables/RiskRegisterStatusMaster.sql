CREATE TABLE [dbo].[RiskRegisterStatusMaster] (
    [RiskRegisterStatusID]   INT              IDENTITY (1, 1) NOT NULL,
    [RiskRegisterStatusName] VARCHAR (250)    NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RiskRegisterStatusMaster] PRIMARY KEY CLUSTERED ([RiskRegisterStatusID] ASC) WITH (FILLFACTOR = 90)
);


GO

