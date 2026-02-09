CREATE TABLE [dbo].[EmailFolderMaster] (
    [EmailFolderID]        INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailFolderName]      VARCHAR (255)    NULL,
    [FolderImagePath]      VARCHAR (MAX)    NULL,
    [DisplayOrderOnScreen] INT              NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_EmailFolderMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailFolderID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

