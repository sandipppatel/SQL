CREATE TABLE [dbo].[SupportProviderWebsite] (
    [SupportProviderWebsiteID] INT              IDENTITY (1, 1) NOT NULL,
    [WebsiteText]              VARCHAR (255)    NULL,
    [SupportProviderID]        INT              NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderWebsite] PRIMARY KEY CLUSTERED ([SupportProviderWebsiteID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

