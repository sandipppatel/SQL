CREATE TABLE [dbo].[SEOConfigurationMaster] (
    [SEOConfigurationID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]      INT              NOT NULL,
    [PageTitle]          NVARCHAR (50)    NULL,
    [PageDescription]    NVARCHAR (255)   NULL,
    [PageKeywords]       NVARCHAR (250)   NULL,
    [ISActive]           BIT              NULL,
    [ISDeleted]          BIT              NULL,
    [CreateBy]           INT              NULL,
    [CreatedDate]        DATETIME         NULL,
    [ModifiedBy]         INT              NULL,
    [ModifiedDate]       DATETIME         NULL,
    [CompanyID]          INT              NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SEOConfigurationMaster_1] PRIMARY KEY CLUSTERED ([SEOConfigurationID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SEOConfigurationMaster_RequirementMaster] FOREIGN KEY ([SEOConfigurationID]) REFERENCES [dbo].[SEOConfigurationMaster] ([SEOConfigurationID])
);


GO

