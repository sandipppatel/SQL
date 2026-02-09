CREATE TABLE [dbo].[HeaderTemplateMaster] (
    [HeaderTemplateID]   INT              IDENTITY (1, 1) NOT NULL,
    [HeaderTemplateName] VARCHAR (200)    NOT NULL,
    [HeaderTemplate]     VARCHAR (MAX)    NOT NULL,
    [CreatedBy]          INT              NOT NULL,
    [CreatedDate]        DATETIME         NOT NULL,
    [ModifiedBy]         INT              NULL,
    [ModifiedDate]       DATETIME         NULL,
    [IsActive]           BIT              CONSTRAINT [DF_HeaderTemplateMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_HeaderTemplateMaster] PRIMARY KEY CLUSTERED ([HeaderTemplateID] ASC) WITH (FILLFACTOR = 90)
);


GO

