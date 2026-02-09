CREATE TABLE [dbo].[CaptionMaster] (
    [CaptionMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [CaptionType]     VARCHAR (250)    NOT NULL,
    [CaptionText]     VARCHAR (250)    NOT NULL,
    [CountryID]       INT              NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CaptionMasterID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CaptionMaster_CountryMaster] FOREIGN KEY ([CountryID]) REFERENCES [dbo].[CountryMaster] ([CountryID])
);


GO

