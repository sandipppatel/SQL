CREATE TABLE [dbo].[PortalNameMaster] (
    [PortalNameID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [PortalNameText] VARCHAR (255)    NOT NULL,
    [CompanyID]      TINYINT          CONSTRAINT [DF_PortalNameMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PortalNameMaster] PRIMARY KEY CLUSTERED ([PortalNameID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

