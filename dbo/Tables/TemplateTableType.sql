CREATE TABLE [dbo].[TemplateTableType] (
    [TemplateTableTypeID] INT              IDENTITY (1, 1) NOT NULL,
    [TypeText]            VARCHAR (50)     NOT NULL,
    [CompanyID]           INT              DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([TemplateTableTypeID] ASC) WITH (FILLFACTOR = 85)
);


GO

