CREATE TABLE [dbo].[UploadFromMaster] (
    [UploadFromID] INT          IDENTITY (1, 1) NOT NULL,
    [UploadFrom]   VARCHAR (50) NOT NULL,
    CONSTRAINT [PK__UploadFr__0E59D26D8A67C970] PRIMARY KEY CLUSTERED ([UploadFromID] ASC) WITH (FILLFACTOR = 90)
);


GO

