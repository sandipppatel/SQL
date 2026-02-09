CREATE TABLE [dbo].[ConditionMaster] (
    [ConditionID]   INT              IDENTITY (1, 1) NOT NULL,
    [ConditionText] VARCHAR (30)     NOT NULL,
    [CompanyID]     TINYINT          NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ConditionMaster] PRIMARY KEY CLUSTERED ([ConditionID] ASC) WITH (FILLFACTOR = 90)
);


GO

