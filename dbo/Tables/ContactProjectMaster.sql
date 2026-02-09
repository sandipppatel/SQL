CREATE TABLE [dbo].[ContactProjectMaster] (
    [ContactProjectMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [ProjectName]            VARCHAR (200)    NOT NULL,
    [IsIncludeSubClient]     BIT              CONSTRAINT [DF_ContactProjectMaster_IsIncludeSubClient] DEFAULT ((0)) NOT NULL,
    [ConnectionString]       VARCHAR (500)    NULL,
    [CreatedDate]            DATETIME         NOT NULL,
    [IsActive]               BIT              CONSTRAINT [DF_ContactProjectMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ContactProjectMaster] PRIMARY KEY CLUSTERED ([ContactProjectMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

