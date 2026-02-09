CREATE TABLE [dbo].[MeetingFlagMaster] (
    [MeetingFlagId] INT              NOT NULL,
    [Name]          NVARCHAR (50)    NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MeetingFlagMaster] PRIMARY KEY CLUSTERED ([MeetingFlagId] ASC) WITH (FILLFACTOR = 90)
);


GO

