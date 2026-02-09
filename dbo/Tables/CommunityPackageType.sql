CREATE TABLE [dbo].[CommunityPackageType] (
    [CommunityPackageTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [CommunityPackageTypeName] VARCHAR (100)    NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityPackageType] PRIMARY KEY CLUSTERED ([CommunityPackageTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

