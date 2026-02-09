CREATE TABLE [dbo].[JobCollectionExtension] (
    [JobCollectionExtensionID] INT              IDENTITY (1, 1) NOT NULL,
    [JobCollectionID]          INT              NOT NULL,
    [Qualification]            NVARCHAR (100)   NULL,
    [Experience]               VARCHAR (20)     NULL,
    [JobType]                  NVARCHAR (100)   NULL,
    [UploadType]               INT              NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobCollectionExtention] PRIMARY KEY CLUSTERED ([JobCollectionExtensionID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_JobCollectionExtention_JobCollection] FOREIGN KEY ([JobCollectionID]) REFERENCES [dbo].[JobCollection] ([JobCollectionID])
);


GO

