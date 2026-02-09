CREATE TABLE [dbo].[ScannedViewJob] (
    [ScannedViewJobID] INT              IDENTITY (1, 1) NOT NULL,
    [JobcollectionID]  INT              NOT NULL,
    [IsActive]         BIT              CONSTRAINT [DF_ScannedViewJob_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedDate]      DATETIME         CONSTRAINT [DF_ScannedViewJob_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]        INT              NOT NULL,
    [ModifyClick]      BIT              CONSTRAINT [DF_ScannedViewJob_ModifyClick] DEFAULT ((0)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ScannedViewJob] PRIMARY KEY CLUSTERED ([ScannedViewJobID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ScannedViewJob_JobCollection] FOREIGN KEY ([JobcollectionID]) REFERENCES [dbo].[JobCollection] ([JobCollectionID])
);


GO

