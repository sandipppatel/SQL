CREATE TABLE [dbo].[CandidatePlanActive] (
    [CandidatePlanActiveID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidatePlanTxnID]    INT              NOT NULL,
    [ActiveDate]            DATETIME         NULL,
    [EndDate]               DATETIME         NULL,
    [IsActive]              BIT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidatePlanActive] PRIMARY KEY CLUSTERED ([CandidatePlanActiveID] ASC) WITH (FILLFACTOR = 90)
);


GO

