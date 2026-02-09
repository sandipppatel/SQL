CREATE TABLE [dbo].[FooterTemplateMaster] (
    [FooterTemplateID]   INT              IDENTITY (1, 1) NOT NULL,
    [FooterTemplateName] VARCHAR (200)    NULL,
    [FooterTemplate]     VARCHAR (MAX)    NULL,
    [CreatedBy]          INT              NULL,
    [CreatedDate]        DATETIME         NULL,
    [ModifiedBy]         INT              NULL,
    [ModifiedDate]       DATETIME         NULL,
    [IsActive]           BIT              CONSTRAINT [DF_FooterTemplateMasterID_IsActive] DEFAULT ((1)) NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FooterTemplateMasterID] PRIMARY KEY CLUSTERED ([FooterTemplateID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

