CREATE TABLE [dbo].[PortalNameMaster_Backup26Sept2023] (
    [PortalNameID]   INT              IDENTITY (1, 1) NOT NULL,
    [PortalNameText] VARCHAR (255)    NOT NULL,
    [CompanyID]      TINYINT          NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL
);


GO

