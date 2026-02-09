CREATE TABLE [dbo].[JobWorkMaster] (
    [JobWorkID]          INT              IDENTITY (1, 1) NOT NULL,
    [JobWorkDescription] VARCHAR (500)    NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobWorkMaster] PRIMARY KEY CLUSTERED ([JobWorkID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

