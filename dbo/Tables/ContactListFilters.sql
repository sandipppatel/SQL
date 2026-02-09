CREATE TABLE [dbo].[ContactListFilters] (
    [ContactListFiltersID]   INT              IDENTITY (1, 1) NOT NULL,
    [ContactListID]          INT              NOT NULL,
    [ContactProjectMasterID] INT              NOT NULL,
    [ClientIDs]              VARCHAR (1000)   NULL,
    [CategoryIDs]            VARCHAR (500)    NULL,
    [ActionIDs]              VARCHAR (500)    NULL,
    [HiringStatusIDs]        VARCHAR (200)    NULL,
    [EmploymentStatusIDs]    VARCHAR (200)    NULL,
    [CreatedBy]              INT              NULL,
    [CreatedDate]            DATETIME         NULL,
    [ModifiedBy]             INT              NULL,
    [ModifiedDate]           DATETIME         NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ContactListFilters] PRIMARY KEY CLUSTERED ([ContactListFiltersID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ContactListFilters_ContactListMaster] FOREIGN KEY ([ContactListID]) REFERENCES [dbo].[ContactListMaster] ([ContactListID]),
    CONSTRAINT [FK_ContactListFilters_ContactProjectMaster] FOREIGN KEY ([ContactProjectMasterID]) REFERENCES [dbo].[ContactProjectMaster] ([ContactProjectMasterID])
);


GO

