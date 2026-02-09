CREATE TABLE [dbo].[ClientMenu] (
    [ClientMenuId]        INT              NOT NULL,
    [ParentMenuId]        INT              CONSTRAINT [DF_ClientMenu_ParentMenuId] DEFAULT ((0)) NOT NULL,
    [Name]                NVARCHAR (128)   NOT NULL,
    [SortIndex]           INT              NOT NULL,
    [Controller]          NVARCHAR (32)    NULL,
    [Action]              NVARCHAR (32)    NULL,
    [QueryParameters]     NVARCHAR (1024)  NULL,
    [SectionLink]         NVARCHAR (64)    NULL,
    [IsDisplayed]         BIT              CONSTRAINT [DF_ClientMenu_IsDisplayed] DEFAULT ((1)) NOT NULL,
    [AuthorizationTypeId] INT              CONSTRAINT [DF_ClientMenu_AuthorizationTypeId] DEFAULT ((1)) NOT NULL,
    [IsActive]            BIT              CONSTRAINT [DF_ClientMenu_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    [Platform]            INT              DEFAULT ((2)) NOT NULL,
    [AreaName]            NVARCHAR (128)   NULL,
    CONSTRAINT [PK_ClientMenu] PRIMARY KEY CLUSTERED ([ClientMenuId] ASC) WITH (FILLFACTOR = 90)
);


GO

