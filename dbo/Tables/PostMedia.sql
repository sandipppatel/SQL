CREATE TABLE [dbo].[PostMedia] (
    [PostMediaID]    INT              IDENTITY (1, 1) NOT NULL,
    [PostID]         INT              NULL,
    [MediaTypeID]    INT              NULL,
    [MediaContent]   VARBINARY (MAX)  NOT NULL,
    [MediaName]      VARCHAR (300)    NOT NULL,
    [MediaExtension] VARCHAR (10)     NOT NULL,
    [MediaType]      VARCHAR (250)    NULL,
    [IsActive]       BIT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]    DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]   DATETIME         NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([PostMediaID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    FOREIGN KEY ([PostID]) REFERENCES [dbo].[Post] ([PostID]),
    FOREIGN KEY ([PostID]) REFERENCES [dbo].[Post] ([PostID])
);


GO

