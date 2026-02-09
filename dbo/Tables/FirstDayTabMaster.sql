CREATE TABLE [dbo].[FirstDayTabMaster] (
    [FirstDayTabID]   INT              IDENTITY (1, 1) NOT NULL,
    [FirstDayTabName] VARCHAR (512)    NOT NULL,
    [IsActive]        BIT              CONSTRAINT [DF_FirstDayTabMaster_IsActive] DEFAULT ((1)) NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FirstDayTabMaster] PRIMARY KEY CLUSTERED ([FirstDayTabID] ASC) WITH (FILLFACTOR = 90)
);


GO

