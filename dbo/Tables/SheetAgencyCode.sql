CREATE TABLE [dbo].[SheetAgencyCode] (
    [Agency Code]        NVARCHAR (255)   NULL,
    [Agency Description] NVARCHAR (255)   NULL,
    [Acronym]            NVARCHAR (255)   NULL,
    [Mayoral]            NVARCHAR (255)   NULL,
    [AgencyName]         NVARCHAR (255)   NULL,
    [F6]                 NVARCHAR (255)   NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_SheetAgencyCode_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL
);


GO

