CREATE TABLE [dbo].[Tenant] (
    [TenantId]   INT              IDENTITY (1, 1) NOT NULL,
    [Name]       NVARCHAR (100)   NOT NULL,
    [Host]       NVARCHAR (100)   NOT NULL,
    [Title]      NVARCHAR (100)   NOT NULL,
    [Theme]      NVARCHAR (200)   NOT NULL,
    [LayoutName] NVARCHAR (100)   NOT NULL,
    [CompanyID]  INT              NULL,
    [ClientID]   INT              NULL,
    [ColorCode]  VARCHAR (20)     NULL,
    [CountryId]  INT              NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Tenant] PRIMARY KEY CLUSTERED ([TenantId] ASC) WITH (FILLFACTOR = 90)
);


GO

