CREATE TABLE [dbo].[SourceMaster] (
    [SourceID]   INT              IDENTITY (1, 1) NOT NULL,
    [SourceText] VARCHAR (50)     NULL,
    [IsActive]   BIT              CONSTRAINT [DF_SourceMaster_IsActive] DEFAULT ((1)) NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SourceMaster] PRIMARY KEY CLUSTERED ([SourceID] ASC) WITH (FILLFACTOR = 90)
);


GO

