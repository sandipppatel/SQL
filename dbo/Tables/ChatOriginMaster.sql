CREATE TABLE [dbo].[ChatOriginMaster] (
    [ChatOriginMasterID] INT              NOT NULL,
    [OriginType]         NVARCHAR (50)    NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ChatOriginMaster] PRIMARY KEY CLUSTERED ([ChatOriginMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

