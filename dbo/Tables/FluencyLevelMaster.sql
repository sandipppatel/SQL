CREATE TABLE [dbo].[FluencyLevelMaster] (
    [FluencyLevelID] TINYINT          IDENTITY (1, 1) NOT NULL,
    [LevelName]      VARCHAR (100)    NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FluencyLevelMaster] PRIMARY KEY CLUSTERED ([FluencyLevelID] ASC) WITH (FILLFACTOR = 90)
);


GO

