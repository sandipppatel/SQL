CREATE TABLE [dbo].[ViewMaster] (
    [ViewID]              INT              IDENTITY (1, 1) NOT NULL,
    [ViewName]            VARCHAR (100)    NOT NULL,
    [ViewPath]            VARCHAR (500)    NOT NULL,
    [ViewContent]         NVARCHAR (MAX)   NOT NULL,
    [ViewScope]           VARCHAR (50)     NOT NULL,
    [ClientAccountTypeID] INT              NULL,
    [TemplateTypeID]      INT              NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_ViewMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    [ClientID]            INT              NULL,
    [CountryId]           INT              NULL,
    CONSTRAINT [PK_ViewMaster] PRIMARY KEY CLUSTERED ([ViewID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [Ix_ViewPath_CompanyID]
    ON [dbo].[ViewMaster]([ViewPath] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

