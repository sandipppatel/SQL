CREATE TABLE [dbo].[PortalMaster] (
    [PortalMasterId] INT              NOT NULL,
    [Name]           NVARCHAR (50)    NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PortalMaster] PRIMARY KEY CLUSTERED ([PortalMasterId] ASC) WITH (FILLFACTOR = 90)
);


GO

