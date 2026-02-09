CREATE TABLE [dbo].[RequirementMatch] (
    [RequirementMatchID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]      INT              NOT NULL,
    [JobID]              INT              NOT NULL,
    [Score]              NUMERIC (18, 2)  NULL,
    [CreatedDate]        DATETIME         CONSTRAINT [DF_RequirementMatch_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementMatch] PRIMARY KEY CLUSTERED ([RequirementMatchID] ASC) WITH (FILLFACTOR = 90)
);


GO

