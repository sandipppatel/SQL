CREATE TABLE [dbo].[LAIOrganizationType] (
    [LAIOrganizationTypeID] INT              IDENTITY (1, 1) NOT NULL,
    [TypeName]              VARCHAR (50)     NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([LAIOrganizationTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

