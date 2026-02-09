CREATE TABLE [dbo].[MediaStatusMaster] (
    [MediaStatusID] TINYINT          IDENTITY (1, 1) NOT NULL,
    [MediaStatus]   VARCHAR (100)    NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MediaStatusMaster] PRIMARY KEY CLUSTERED ([MediaStatusID] ASC) WITH (FILLFACTOR = 90)
);


GO

