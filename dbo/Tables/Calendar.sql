CREATE TABLE [dbo].[Calendar] (
    [ID]     INT              IDENTITY (1, 1) NOT NULL,
    [CDate]  DATE             NOT NULL,
    [LinkID] UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

