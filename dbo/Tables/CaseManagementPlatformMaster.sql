CREATE TABLE [dbo].[CaseManagementPlatformMaster] (
    [PlatformId]   INT           IDENTITY (1, 1) NOT NULL,
    [PlatformName] VARCHAR (200) NOT NULL,
    PRIMARY KEY CLUSTERED ([PlatformId] ASC) WITH (FILLFACTOR = 90)
);


GO

