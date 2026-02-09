CREATE TABLE [dbo].[ClientPortalMaster] (
    [ClientPortalID]   INT              IDENTITY (1, 1) NOT NULL,
    [ClientPortalName] NVARCHAR (50)    NOT NULL,
    [Description]      NVARCHAR (100)   NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_ClientPortalMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientPortalMaster] PRIMARY KEY CLUSTERED ([ClientPortalID] ASC) WITH (FILLFACTOR = 90)
);


GO

