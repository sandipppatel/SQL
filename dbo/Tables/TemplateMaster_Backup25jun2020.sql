CREATE TABLE [dbo].[TemplateMaster_Backup25jun2020] (
    [TemplateID]          INT              IDENTITY (1, 1) NOT NULL,
    [TemplateTitle]       VARCHAR (100)    NOT NULL,
    [TemplateFile]        VARCHAR (MAX)    NOT NULL,
    [IsTemplateActive]    BIT              NOT NULL,
    [TemplateTypeID]      INT              NOT NULL,
    [ClientAccountTypeID] INT              NOT NULL,
    [CompanyID]           TINYINT          NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL
);


GO

