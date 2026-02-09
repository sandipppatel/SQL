CREATE TABLE [dbo].[ContactMaster] (
    [ContactID]            INT              IDENTITY (1, 1) NOT NULL,
    [ContactCreatedTypeID] TINYINT          NOT NULL,
    [ContactListID]        INT              NOT NULL,
    [FirstName]            VARCHAR (50)     NOT NULL,
    [LastName]             VARCHAR (50)     NOT NULL,
    [Email]                VARCHAR (255)    NOT NULL,
    [Mobile]               VARCHAR (15)     NULL,
    [CreatedBy]            INT              NOT NULL,
    [CreatedDate]          DATETIME         NOT NULL,
    [ModifiedBy]           INT              NULL,
    [ModifiedDate]         DATETIME         NULL,
    [IsActive]             BIT              CONSTRAINT [DF_ContactMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ContactMaster] PRIMARY KEY CLUSTERED ([ContactID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ContactMaster_ContactCreatedTypeMaster] FOREIGN KEY ([ContactCreatedTypeID]) REFERENCES [dbo].[ContactCreatedTypeMaster] ([ContactCreatedTypeID]),
    CONSTRAINT [FK_ContactMaster_ContactListMaster] FOREIGN KEY ([ContactListID]) REFERENCES [dbo].[ContactListMaster] ([ContactListID])
);


GO

