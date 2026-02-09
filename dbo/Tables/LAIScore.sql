CREATE TABLE [dbo].[LAIScore] (
    [LAIScoreID] INT              IDENTITY (1, 1) NOT NULL,
    [ZipCodeID]  INT              NULL,
    [LAIScore]   INT              NOT NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__LAIScore__F768B4AF9445CC1D] PRIMARY KEY CLUSTERED ([LAIScoreID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK__LAIScore__ZipCod__3F888B72] FOREIGN KEY ([ZipCodeID]) REFERENCES [dbo].[ZIPCodeMaster] ([ZIPCodeID])
);


GO

