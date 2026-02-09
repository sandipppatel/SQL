CREATE TABLE [dbo].[TemplateTypeMaster] (
    [TemplateTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [TemplateTypeText] VARCHAR (25)     NOT NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_TemplateTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TemplateTypeMaster] PRIMARY KEY CLUSTERED ([TemplateTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

