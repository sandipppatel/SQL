CREATE TABLE [dbo].[MetropolitanAreaZIPCode] (
    [MetropolitanAreaZIPCodeID] INT              IDENTITY (1, 1) NOT NULL,
    [MetropolitanAreaID]        INT              NOT NULL,
    [ZIPCodeID]                 INT              NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MetropolitanAreaZIPCode] PRIMARY KEY CLUSTERED ([MetropolitanAreaZIPCodeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [Ix_ZIPCodeID]
    ON [dbo].[MetropolitanAreaZIPCode]([ZIPCodeID] ASC)
    INCLUDE([MetropolitanAreaID]) WITH (FILLFACTOR = 90);


GO

