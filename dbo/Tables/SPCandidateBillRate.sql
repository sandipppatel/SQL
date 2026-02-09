CREATE TABLE [dbo].[SPCandidateBillRate] (
    [EmploymentOATXNID]   FLOAT (53)       NULL,
    [ClientName]          NVARCHAR (255)   NULL,
    [FirstName]           NVARCHAR (255)   NULL,
    [LastName]            NVARCHAR (255)   NULL,
    [EffectiveBillRate]   FLOAT (53)       NULL,
    [Portal Bill Rate]    MONEY            NULL,
    [Portal OT  BillRate] MONEY            NULL,
    [QBTPayRollTypeText]  NVARCHAR (255)   NULL,
    [EffectiveDate]       DATETIME         NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL
);


GO

