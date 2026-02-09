CREATE TABLE [dbo].[CandidateRateInfo] (
    [EMPLOYEE NAME] NVARCHAR (255)   NULL,
    [CLIENT NAME]   NVARCHAR (255)   NULL,
    [PAYROLL ITEM]  NVARCHAR (255)   NULL,
    [BILL RATE]     FLOAT (53)       NULL,
    [Start Date]    DATETIME         NULL,
    [End Date]      DATETIME         NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL
);


GO

