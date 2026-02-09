CREATE TABLE [dbo].[ClientStatusMaster] (
    [ClientStatusMasterId]   INT              IDENTITY (1, 1) NOT NULL,
    [ClientStatusMasterText] VARCHAR (50)     NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserStatusMaster] PRIMARY KEY CLUSTERED ([ClientStatusMasterId] ASC) WITH (FILLFACTOR = 90)
);


GO

