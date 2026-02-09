CREATE TABLE [dbo].[NewCand] (
    [id]     INT              NOT NULL,
    [CandID] INT              NULL,
    [LinkID] UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([id] ASC) WITH (FILLFACTOR = 85)
);


GO

