CREATE TABLE [dbo].[EmailReceiveFromSvcFolderFilter] (
    [FolderFilterID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [FolderFilterText] VARCHAR (255)    NOT NULL,
    [EmailFolderID]    INT              NOT NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_EmailReceiveFromSvcFolderFilter_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmailReceiveSvcFolderFilter] PRIMARY KEY CLUSTERED ([FolderFilterID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmailReceiveSvcFolderFilter_EmailFolderMaster] FOREIGN KEY ([EmailFolderID]) REFERENCES [dbo].[EmailFolderMaster] ([EmailFolderID])
);


GO

