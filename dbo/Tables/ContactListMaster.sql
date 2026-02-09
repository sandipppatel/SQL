CREATE TABLE [dbo].[ContactListMaster] (
    [ContactListID]   INT              IDENTITY (1, 1) NOT NULL,
    [ContactListName] VARCHAR (200)    NOT NULL,
    [CreatedBy]       INT              NOT NULL,
    [CreatedDate]     DATETIME         NOT NULL,
    [ModifiedBy]      INT              NULL,
    [ModifiedDate]    DATETIME         NULL,
    [IsActive]        BIT              CONSTRAINT [DF_ContactListMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ContactListMaster] PRIMARY KEY CLUSTERED ([ContactListID] ASC) WITH (FILLFACTOR = 90)
);


GO

