CREATE TABLE [dbo].[PostCommentByMediaTxn] (
    [PostCommentByMediaTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [PostCommentByID]         INT              NULL,
    [MediaTypeID]             INT              NULL,
    [MediaContent]            VARBINARY (MAX)  NOT NULL,
    [MediaName]               VARCHAR (300)    NOT NULL,
    [MediaExtension]          VARCHAR (10)     NOT NULL,
    [MediaType]               VARCHAR (250)    NULL,
    [IsActive]                BIT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]             DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]            DATETIME         NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([PostCommentByMediaTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_PostCommentByMediaTxn_PostCommentBy] FOREIGN KEY ([PostCommentByID]) REFERENCES [dbo].[PostCommentBy] ([PostCommentByID])
);


GO

