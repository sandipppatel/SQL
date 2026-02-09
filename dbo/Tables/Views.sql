CREATE TABLE [dbo].[Views] (
    [Id]          INT              IDENTITY (1, 1) NOT NULL,
    [ViewName]    NVARCHAR (50)    NULL,
    [ViewPath]    NVARCHAR (500)   NULL,
    [ViewContent] NVARCHAR (MAX)   NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Views] PRIMARY KEY CLUSTERED ([Id] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

